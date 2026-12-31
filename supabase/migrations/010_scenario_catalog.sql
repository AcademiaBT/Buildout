-- v1.5 additive migration; existing workshops/scenarios remain untouched.
begin;
alter table public.sessions add column if not exists selection_mode text not null default 'free' check(selection_mode in ('free','exclusive'));
create table if not exists public.workshop_catalog(
 id uuid primary key default gen_random_uuid(), session_id uuid not null references public.sessions on delete cascade,
 title text not null check(length(trim(title)) between 1 and 300), description text not null default '',
 published boolean not null default true, updated_at timestamptz not null default now());
create table if not exists public.workshop_catalog_payload(
 offer_id uuid primary key references public.workshop_catalog on delete cascade, snapshot jsonb not null);
create table if not exists public.workshop_catalog_claims(
 id uuid primary key default gen_random_uuid(), offer_id uuid not null references public.workshop_catalog on delete cascade,
 team_id uuid not null references public.teams on delete cascade, scenario_id uuid references public.scenarios on delete set null,
 unique(offer_id,team_id));
create index if not exists catalog_session_idx on public.workshop_catalog(session_id);
alter table public.workshop_catalog enable row level security;
alter table public.workshop_catalog_payload enable row level security;
alter table public.workshop_catalog_claims enable row level security;
revoke all on public.workshop_catalog,public.workshop_catalog_payload,public.workshop_catalog_claims from public,anon,authenticated;
grant select on public.workshop_catalog,public.workshop_catalog_claims to authenticated;
drop policy if exists catalog_read on public.workshop_catalog;
create policy catalog_read on public.workshop_catalog for select to authenticated using (public.manages(session_id) or (published and exists(select 1 from public.teams t where t.session_id=workshop_catalog.session_id and public.team_access(t.id))));
drop policy if exists catalog_claim_read on public.workshop_catalog_claims;
create policy catalog_claim_read on public.workshop_catalog_claims for select to authenticated using (public.team_access(team_id));
-- Internal helper: snapshot only explicitly selected scenario fields and draft assets.
create or replace function public.catalog_snapshot(p_source uuid,p_assets boolean) returns jsonb language sql stable security definer set search_path='' as $$
 select jsonb_build_object('process',to_jsonb(s)-'id'-'owner_id'-'team_id'-'revision'-'copied_from',
 'values',(select to_jsonb(v)-'scenario_id'-'revision' from public.scenario_values v where v.scenario_id=s.id),
 'steps',coalesce((select jsonb_agg(to_jsonb(st) order by position) from public.process_steps st where st.scenario_id=s.id),'[]'::jsonb),
 'assets',coalesce((select jsonb_agg(to_jsonb(a)||jsonb_build_object('settings',a.settings-'Final asset'-'Final site skills')) from public.assets a where a.scenario_id=s.id and p_assets),'[]'::jsonb),
 'links',coalesce((select jsonb_agg(to_jsonb(l)) from public.asset_steps l where l.scenario_id=s.id and p_assets),'[]'::jsonb))
 from public.scenarios s where s.id=p_source
$$;
create or replace function public.catalog_instantiate(p_snapshot jsonb,p_team uuid,p_title text,p_source uuid default null) returns uuid language plpgsql security definer set search_path='' as $$
declare s public.scenarios%rowtype; v public.scenario_values%rowtype; st public.process_steps%rowtype; a public.assets%rowtype; item jsonb; l jsonb; dest uuid; ns uuid; na uuid; step_map jsonb:='{}';
begin
 s:=jsonb_populate_record(null::public.scenarios,coalesce(p_snapshot->'process','{}'::jsonb));
 insert into public.scenarios(owner_id,team_id,title,description,frequency,trigger_text,result_text,result_destination,remarks,copied_from)
 values(auth.uid(),p_team,trim(p_title),coalesce(s.description,''),s.frequency,coalesce(s.trigger_text,''),coalesce(s.result_text,''),coalesce(s.result_destination,''),coalesce(s.remarks,''),p_source) returning id into dest;
 if jsonb_typeof(p_snapshot->'values')='object' then
 v:=jsonb_populate_record(null::public.scenario_values,p_snapshot->'values');
 insert into public.scenario_values(scenario_id,priority,minutes,rounds,people,reuse,reuse_details,time_use,efficiency,strategy_priority) values(dest,v.priority,v.minutes,v.rounds,v.people,v.reuse,v.reuse_details,v.time_use,v.efficiency,v.strategy_priority);
 end if;
 for item in select value from jsonb_array_elements(coalesce(p_snapshot->'steps','[]'::jsonb)) loop
 st:=jsonb_populate_record(null::public.process_steps,item);
 insert into public.process_steps(scenario_id,position,description,ai,tools) values(dest,st.position,st.description,st.ai,st.tools) returning id into ns;
 step_map:=step_map||jsonb_build_object(st.id::text,ns);
 end loop;
 for item in select value from jsonb_array_elements(coalesce(p_snapshot->'assets','[]'::jsonb)) loop
 a:=jsonb_populate_record(null::public.assets,item);
 insert into public.assets(scenario_id,type,title,body,status,settings) values(dest,a.type,a.title,a.body,'draft',a.settings-'Final asset'-'Final site skills') returning id into na;
 for l in select value from jsonb_array_elements(coalesce(p_snapshot->'links','[]'::jsonb)) where value->>'asset_id'=a.id::text loop
 insert into public.asset_steps(scenario_id,asset_id,step_id) values(dest,na,(step_map->>(l->>'step_id'))::uuid);
 end loop;
 end loop;
 return dest;
