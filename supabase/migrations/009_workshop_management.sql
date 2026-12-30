-- v1.4 additive migration. Run once after 001–008, on staging first.
begin;
alter table public.profiles add column if not exists can_facilitate boolean not null default false;
insert into public.profiles(id,can_facilitate)
select distinct owner_id,true from public.sessions
on conflict(id) do update set can_facilitate=true;
insert into public.profiles(id,can_facilitate)
select distinct user_id,true from public.session_members where role='facilitator'
on conflict(id) do update set can_facilitate=true;
alter table public.sessions add column if not exists description text not null default '';
alter table public.sessions add column if not exists workshop_date date;
alter table public.sessions add column if not exists launched_at timestamptz;
update public.sessions set launched_at=now() where active and launched_at is null;
alter table public.scenarios add column if not exists copied_from uuid;
grant update(description,workshop_date) on public.sessions to authenticated;
-- Column-level INSERT grants prevent spoofing provenance.
revoke insert on public.scenarios from authenticated;
grant insert(owner_id,team_id,title,description,frequency,trigger_text,result_text,result_destination,remarks,completed,archived) on public.scenarios to authenticated;
grant select on public.scenarios to authenticated;

create or replace function public.can_facilitate() returns boolean language sql stable security definer set search_path='' as $$
 select public.permanent_user() and (public.is_admin() or exists(select 1 from public.profiles where id=auth.uid() and can_facilitate) or exists(select 1 from public.sessions where owner_id=auth.uid()) or exists(select 1 from public.session_members where user_id=auth.uid() and role='facilitator'))
$$;
create or replace function public.grant_facilitator(p_email text,p_enabled boolean) returns void language plpgsql security definer set search_path='' as $$
declare uid uuid;
begin
 if not public.permanent_user() or not public.is_admin() then raise exception 'Access denied'; end if;
 select id into uid from auth.users where lower(email)=lower(trim(p_email)) and email is not null;
 if uid is null then raise exception 'Account not found'; end if;
 -- Existing session managers retain their scoped roles; this controls creation permission.
 if not p_enabled and (exists(select 1 from public.sessions where owner_id=uid) or exists(select 1 from public.session_members where user_id=uid and role='facilitator')) then
  raise exception 'Existing workshop manager cannot be revoked until ownership and memberships are resolved';
 end if;
 insert into public.profiles(id,can_facilitate) values(uid,p_enabled) on conflict(id) do update set can_facilitate=excluded.can_facilitate;
end $$;

create or replace function public.team_writable(p_team uuid) returns boolean language sql stable security definer set search_path='' as $$
 select public.team_access(p_team) and exists(select 1 from public.teams t join public.sessions s on s.id=t.session_id where t.id=p_team and not s.archived)
$$;
create or replace function public.scenario_writable(p_id uuid) returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from public.scenarios c where c.id=p_id and ((c.team_id is null and c.owner_id=auth.uid()) or public.team_writable(c.team_id)))
$$;
-- Reads remain available; writes in archived workshops are denied at the database.
drop policy if exists scenario_insert on public.scenarios;
create policy scenario_insert on public.scenarios for insert to authenticated with check(owner_id=auth.uid() and ((team_id is null and public.permanent_user()) or public.team_writable(team_id)));
drop policy if exists scenario_update on public.scenarios;
create policy scenario_update on public.scenarios for update to authenticated using(public.scenario_writable(id)) with check(public.scenario_writable(id));
do $$ declare t text; begin
 foreach t in array array['process_steps','scenario_values','assets','asset_steps'] loop
 execute format('drop policy if exists scoped on public.%I',t);
 execute format('create policy scoped_read on public.%I for select to authenticated using (public.scenario_access(scenario_id))',t);
 execute format('create policy scoped_write on public.%I for all to authenticated using (public.scenario_writable(scenario_id)) with check (public.scenario_writable(scenario_id))',t);
 end loop;
