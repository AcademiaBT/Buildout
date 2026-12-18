begin;
-- Profiles are privileged: only trusted server-side functions and SQL administrators write them.
revoke insert, update, delete, truncate on public.profiles from anon, authenticated;
-- Remove destructive privileges not used by the application.
revoke delete on public.sessions, public.teams, public.scenarios, public.help_requests from authenticated;
-- Prevent direct mutation of session identity and scope.
revoke update on public.scenarios from authenticated;
grant update(title,description,frequency,trigger_text,result_text,remarks,completed,archived) on public.scenarios to authenticated;
-- Explicitly remove access by unauthenticated callers.
revoke all on public.profiles, public.sessions, public.session_members, public.teams, public.team_members, public.scenarios, public.process_steps, public.scenario_values, public.assets, public.asset_steps, public.prompt_templates, public.help_requests from anon;
commit;