end $$;
create or replace function public.set_catalog_mode(p_session uuid,p_mode text) returns void language plpgsql security definer set search_path='' as $$
declare s public.sessions%rowtype;
begin
 select * into s from public.sessions where id=p_session for update;
 if auth.uid() is null or s.id is null or s.archived or not public.manages(p_session) then raise exception 'Access denied or archived workshop'; end if;
 if p_mode not in ('free','exclusive') then raise exception 'Invalid selection mode'; end if;
 if s.selection_mode<>p_mode and exists(select 1 from public.workshop_catalog_claims c join public.workshop_catalog o on o.id=c.offer_id where o.session_id=p_session) then raise exception 'Selection mode locked after first claim'; end if;
 update public.sessions set selection_mode=p_mode where id=p_session;
end $$;
-- Also protect against direct API updates of mode.
create or replace function public.guard_catalog_mode() returns trigger language plpgsql set search_path='' as $$
begin
 if new.selection_mode is distinct from old.selection_mode and exists(select 1 from public.workshop_catalog_claims c join public.workshop_catalog o on o.id=c.offer_id where o.session_id=old.id) then raise exception 'Selection mode locked after first claim'; end if;
 return new;
end $$;
drop trigger if exists catalog_mode_guard on public.sessions;
create trigger catalog_mode_guard before update of selection_mode on public.sessions for each row execute function public.guard_catalog_mode();
create or replace function public.create_catalog_offer(p_session uuid,p_title text,p_description text,p_source uuid default null,p_assets boolean default true) returns uuid language plpgsql security definer set search_path='' as $$
declare s public.sessions%rowtype; offer uuid; snap jsonb:='{}';
begin
 select * into s from public.sessions where id=p_session for update;
 if auth.uid() is null or s.id is null or s.archived or not public.manages(p_session) then raise exception 'Access denied or archived workshop'; end if;
 if p_source is not null then
 if not exists(select 1 from public.scenarios where id=p_source and team_id is null and owner_id=auth.uid() and not archived) then raise exception 'Access denied to source'; end if;
 snap:=public.catalog_snapshot(p_source,p_assets);
 end if;
 insert into public.workshop_catalog(session_id,title,description) values(p_session,trim(p_title),coalesce(p_description,'')) returning id into offer;
 insert into public.workshop_catalog_payload values(offer,snap);
 return offer;
end $$;
create or replace function public.publish_catalog_offer(p_offer uuid,p_published boolean) returns void language plpgsql security definer set search_path='' as $$
declare s public.sessions%rowtype;
begin
 select ss.* into s from public.sessions ss join public.workshop_catalog o on o.session_id=ss.id where o.id=p_offer for update of ss;
 if auth.uid() is null or s.id is null or s.archived or not public.manages(s.id) then raise exception 'Access denied or archived workshop'; end if;
 update public.workshop_catalog set published=p_published,updated_at=now() where id=p_offer;