end $$;
drop policy if exists teams_manage on public.teams;
create policy teams_manage on public.teams for all to authenticated using(public.manages(session_id) and exists(select 1 from public.sessions s where s.id=session_id and not s.archived)) with check(public.manages(session_id) and exists(select 1 from public.sessions s where s.id=session_id and not s.archived));
drop policy if exists help_insert on public.help_requests;
create policy help_insert on public.help_requests for insert to authenticated with check(public.team_writable(team_id) and author_id=auth.uid() and not resolved);
drop policy if exists help_update on public.help_requests;
create policy help_update on public.help_requests for update to authenticated using(public.team_writable(team_id) and exists(select 1 from public.teams t where t.id=team_id and public.manages(t.session_id))) with check(public.team_writable(team_id) and exists(select 1 from public.teams t where t.id=team_id and public.manages(t.session_id)));
create or replace function public.guard_workshop_launch() returns trigger language plpgsql set search_path='' as $$
begin
 if tg_op='UPDATE' and old.archived and new.archived and (new.name is distinct from old.name or new.description is distinct from old.description or new.workshop_date is distinct from old.workshop_date or new.strategy_options is distinct from old.strategy_options or new.example_process is distinct from old.example_process) then raise exception 'Archived workshop is read-only'; end if;
 if new.active and not new.archived then
  if tg_op='UPDATE' and not old.active and not exists(select 1 from public.teams where session_id=new.id) then raise exception 'Create at least one team before opening'; end if;
  new.launched_at=coalesce(new.launched_at,now());
 end if;
 return new;
end $$;
drop trigger if exists workshop_launch on public.sessions;
create trigger workshop_launch before insert or update on public.sessions for each row execute function public.guard_workshop_launch();

create or replace function public.create_workshop_v14(p_name text,p_description text,p_date date,p_teams text[],p_priorities jsonb,p_example text,p_open boolean) returns uuid language plpgsql security definer set search_path='' as $$
declare sid uuid; candidate text; nm text;
begin
 if not public.can_facilitate() or length(trim(coalesce(p_name,''))) not between 1 and 150 or length(coalesce(p_description,''))>10000 or coalesce(cardinality(p_teams),0)>100 then raise exception 'Invalid workshop or access denied'; end if;
 if p_open and coalesce(cardinality(p_teams),0)=0 then raise exception 'Create at least one team before opening'; end if;
 loop
 candidate:=upper(substr(replace(gen_random_uuid()::text,'-',''),1,6));
 insert into public.sessions(owner_id,name,code,active,description,workshop_date,strategy_options,example_process) values(auth.uid(),trim(p_name),candidate,false,coalesce(p_description,''),p_date,coalesce(p_priorities,'[]'),coalesce(p_example,'')) on conflict(code) do nothing returning id into sid;
 exit when sid is not null;
 end loop;
 foreach nm in array coalesce(p_teams,'{}'::text[]) loop
  if length(trim(nm)) not between 1 and 150 then raise exception 'Invalid team name'; end if;
  insert into public.teams(session_id,name) values(sid,trim(nm));
 end loop;
 if p_open then update public.sessions set active=true where id=sid; end if;
 return sid;
end $$;
-- Older clients may still create a draft but cannot bypass explicit facilitator rights.
create or replace function public.create_workshop(p_name text) returns uuid language sql security definer set search_path='' as $$
 select public.create_workshop_v14(p_name,'',null,'{}','[]','',false)
$$;
create or replace function public.duplicate_workshop(p_id uuid,p_name text) returns uuid language plpgsql security definer set search_path='' as $$
declare src public.sessions%rowtype; names text[];
begin
 if not public.can_facilitate() or not public.manages(p_id) then raise exception 'Access denied'; end if;
 select * into strict src from public.sessions where id=p_id;
 select coalesce(array_agg(name order by name),'{}') into names from public.teams where session_id=p_id;
 return public.create_workshop_v14(p_name,src.description,null,names,src.strategy_options,src.example_process,false);
end $$;

-- Existing registered members may return by code after closing, including archived read-only teams.
create or replace function public.join_session(p_code text,p_name text) returns uuid language plpgsql security definer set search_path='' as $$
declare sid uuid;
begin
 if auth.uid() is null or length(trim(coalesce(p_name,''))) not between 1 and 100 then raise exception 'Invalid participant'; end if;
 select s.id into sid from public.sessions s where s.code=upper(trim(p_code)) and ((s.active and not s.archived) or exists(select 1 from public.session_members m where m.session_id=s.id and m.user_id=auth.uid()));
 if sid is null then raise exception 'Invalid session or registration closed'; end if;
 insert into public.profiles(id,display_name) values(auth.uid(),trim(p_name)) on conflict(id) do update set display_name=case when public.profiles.display_name='' then excluded.display_name else public.profiles.display_name end;
 insert into public.session_members values(sid,auth.uid(),'participant') on conflict do nothing;
 return sid;
