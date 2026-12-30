# Local, simulated Supabase only. No real data or external requests.
import json,base64,time,threading,os
from pathlib import Path
from http.server import ThreadingHTTPServer,SimpleHTTPRequestHandler
from urllib.parse import urlparse,parse_qs
from playwright.sync_api import sync_playwright
ROOT=Path(__file__).resolve().parents[1]
class H(SimpleHTTPRequestHandler):
 def translate_path(self,path):
  return str(ROOT/'dist'/path.split('/Buildout/',1)[-1].split('?',1)[0])
 def log_message(self,*a):pass
server=ThreadingHTTPServer(('127.0.0.1',0),H);threading.Thread(target=server.serve_forever,daemon=True).start()
uid='10000000-0000-0000-0000-000000000001';sid='20000000-0000-0000-0000-000000000001'
user={'id':uid,'email':'demo@example.invalid','aud':'authenticated','role':'authenticated','is_anonymous':False,'app_metadata':{},'user_metadata':{},'created_at':'2026-01-01T00:00:00Z'}
def b64(x):return base64.urlsafe_b64encode(json.dumps(x).encode()).decode().strip('=')
session={'access_token':b64({'alg':'HS256'})+'.'+b64({'sub':uid,'exp':int(time.time())+50000,'role':'authenticated'})+'.signature','refresh_token':'fake','expires_at':int(time.time())+50000,'expires_in':50000,'token_type':'bearer','user':user}
scenario={'id':sid,'owner_id':uid,'team_id':None,'title':'Pilot scenario','description':'Monthly recurring report','frequency':'monthly','trigger_text':'New request','result_text':'Report','result_destination':'Shared folder','remarks':'','completed':False,'archived':False,'revision':0}
steps=[{'id':f'step-{i}','scenario_id':sid,'position':i+1,'description':f'Action {i+1}','ai':i<4,'tools':['Excel'],'revision':0} for i in range(13)]
values={'scenario_id':sid,'priority':'high','strategy_priority':'Operational efficiency','minutes':1200,'rounds':1,'people':5,'reuse':'maybe','reuse_details':'','time_use':'Analysis','efficiency':None,'revision':0}
tables={'scenarios':[scenario],'process_steps':steps,'profiles':[{'id':uid,'display_name':'Demo'}],'scenario_values':[values],'assets':[],'asset_steps':[],'prompt_templates':[],'sessions':[],'teams':[],'help_requests':[]}
def route(r):
 req=r.request;u=urlparse(req.url)
 if u.hostname!='test-buildout.invalid': r.abort();return
 cors={'access-control-allow-origin':'*','access-control-allow-headers':'*','access-control-allow-methods':'*'}
 def respond(obj,status=200):r.fulfill(status=status,content_type='application/json',headers=cors,body=json.dumps(obj))
 if req.method=='OPTIONS':respond({});return
 if '/auth/v1/user' in u.path:respond(user);return
 if '/rpc/' in u.path:
  if u.path.endswith('/is_admin'):respond(False)
  elif u.path.endswith('/can_facilitate'):respond(True)
  elif u.path.endswith('/workshop_roster'):respond([])
  elif u.path.endswith('/create_workshop_v14'):
   body=req.post_data_json; wid='workshop-demo'; rooms=[{'id':f'team-{i}','name':n,'session_id':wid,'scenarios':[]} for i,n in enumerate(body['p_teams'])]; tables['teams'].extend(rooms);tables['sessions'].append({'id':wid,'name':body['p_name'],'code':'ABCDEF','active':body['p_open'],'archived':False,'strategy_options':body['p_priorities'],'description':body['p_description'],'example_process':body['p_example'],'workshop_date':body['p_date'],'launched_at':None,'teams':rooms,'session_members':[]});respond(wid)
  elif u.path.endswith('/scenario_guidance'):respond({'priorities':[],'example':'Sample workflow'})
  elif u.path.endswith('/swap_steps'):
   body=req.post_data_json; a=next(x for x in steps if x['id']==body['p_a']);b=next(x for x in steps if x['id']==body['p_b']);a['position'],b['position']=b['position'],a['position'];a['revision']+=1;b['revision']+=1;respond(None)
  else:respond(None)
  return
 table=u.path.split('/')[-1];rows=tables.get(table,[]);q=parse_qs(u.query)
 def matches(x):
  return all(not v[0].startswith('eq.') or str(x.get(k)).lower()==v[0][3:].lower() for k,v in q.items())
 selected=[x for x in rows if matches(x)]
 if req.method=='PATCH':
  for x in selected:x.update(req.post_data_json);x['revision']=x.get('revision',0)+1
 elif req.method=='POST':
  payload=req.post_data_json; selected=[]
  for item in (payload if isinstance(payload,list) else [payload]):
   x={'id':f'{table}-{len(rows)}','description':'','ai':False,'tools':[],'revision':0,'status':'draft','body':'','settings':{},**item};rows.append(x);selected.append(x)
 elif req.method=='DELETE':
  for x in selected:rows.remove(x)
 if table=='process_steps':selected=sorted(selected,key=lambda x:x['position'])
 single='object+json' in req.headers.get('accept','')
 respond(selected[0] if single and selected else (None if single else selected))
