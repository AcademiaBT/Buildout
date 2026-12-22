-- Additive migration for Studio v1.2. Run after 007; test on a backup first.
begin;
alter table public.sessions add column if not exists archived boolean not null default false;
alter table public.sessions add column if not exists strategy_options jsonb not null default '[]';
alter table public.sessions add column if not exists example_process text not null default '';
alter table public.scenarios add column if not exists result_destination text not null default '';
alter table public.scenario_values add column if not exists strategy_priority text;
grant update(archived,strategy_options,example_process) on public.sessions to authenticated;
grant update(result_destination) on public.scenarios to authenticated;
grant update(strategy_priority) on public.scenario_values to authenticated;

-- Context only for a caller who can access that scenario. No invitation code.
create or replace function public.scenario_guidance(p_id uuid) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare answer jsonb;
begin
 if auth.uid() is null or not public.scenario_access(p_id) then raise exception 'Access denied'; end if;
 select jsonb_build_object('priorities',coalesce(s.strategy_options,'[]'::jsonb),'example',coalesce(s.example_process,'')) into answer
 from public.scenarios c left join public.teams t on t.id=c.team_id left join public.sessions s on s.id=t.session_id where c.id=p_id;
 return answer;
end $$;
revoke all on function public.scenario_guidance(uuid) from public,anon;
grant execute on function public.scenario_guidance(uuid) to authenticated;

-- Reorder two steps in one transaction, maintaining identity and coverage.
create or replace function public.swap_steps(p_scenario uuid,p_a uuid,p_b uuid,p_ra bigint,p_rb bigint) returns void
language plpgsql security invoker set search_path='' as $$
declare a public.process_steps%rowtype; b public.process_steps%rowtype;
begin
 if p_a=p_b or not public.scenario_access(p_scenario) then raise exception 'Access denied'; end if;
 perform 1 from public.process_steps where scenario_id=p_scenario and id in (p_a,p_b) order by id for update;
 select * into strict a from public.process_steps where id=p_a and scenario_id=p_scenario;
 select * into strict b from public.process_steps where id=p_b and scenario_id=p_scenario;
 if a.revision<>p_ra or b.revision<>p_rb then raise exception 'Concurrent edit detected'; end if;
 update public.process_steps set position=case when id=p_a then b.position else a.position end where scenario_id=p_scenario and id in (p_a,p_b);
end $$;
revoke all on function public.swap_steps(uuid,uuid,uuid,bigint,bigint) from public,anon;
grant execute on function public.swap_steps(uuid,uuid,uuid,bigint,bigint) to authenticated;

-- Deletion is intentionally narrower than editing: own personal scenario, or workshop manager.
-- Preview returns affected counts; delete checks those same counts before committing.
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
 return jsonb_build_object('teams',cardinality(tids),'scenarios',cardinality(ids),'steps',(select count(*) from public.process_steps where scenario_id=any(ids)),'assets',(select count(*) from public.assets where scenario_id=any(ids)),'requests',(select count(*) from public.help_requests where team_id=any(tids)),'memberships',(select count(*) from public.team_members where team_id=any(tids)) + case when p_kind='workshop' then (select count(*) from public.session_members where session_id=p_id) else 0 end);
end $$;
create or replace function public.delete_confirmed(p_kind text,p_id uuid,p_impact jsonb) returns void
language plpgsql security definer set search_path='' as $$
begin
 -- Lock affected tables against concurrent writes during impact verification and cascade.
 perform public.delete_impact(p_kind,p_id);
 lock table public.sessions,public.teams,public.session_members,public.team_members,public.scenarios,public.process_steps,public.scenario_values,public.assets,public.asset_steps,public.help_requests in share row exclusive mode;
 if public.delete_impact(p_kind,p_id) is distinct from p_impact then raise exception 'Impact changed; preview again'; end if;
 if p_kind='scenario' then delete from public.scenarios where id=p_id;
 elsif p_kind='team' then delete from public.teams where id=p_id;
 elsif p_kind='workshop' then delete from public.sessions where id=p_id;
 end if;
end $$;
revoke all on function public.delete_impact(text,uuid),public.delete_confirmed(text,uuid,jsonb) from public,anon;
grant execute on function public.delete_impact(text,uuid),public.delete_confirmed(text,uuid,jsonb) to authenticated;

-- Bound and validate the shape of facilitator-supplied guidance.
create or replace function public.guard_workshop_guidance() returns trigger language plpgsql set search_path='' as $$
declare item jsonb; names text[]:='{}'; name text;
begin
 if jsonb_typeof(new.strategy_options) is distinct from 'array' or jsonb_array_length(new.strategy_options)>30 or length(new.example_process)>20000 then raise exception 'Invalid workshop guidance'; end if;
 for item in select value from jsonb_array_elements(new.strategy_options) loop
  if jsonb_typeof(item) is distinct from 'object' or jsonb_typeof(item->'title') is distinct from 'string' or jsonb_typeof(item->'description') is distinct from 'string' then raise exception 'Invalid priority'; end if;
  name:=lower(btrim(item->>'title'));
  if length(name) not between 1 and 150 or length(item->>'description')>1500 or name=any(names) then raise exception 'Invalid or duplicate priority'; end if;
  names:=array_append(names,name);
 end loop;
 return new;
end $$;
drop trigger if exists guidance_guard on public.sessions;
create trigger guidance_guard before insert or update of strategy_options,example_process on public.sessions for each row execute function public.guard_workshop_guidance();

-- Archived sessions cannot accept new joins, even if a stale client reopens joining.
create or replace function public.guard_archived_session() returns trigger language plpgsql set search_path='' as $$
begin if new.archived then new.active:=false; end if; return new; end $$;
drop trigger if exists archived_session_guard on public.sessions;
create trigger archived_session_guard before insert or update on public.sessions for each row execute function public.guard_archived_session();
create or replace function public.duplicate_scenario(source_id uuid) returns uuid language plpgsql security invoker set search_path='' as $$
declare src public.scenarios%rowtype; dest uuid; st public.process_steps%rowtype; a public.assets%rowtype; new_step uuid; new_asset uuid; step_map jsonb:='{}';
begin
 select * into strict src from public.scenarios where id=source_id;
 insert into public.scenarios(team_id,title,description,frequency,trigger_text,result_text,result_destination,remarks) values(src.team_id,src.title||' (copy)',src.description,src.frequency,src.trigger_text,src.result_text,src.result_destination,src.remarks) returning id into dest;
 insert into public.scenario_values(scenario_id,priority,minutes,rounds,people,reuse,reuse_details,time_use,efficiency,strategy_priority) select dest,priority,minutes,rounds,people,reuse,reuse_details,time_use,efficiency,strategy_priority from public.scenario_values where scenario_id=source_id;
 for st in select * from public.process_steps where scenario_id=source_id loop
 insert into public.process_steps(scenario_id,position,description,ai,tools) values(dest,st.position,st.description,st.ai,st.tools) returning id into new_step;
 step_map:=step_map||jsonb_build_object(st.id::text,new_step);
 end loop;
 for a in select * from public.assets where scenario_id=source_id loop
 insert into public.assets(scenario_id,type,title,body,status,settings) values(dest,a.type,a.title,a.body,'draft',a.settings - 'Final asset') returning id into new_asset;
 insert into public.asset_steps(scenario_id,asset_id,step_id) select dest,new_asset,(step_map->>step_id::text)::uuid from public.asset_steps where asset_id=a.id;
 end loop;
 return dest;
end $$;
commit;