end $$;
create or replace function public.join_team(t uuid) returns void language plpgsql security definer set search_path='' as $$
declare sid uuid;
begin
 select session_id into sid from public.teams where id=t;
 if auth.uid() is null or sid is null or not exists(select 1 from public.session_members m join public.sessions s on s.id=m.session_id where m.session_id=sid and m.user_id=auth.uid() and (not s.archived or exists(select 1 from public.team_members where team_id=t and user_id=auth.uid()))) then raise exception 'Access denied'; end if;
 perform pg_advisory_xact_lock(hashtextextended(auth.uid()::text||sid::text,0));
 if exists(select 1 from public.team_members m join public.teams x on x.id=m.team_id where x.session_id=sid and m.user_id=auth.uid() and x.id<>t) then raise exception 'Already assigned to a team'; end if;
 insert into public.team_members values(t,auth.uid()) on conflict do nothing;
end $$;

create or replace function public.workshop_roster(p_id uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 if not public.permanent_user() or not public.manages(p_id) then raise exception 'Access denied'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('id',m.user_id,'name',coalesce(nullif(p.display_name,''),'Participant'),'role',m.role,'team_id',tm.team_id) order by p.display_name,m.user_id) from public.session_members m left join public.profiles p on p.id=m.user_id left join lateral(select x.id as team_id from public.team_members j join public.teams x on x.id=j.team_id where j.user_id=m.user_id and x.session_id=p_id limit 1) tm on true where m.session_id=p_id),'[]');
end $$;
create or replace function public.assign_participant(p_id uuid,p_user uuid,p_team uuid) returns void language plpgsql security definer set search_path='' as $$
begin
 if not public.permanent_user() or not public.manages(p_id) or not exists(select 1 from public.sessions where id=p_id and not archived) or not exists(select 1 from public.session_members where session_id=p_id and user_id=p_user and role='participant') or (p_team is not null and not exists(select 1 from public.teams where id=p_team and session_id=p_id)) then raise exception 'Access denied'; end if;
 perform pg_advisory_xact_lock(hashtextextended(p_user::text||p_id::text,0));
 delete from public.team_members m using public.teams t where m.team_id=t.id and t.session_id=p_id and m.user_id=p_user;
 if p_team is not null then insert into public.team_members values(p_team,p_user); end if;
end $$;