with sync_playwright() as pw:
 browser=pw.chromium.launch(**({'executable_path':os.environ['PLAYWRIGHT_CHROMIUM_EXECUTABLE']} if os.environ.get('PLAYWRIGHT_CHROMIUM_EXECUTABLE') else {}),args=['--no-sandbox'])
 page=browser.new_page(viewport={'width':1360,'height':900})
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.route('https://**/*',route)
 page.add_init_script("localStorage.setItem('sb-test-buildout-auth-token',"+json.dumps(json.dumps(session))+");localStorage.setItem('buildout-space-"+uid+"', JSON.stringify({personal:true}));localStorage.setItem('buildout-language','en')")
 page.goto(f'http://127.0.0.1:{server.server_port}/Buildout/')
 page.get_by_role('button',name='Open scenario →').click(timeout=15000)
 page.get_by_text('Describe the current process').wait_for()
 page.get_by_label('What happens today?').fill('Updated monthly report with notes')
 page.wait_for_timeout(1600);assert scenario['description']=='Updated monthly report with notes',scenario
 page.get_by_role('button',name='Save and continue →').click()
 page.get_by_text('Map the workflow',exact=True).wait_for()
 assert page.locator('.step').count()==13
 page.get_by_role('button',name='+ Add step',exact=True).click()
 page.wait_for_timeout(1000);assert page.locator('.step').count()==14
 page.locator('.step').last.get_by_label('Description').fill('New final action')
 page.wait_for_timeout(1400);assert steps[-1]['description']=='New final action'
 page.get_by_role('button',name='Move step up').last.click();page.wait_for_timeout(1000);assert steps[-1]['position']==13
 page.get_by_role('button',name='Save and continue →').click()
 page.get_by_text('Estimate opportunity',exact=True).wait_for()
 assert page.get_by_text('100.0 h',exact=True).count()>0
 assert page.get_by_text('1,200.0 h',exact=True).count()==0 # formatting remains numeric without thousands separators
 page.get_by_role('button',name='Save and continue →').click()
 page.get_by_text('Workflow and solutions',exact=True).wait_for()
 page.locator('.coverage-list li').first.get_by_role('button',name='+ Add / link asset').click()
 dialog=page.locator('dialog')
 assert dialog.get_by_role('checkbox').first.is_checked()
 assert dialog.get_by_role('checkbox').last.is_disabled()
 dialog.get_by_role('checkbox').nth(1).check()
 dialog.get_by_role('button',name='Create asset',exact=True).click()
 page.get_by_text('Prompt · Asset editor',exact=True).wait_for()
 assert len(tables['asset_steps'])==2
 page.get_by_label('Goal',exact=True).fill('Generate a clear summary')
 page.wait_for_timeout(1400)
 page.get_by_role('button',name='Preview generated brief').click()
 assert 'Generate a clear summary' in page.get_by_label('Generated brief',exact=True).input_value()
 page.get_by_role('button',name='Save & close').click()
 page.get_by_role('button',name='Save and continue →').click()
 page.get_by_text('Potential AI-assisted work per month').wait_for()
 assert page.locator('.coverage-list li').count()==14
 page.pdf(path=str(ROOT/'test-readout.pdf'),format='A4',print_background=True)
 page.get_by_role('button',name='Help / Manual').click()
 page.get_by_text('Help center',exact=True).wait_for()
 page.get_by_role('button',name='Close',exact=True).click()
 page.set_viewport_size({'width':390,'height':844});page.wait_for_timeout(300)
 assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth+2'),page.evaluate('document.documentElement.scrollWidth')
 assert not errors,errors
 print('PASS: simulated sign-in, editor navigation, autosave, 13+ steps, add, reorder, metrics, help, mobile no overflow')
 page.set_viewport_size({'width':1360,'height':900})
 page.get_by_role('button',name='Back to workspace').click()
 page.get_by_role('button',name='Workshops',exact=True).click()
 page.get_by_role('button',name='+ New workshop',exact=True).click()
 page.get_by_label('Workshop name',exact=True).fill('Workshop demo')
 page.get_by_role('button',name='Continue',exact=True).click()
 page.get_by_role('button',name='Generate 2',exact=True).click()
 page.get_by_role('button',name='Continue',exact=True).click()
 page.get_by_role('button',name='Continue',exact=True).click()
 page.get_by_role('button',name='Create workshop',exact=True).click()
 page.get_by_text('Invitation code: ABCDEF',exact=True).wait_for()
 assert tables['sessions'][0]['active'] is False
 page.get_by_role('button',name='All workshops').click()
 page.get_by_role('button',name='Manage workshop →').wait_for()
 page.set_viewport_size({'width':390,'height':844});page.wait_for_timeout(300)
 assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth+2')
 print('PASS: simulated v1.4 wizard draft and catalog')

 browser.close()
server.shutdown()