end $$;
create or replace function public.list_workshop_catalog(p_session uuid default null,p_team uuid default null) returns jsonb language plpgsql stable security definer set search_path='' as $$
declare sid uuid; manager boolean; mode text; result jsonb;
begin
 if p_team is not null then
 select session_id into sid from public.teams where id=p_team;
 if not exists(select 1 from public.team_members where team_id=p_team and user_id=auth.uid()) then raise exception 'Access denied'; end if;
 else sid:=p_session; end if;
 manager:=p_team is null and public.manages(sid);
 if auth.uid() is null or sid is null or (p_team is null and not manager) then raise exception 'Access denied'; end if;
 select selection_mode into mode from public.sessions where id=sid;
 select coalesce(jsonb_agg(jsonb_build_object('id',o.id,'title',o.title,'description',o.description,'published',o.published,
 'claimed_count',(select count(*) from public.workshop_catalog_claims c where c.offer_id=o.id),
 'claim_teams',case when manager then (select coalesce(jsonb_agg(t.name order by t.name),'[]'::jsonb) from public.workshop_catalog_claims c join public.teams t on t.id=c.team_id where c.offer_id=o.id) else '[]'::jsonb end,
 'own_scenario',(select scenario_id from public.workshop_catalog_claims c where c.offer_id=o.id and c.team_id=p_team),
 'own_claim',exists(select 1 from public.workshop_catalog_claims c where c.offer_id=o.id and c.team_id=p_team),
 'available',o.published and (mode='free' or not exists(select 1 from public.workshop_catalog_claims c where c.offer_id=o.id))) order by o.title),'[]'::jsonb)
 into result from public.workshop_catalog o where o.session_id=sid and (manager or o.published or exists(select 1 from public.workshop_catalog_claims c where c.offer_id=o.id and c.team_id=p_team));
 return jsonb_build_object('session_id',sid,'mode',mode,'offers',result);
end $$;
create or replace function public.claim_catalog_offer(p_offer uuid,p_team uuid) returns uuid language plpgsql security definer set search_path='' as $$
declare s public.sessions%rowtype; o public.workshop_catalog%rowtype; existing public.workshop_catalog_claims%rowtype; dest uuid; snap jsonb;
begin
 select ss.* into s from public.sessions ss join public.teams t on t.session_id=ss.id where t.id=p_team for update of ss;
 if auth.uid() is null or s.id is null or s.archived or not (public.manages(s.id) or exists(select 1 from public.team_members where team_id=p_team and user_id=auth.uid())) then raise exception 'Access denied or archived workshop'; end if;
 select * into o from public.workshop_catalog where id=p_offer and session_id=s.id;
 if o.id is null then raise exception 'Offer unavailable'; end if;
 select * into existing from public.workshop_catalog_claims where offer_id=p_offer and team_id=p_team;
 if existing.id is not null then
 if existing.scenario_id is null then raise exception 'Previously selected scenario was deleted'; end if;
 return existing.scenario_id;
 end if;
 if not o.published or (s.selection_mode='exclusive' and exists(select 1 from public.workshop_catalog_claims where offer_id=p_offer)) then raise exception 'Offer unavailable'; end if;
 select snapshot into strict snap from public.workshop_catalog_payload where offer_id=p_offer;
 dest:=public.catalog_instantiate(snap,p_team,o.title,null);
 if snap='{}'::jsonb then update public.scenarios set description=o.description where id=dest; end if;
 insert into public.workshop_catalog_claims(offer_id,team_id,scenario_id) values(p_offer,p_team,dest);
 update public.workshop_catalog set updated_at=now() where id=p_offer;
 return dest;
end $$;
create or replace function public.copy_personal_to_team(p_source uuid,p_team uuid,p_title text,p_assets boolean default true) returns uuid language plpgsql security definer set search_path='' as $$
declare sid uuid; snap jsonb;
begin
 select s.id into sid from public.sessions s join public.teams t on t.session_id=s.id where t.id=p_team and not s.archived for update of s;
 if not public.permanent_user() or sid is null or not exists(select 1 from public.team_members where team_id=p_team and user_id=auth.uid()) or not exists(select 1 from public.scenarios where id=p_source and owner_id=auth.uid() and team_id is null and not archived) then raise exception 'Access denied'; end if;
 if length(trim(coalesce(p_title,''))) not between 1 and 300 then raise exception 'Invalid title'; end if;
 snap:=public.catalog_snapshot(p_source,p_assets);
 return public.catalog_instantiate(snap,p_team,p_title,p_source);
