begin;
-- Six-character invitation codes. Existing codes remain valid.
create function public.create_workshop(p_name text) returns uuid language plpgsql security definer set search_path='' as $$
declare sid uuid; candidate text;
begin
 if not public.permanent_user() or length(trim(coalesce(p_name,''))) not between 1 and 150 then raise exception 'Invalid workshop'; end if;
 loop
 candidate := upper(substr(replace(gen_random_uuid()::text,'-',''),1,6));
 insert into public.sessions(owner_id,name,code) values(auth.uid(),trim(p_name),candidate) on conflict(code) do nothing returning id into sid;
 exit when sid is not null;
 end loop;
 return sid;
end $$;
revoke all on function public.create_workshop(text) from public,anon;
grant execute on function public.create_workshop(text) to authenticated;
-- Limit direct changes to fields used by the dashboard.
revoke update on public.sessions from authenticated;
grant update(name,active) on public.sessions to authenticated;
revoke update on public.help_requests from authenticated;
grant update(resolved) on public.help_requests to authenticated;
commit;
