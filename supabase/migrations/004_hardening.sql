begin;
-- Prevent direct reassignment of child rows and ownership fields.
revoke update on public.process_steps, public.assets, public.scenario_values, public.asset_steps, public.teams from authenticated;
grant update(description,ai,tools,position) on public.process_steps to authenticated;
grant update(title,body,status,settings) on public.assets to authenticated;
grant update(priority,minutes,rounds,people,reuse,reuse_details,time_use,efficiency,scenario_id) on public.scenario_values to authenticated;
grant update(name) on public.teams to authenticated;
create function public.guard_value_scope() returns trigger language plpgsql set search_path='' as $$ begin if new.scenario_id is distinct from old.scenario_id then raise exception 'Scenario scope is immutable'; end if; return new; end $$;
create trigger value_scope before update on public.scenario_values for each row execute function public.guard_value_scope();
-- Invitations must be checked via RPC, not direct client inserts.
revoke insert on public.sessions from authenticated;
-- Membership changes are not exposed by the UI; prevent direct role escalation.
revoke insert,update,delete on public.session_members,public.team_members from authenticated;
-- Remove default anonymous execution of authorization helpers.
revoke execute on function public.is_admin(),public.manages(uuid),public.team_access(uuid),public.scenario_access(uuid),public.permanent_user() from public,anon;
grant execute on function public.is_admin(),public.manages(uuid),public.team_access(uuid),public.scenario_access(uuid),public.permanent_user() to authenticated;
commit;
