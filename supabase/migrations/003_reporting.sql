begin;
create function public.duplicate_scenario(source_id uuid) returns uuid language plpgsql security invoker set search_path='' as $$
declare src public.scenarios%rowtype; dest uuid; st public.process_steps%rowtype; a public.assets%rowtype; new_step uuid; new_asset uuid; step_map jsonb:='{}';
begin
 select * into strict src from public.scenarios where id=source_id;
 insert into public.scenarios(team_id,title,description,frequency,trigger_text,result_text,remarks) values(src.team_id,src.title||' (copy)',src.description,src.frequency,src.trigger_text,src.result_text,src.remarks) returning id into dest;
 insert into public.scenario_values select dest,priority,minutes,rounds,people,reuse,reuse_details,time_use,efficiency from public.scenario_values where scenario_id=source_id;
 for st in select * from public.process_steps where scenario_id=source_id loop
 insert into public.process_steps(scenario_id,position,description,ai,tools) values(dest,st.position,st.description,st.ai,st.tools) returning id into new_step;
 step_map:=step_map||jsonb_build_object(st.id::text,new_step);
 end loop;
 for a in select * from public.assets where scenario_id=source_id loop
 insert into public.assets(scenario_id,type,title,body,status,settings) values(dest,a.type,a.title,a.body,'draft',a.settings) returning id into new_asset;
 insert into public.asset_steps(scenario_id,asset_id,step_id) select dest,new_asset,(step_map->>step_id::text)::uuid from public.asset_steps where asset_id=a.id;
 end loop;
 return dest;
end $$;
revoke all on function public.duplicate_scenario(uuid) from public,anon;
grant execute on function public.duplicate_scenario(uuid) to authenticated;
do $$ declare t text; begin foreach t in array array['scenarios','process_steps','scenario_values','assets','asset_steps'] loop if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename=t) then execute format('alter publication supabase_realtime add table public.%I',t); end if; end loop; end $$;
commit;
