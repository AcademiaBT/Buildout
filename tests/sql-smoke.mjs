import {PGlite} from '@electric-sql/pglite';import fs from 'node:fs';import assert from 'node:assert/strict';
const db=new PGlite();
import {fileURLToPath} from 'node:url';
const root=fileURLToPath(new URL('../supabase',import.meta.url));
await db.exec(`create role anon; create role authenticated; create role service_role; create schema auth; create table auth.users(id uuid primary key); create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('app.uid',true),'')::uuid $$; create function auth.jwt() returns jsonb language sql stable as $$ select jsonb_build_object('is_anonymous',coalesce(current_setting('app.anonymous',true),'false')='true') $$; grant usage on schema auth,public to authenticated,anon; create publication supabase_realtime;`);
for(const f of fs.readdirSync(root+'/migrations').sort()){await db.exec(fs.readFileSync(root+'/migrations/'+f,'utf8'));console.log('PASS',f)}
await db.exec(fs.readFileSync(root+'/seed.sql','utf8'));await db.exec(fs.readFileSync(root+'/migrations/007_collaboration.sql','utf8'));console.log('PASS 007 rerun');await db.exec(fs.readFileSync(root+'/migrations/008_studio_workflow.sql','utf8'));console.log('PASS 008 rerun');
const u1='10000000-0000-0000-0000-000000000001',u2='10000000-0000-0000-0000-000000000002',u3='10000000-0000-0000-0000-000000000003',sid='20000000-0000-0000-0000-000000000001',t1='30000000-0000-0000-0000-000000000001',t2='30000000-0000-0000-0000-000000000002',sc='40000000-0000-0000-0000-000000000001';
await db.exec(`insert into auth.users values ('${u1}'),('${u2}'),('${u3}'); insert into public.sessions(id,owner_id,name,code) values('${sid}','${u1}','Pilot','ABCDEF'); insert into public.teams(id,session_id,name) values('${t1}','${sid}','A'),('${t2}','${sid}','B'); insert into public.session_members values('${sid}','${u2}','participant'),('${sid}','${u3}','participant'); insert into public.team_members values('${t1}','${u2}'),('${t2}','${u3}'); insert into public.scenarios(id,owner_id,team_id,title) values('${sc}','${u2}','${t1}','Test'); insert into public.scenario_values(scenario_id,minutes,rounds,people) values('${sc}',15,100,2);`);
async function user(id){await db.exec(`reset role; set app.uid='${id}'; set role authenticated;`)}
await user(u2);
let r=await db.query(`update public.scenarios set description='saved' where id='${sc}' and revision=0 returning revision`);assert.equal(Number(r.rows[0].revision),1);r=await db.query(`update public.scenarios set description='stale' where id='${sc}' and revision=0 returning revision`);assert.equal(r.rows.length,0);console.log('PASS revision guard and stale update');
r=await db.query(`select public.duplicate_scenario('${sc}') as id`);assert.ok(r.rows[0].id);console.log('PASS duplicate with new columns');
r=await db.query(`insert into public.help_requests(team_id,message,reply) values('${t1}','help','forged') returning id,reply`);assert.equal(r.rows[0].reply,'');let hid=r.rows[0].id;console.log('PASS learner cannot forge reply');
r=await db.query(`update public.help_requests set reply='forged' where id='${hid}' returning id`);assert.equal(r.rows.length,0);
await user(u3);await assert.rejects(db.query("select public.team_context('"+t1+"')"),/Access denied/);r=await db.query(`select id from public.scenarios where id='${sc}'`);assert.equal(r.rows.length,0);r=await db.query(`select id from public.help_requests where id='${hid}'`);assert.equal(r.rows.length,0);console.log('PASS other team cannot read scenario/help');
await user(u1);r=await db.query(`update public.help_requests set reply='ok',resolved=true where id='${hid}' returning reply`);assert.equal(r.rows[0].reply,'ok');
await user(u2);r=await db.query(`select public.team_context('${t1}') as context`);assert.equal(r.rows[0].context.workshop,'Pilot');console.log('PASS team context scoped');r=await db.query(`select reply,resolved from public.help_requests where id='${hid}'`);assert.equal(r.rows[0].reply,'ok');assert.equal(r.rows[0].resolved,true);console.log('PASS facilitator response visible to learner');
// v1.2: authorization, atomic ordering, guidance, archive, and deletion.
await user(u2);await assert.rejects(db.query(`select public.delete_impact('scenario','${sc}')`),/Access denied/);
r=await db.query(`select public.scenario_guidance('${sc}') as g`);assert.ok(Array.isArray(r.rows[0].g.priorities));
const a='50000000-0000-0000-0000-000000000001',b='50000000-0000-0000-0000-000000000002';
await db.exec(`insert into public.process_steps(id,scenario_id,position,description,ai,tools) values ('${a}','${sc}',1,'One',true,array['Excel']),('${b}','${sc}',2,'Two',false,array['Outlook']);`);
await db.query(`select public.swap_steps('${sc}','${a}','${b}',0,0)`);r=await db.query(`select id,position from public.process_steps where scenario_id='${sc}' order by position`);assert.equal(r.rows[0].id,b);
await assert.rejects(db.query(`select public.swap_steps('${sc}','${a}','${b}',0,0)`),/Concurrent edit/);
await user(u3);await assert.rejects(db.query(`select public.scenario_guidance('${sc}')`),/Access denied/);
await user(u1);await db.exec(`update public.sessions set archived=true where id='${sid}'`);r=await db.query(`select active from public.sessions where id='${sid}'`);assert.equal(r.rows[0].active,false);
await assert.rejects(db.query(`select public.delete_confirmed('scenario','${sc}','{}'::jsonb)`),/Impact changed/);
r=await db.query(`select public.delete_impact('scenario','${sc}') as impact`);assert.equal(r.rows[0].impact.steps,2);
await db.query(`select public.delete_confirmed('scenario','${sc}',public.delete_impact('scenario','${sc}'))`);r=await db.query(`select id from public.scenarios where id='${sc}'`);assert.equal(r.rows.length,0);
r=await db.query(`select id from public.teams where id='${t2}'`);assert.equal(r.rows.length,1);console.log('PASS v1.2 guidance, reorder/stale rejection, archive, scoped delete');
await db.close();