create or replace function public.scenario_guidance(p_id uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$
declare answer jsonb;
begin
 if auth.uid() is null or not public.scenario_access(p_id) then raise exception 'Access denied'; end if;
 select jsonb_build_object('priorities',coalesce(s.strategy_options,'[]'::jsonb),'example',coalesce(s.example_process,''),'readonly',coalesce(s.archived,false),'workshop',s.name,'team',t.name) into answer from public.scenarios c left join public.teams t on t.id=c.team_id left join public.sessions s on s.id=t.session_id where c.id=p_id;
 return answer;
end $$;
create or replace function public.team_context(p_team uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$
declare result jsonb;
begin
 if auth.uid() is null or not public.team_access(p_team) then raise exception 'Access denied'; end if;
 select jsonb_build_object('workshop',s.name,'archived',s.archived,'members',coalesce((select jsonb_agg(jsonb_build_object('name',coalesce(nullif(p.display_name,''),'Participant'))) from public.team_members m left join public.profiles p on p.id=m.user_id where m.team_id=t.id),'[]'::jsonb)) into result from public.teams t join public.sessions s on s.id=t.session_id where t.id=p_team;
 return result;
end $$;

-- Transactional copy. New identifiers, new ownership, draft assets, no final asset text.
create or replace function public.copy_scenario(p_source uuid,p_team uuid,p_assets boolean,p_title text) returns uuid language plpgsql security definer set search_path='' as $$
declare src public.scenarios%rowtype; dest uuid; st public.process_steps%rowtype; a public.assets%rowtype; ns uuid; na uuid; step_map jsonb:='{}';
begin
 if auth.uid() is null or not public.scenario_access(p_source) then raise exception 'Access denied'; end if;
 select * into strict src from public.scenarios where id=p_source;
 if p_team is distinct from src.team_id then
  if not public.can_facilitate() or (src.team_id is not null and not exists(select 1 from public.teams where id=src.team_id and public.manages(session_id))) or (p_team is not null and not exists(select 1 from public.teams where id=p_team and public.manages(session_id))) then raise exception 'Access denied'; end if;
 end if;
 if (p_team is null and not public.permanent_user()) or (p_team is not null and not public.team_writable(p_team)) then raise exception 'Access denied or archived workshop'; end if;
 if length(trim(coalesce(p_title,''))) not between 1 and 300 then raise exception 'Invalid title'; end if;
 insert into public.scenarios(owner_id,team_id,title,description,frequency,trigger_text,result_text,result_destination,remarks,copied_from) values(auth.uid(),p_team,trim(p_title),src.description,src.frequency,src.trigger_text,src.result_text,src.result_destination,src.remarks,p_source) returning id into dest;
 insert into public.scenario_values(scenario_id,priority,minutes,rounds,people,reuse,reuse_details,time_use,efficiency,strategy_priority) select dest,priority,minutes,rounds,people,reuse,reuse_details,time_use,efficiency,strategy_priority from public.scenario_values where scenario_id=p_source;
 for st in select * from public.process_steps where scenario_id=p_source loop
 insert into public.process_steps(scenario_id,position,description,ai,tools) values(dest,st.position,st.description,st.ai,st.tools) returning id into ns;
 step_map:=step_map||jsonb_build_object(st.id::text,ns);
 end loop;
 if p_assets then
 for a in select * from public.assets where scenario_id=p_source loop
 insert into public.assets(scenario_id,type,title,body,status,settings) values(dest,a.type,a.title,a.body,'draft',a.settings-'Final asset') returning id into na;
 insert into public.asset_steps(scenario_id,asset_id,step_id) select dest,na,(step_map->>step_id::text)::uuid from public.asset_steps where asset_id=a.id;
 end loop;
 end if;
 return dest;
end $$;
create or replace function public.duplicate_scenario(source_id uuid) returns uuid language plpgsql security invoker set search_path='' as $$
declare s public.scenarios%rowtype;
begin
 select * into strict s from public.scenarios where id=source_id;
 return public.copy_scenario(source_id,s.team_id,true,left(s.title,293)||' (copy)');
end $$;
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
 return jsonb_build_object('teams',cardinality(tids),'scenarios',cardinality(ids),'steps',(select count(*) from public.process_steps where scenario_id=any(ids)),'assets',(select count(*) from public.assets where scenario_id=any(ids)),'requests',(select count(*) from public.help_requests where team_id=any(tids)),'memberships',(select count(*) from public.team_members where team_id=any(tids)) + case when p_kind='workshop' then (select count(*) from public.session_members where session_id=p_id) else 0 end);
end $$;

-- Only authenticated callers can invoke privileged functions.
revoke all on function public.can_facilitate(),public.grant_facilitator(text,boolean),public.team_writable(uuid),public.scenario_writable(uuid),public.create_workshop_v14(text,text,date,text[],jsonb,text,boolean),public.duplicate_workshop(uuid,text),public.workshop_roster(uuid),public.assign_participant(uuid,uuid,uuid),public.copy_scenario(uuid,uuid,boolean,text) from public,anon;
grant execute on function public.can_facilitate(),public.grant_facilitator(text,boolean),public.team_writable(uuid),public.scenario_writable(uuid),public.create_workshop_v14(text,text,date,text[],jsonb,text,boolean),public.duplicate_workshop(uuid,text),public.workshop_roster(uuid),public.assign_participant(uuid,uuid,uuid),public.copy_scenario(uuid,uuid,boolean,text) to authenticated;
do $$ begin
 if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='session_members') then alter publication supabase_realtime add table public.session_members; end if;
end $$;
commit;
