-- Additive, rerunnable; no existing data removed. Apply after 006.
begin;
alter table public.scenarios add column if not exists revision bigint not null default 0;
alter table public.process_steps add column if not exists revision bigint not null default 0;
alter table public.scenario_values add column if not exists revision bigint not null default 0;
alter table public.assets add column if not exists revision bigint not null default 0;
alter table public.help_requests add column if not exists reply text not null default '';
alter table public.help_requests add column if not exists created_at timestamptz not null default now();
alter table public.help_requests add column if not exists resolved_at timestamptz;
create or replace function public.bump_revision() returns trigger language plpgsql set search_path='' as $$
begin new.revision:=old.revision+1; return new; end $$;
revoke all on function public.bump_revision() from public,anon,authenticated;
do $$ declare t text; begin
 foreach t in array array['scenarios','process_steps','scenario_values','assets'] loop
 execute format('drop trigger if exists revision_guard on public.%I',t);
 execute format('create trigger revision_guard before update on public.%I for each row execute function public.bump_revision()',t);
 end loop;
 foreach t in array array['teams','team_members','help_requests','sessions'] loop
 if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename=t) then
 execute format('alter publication supabase_realtime add table public.%I',t);
 end if;
 end loop;
end $$;
grant update(reply,resolved_at) on public.help_requests to authenticated;
-- Learners may not submit a forged facilitator response, even with table INSERT grants.
create or replace function public.guard_help_insert() returns trigger language plpgsql set search_path='' as $$
begin new.reply:=''; new.resolved_at:=null; new.created_at:=now(); return new; end $$;
revoke all on function public.guard_help_insert() from public,anon,authenticated;
drop trigger if exists help_insert_guard on public.help_requests;
create trigger help_insert_guard before insert on public.help_requests for each row execute function public.guard_help_insert();
create or replace function public.duplicate_scenario(source_id uuid) returns uuid language plpgsql security invoker set search_path='' as $$
declare src public.scenarios%rowtype; dest uuid; st public.process_steps%rowtype; a public.assets%rowtype; new_step uuid; new_asset uuid; step_map jsonb:='{}';
begin
 select * into strict src from public.scenarios where id=source_id;
 insert into public.scenarios(team_id,title,description,frequency,trigger_text,result_text,remarks) values(src.team_id,src.title||' (copy)',src.description,src.frequency,src.trigger_text,src.result_text,src.remarks) returning id into dest;
 insert into public.scenario_values(scenario_id,priority,minutes,rounds,people,reuse,reuse_details,time_use,efficiency) select dest,priority,minutes,rounds,people,reuse,reuse_details,time_use,efficiency from public.scenario_values where scenario_id=source_id;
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

-- Return only the context of a team the caller is allowed to access.
create or replace function public.team_context(p_team uuid) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare result jsonb;
begin
 if auth.uid() is null or not public.team_access(p_team) then raise exception 'Access denied'; end if;
 select jsonb_build_object('workshop',s.name,'members',coalesce(
   (select jsonb_agg(jsonb_build_object('name',coalesce(nullif(p.display_name,''),'Participant')))
    from public.team_members m left join public.profiles p on p.id=m.user_id where m.team_id=t.id),'[]'::jsonb))
 into result from public.teams t join public.sessions s on s.id=t.session_id where t.id=p_team;
 return result;
end $$;
revoke all on function public.team_context(uuid) from public,anon;
grant execute on function public.team_context(uuid) to authenticated;
commit;