end $$;
create or replace function public.create_workshop_v15(p_name text,p_description text,p_date date,p_teams text[],p_priorities jsonb,p_example text,p_open boolean,p_mode text) returns uuid language plpgsql security definer set search_path='' as $$
declare sid uuid;
begin
 sid:=public.create_workshop_v14(p_name,p_description,p_date,p_teams,p_priorities,p_example,p_open);
 perform public.set_catalog_mode(sid,p_mode);
 return sid;
end $$;
revoke all on function public.create_workshop_v15(text,text,date,text[],jsonb,text,boolean,text) from public,anon;
grant execute on function public.create_workshop_v15(text,text,date,text[],jsonb,text,boolean,text) to authenticated;
revoke all on function public.catalog_snapshot(uuid,boolean),public.catalog_instantiate(jsonb,uuid,text,uuid),public.guard_catalog_mode() from public,anon,authenticated;
revoke all on function public.set_catalog_mode(uuid,text),public.create_catalog_offer(uuid,text,text,uuid,boolean),public.publish_catalog_offer(uuid,boolean),public.list_workshop_catalog(uuid,uuid),public.claim_catalog_offer(uuid,uuid),public.copy_personal_to_team(uuid,uuid,text,boolean) from public,anon;
grant execute on function public.set_catalog_mode(uuid,text),public.create_catalog_offer(uuid,text,text,uuid,boolean),public.publish_catalog_offer(uuid,boolean),public.list_workshop_catalog(uuid,uuid),public.claim_catalog_offer(uuid,uuid),public.copy_personal_to_team(uuid,uuid,text,boolean) to authenticated;
create or replace function public.delete_impact(p_kind text,p_id uuid) returns jsonb
language plpgsql security definer set search_path='' as $$
declare ids uuid[]; tids uuid[]; allowed boolean=false;
begin
 if auth.uid() is null or not public.permanent_user() then raise exception 'Access denied'; end if;
 if p_kind='scenario' then
  select (c.team_id is null and c.owner_id=auth.uid()) or (c.team_id is not null and public.manages(t.session_id)) into allowed from public.scenarios c left join public.teams t on t.id=c.team_id where c.id=p_id;
  ids:=array[p_id]; tids:='{}';
 elsif p_kind='team' then
  select public.manages(t.session_id) into allowed from public.teams t where t.id=p_id;
  tids:=array[p_id]; select coalesce(array_agg(id),'{}') into ids from public.scenarios where team_id=p_id;
 elsif p_kind='workshop' then
  select public.manages(id) into allowed from public.sessions where id=p_id;
  select coalesce(array_agg(id),'{}') into tids from public.teams where session_id=p_id;
  select coalesce(array_agg(id),'{}') into ids from public.scenarios where team_id=any(tids);
 else raise exception 'Invalid scope';
 end if;
 if allowed is distinct from true then raise exception 'Access denied'; end if;
 if (p_kind='scenario' and exists(select 1 from public.scenarios c join public.teams t on t.id=c.team_id join public.sessions s on s.id=t.session_id where c.id=p_id and s.archived)) or (p_kind='team' and exists(select 1 from public.teams t join public.sessions s on s.id=t.session_id where t.id=p_id and s.archived)) then raise exception 'Archived workshop is read-only'; end if;
 return jsonb_build_object('teams',cardinality(tids),'scenarios',cardinality(ids),'steps',(select count(*) from public.process_steps where scenario_id=any(ids)),'assets',(select count(*) from public.assets where scenario_id=any(ids)),'requests',(select count(*) from public.help_requests where team_id=any(tids)),'catalog_offers',case when p_kind='workshop' then (select count(*) from public.workshop_catalog where session_id=p_id) else 0 end,'catalog_claims',case when p_kind='workshop' then (select count(*) from public.workshop_catalog_claims c join public.workshop_catalog o on o.id=c.offer_id where o.session_id=p_id) when p_kind='team' then (select count(*) from public.workshop_catalog_claims where team_id=p_id) else 0 end,'memberships',(select count(*) from public.team_members where team_id=any(tids)) + case when p_kind='workshop' then (select count(*) from public.session_members where session_id=p_id) else 0 end);
end $$;


do $$ declare t text; begin if exists(select 1 from pg_publication where pubname='supabase_realtime') then foreach t in array array['workshop_catalog','workshop_catalog_claims'] loop if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename=t) then execute format('alter publication supabase_realtime add table public.%I',t); end if; end loop; end if; end $$;
commit;
