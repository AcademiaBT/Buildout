-- The Buildout v1.0: explicit Data API grants, independent of Supabase defaults.
-- Run after 001–005. Safe to reapply; no data or RLS policies are changed.
begin;

-- Normalize table-level privileges for the app's client roles only.
-- Leave service_role and other schemas/tables untouched.
revoke all privileges on table
  public.profiles, public.sessions, public.session_members,
  public.teams, public.team_members, public.scenarios,
  public.process_steps, public.scenario_values, public.assets,
  public.asset_steps, public.prompt_templates, public.help_requests
from public, anon, authenticated;

-- An anonymous Supabase Auth sign-in uses authenticated, not anon.
-- RLS policies defined in 001 continue to govern access to rows.
grant select on table
  public.profiles, public.sessions, public.session_members,
  public.teams, public.team_members, public.scenarios,
  public.process_steps, public.scenario_values, public.assets,
  public.asset_steps, public.prompt_templates, public.help_requests
to authenticated;

grant insert on table
  public.teams, public.scenarios, public.process_steps,
  public.scenario_values, public.assets, public.asset_steps,
  public.help_requests
to authenticated;

grant delete on table
  public.process_steps, public.assets, public.asset_steps,
  public.scenario_values
to authenticated;

-- Retain the column restrictions from migrations 002, 004 and 005.
-- Membership and profile writes remain restricted to trusted RPCs/admin SQL.
grant update (name, active) on public.sessions to authenticated;
grant update (name) on public.teams to authenticated;
grant update (title, description, frequency, trigger_text, result_text,
              remarks, completed, archived) on public.scenarios to authenticated;
grant update (description, ai, tools, position) on public.process_steps to authenticated;
grant update (priority, minutes, rounds, people, reuse, reuse_details,
              time_use, efficiency, scenario_id) on public.scenario_values to authenticated;
grant update (title, body, status, settings) on public.assets to authenticated;
grant update (body) on public.prompt_templates to authenticated;
grant update (resolved) on public.help_requests to authenticated;

commit;
