export const kinds=['prompt','skill','agent','form','sharepoint'];
export function listSetting(settings,key){try{const x=JSON.parse(settings?.[key]??'[]');return Array.isArray(x)?x.filter(v=>v&&typeof v==='object'&&!Array.isArray(v)):[]}catch{return []}}
export function coverageSummary(steps,assets,links){
 const ai=steps.filter(s=>s.ai), ids=new Set(assets.map(a=>a.id));
 const covered=ai.filter(s=>links.some(l=>l.step_id===s.id&&ids.has(l.asset_id))).length;
 return {total:ai.length,covered,validated:assets.filter(a=>a.status==='works').length};
}
export function initialAsset(kind,steps,process,priority,ro=false){
 const scope=steps.map(s=>s.description).filter(Boolean).join('\n');
 const settings={};
 if(kind==='skill')settings['Instructions']=scope;
 if(kind==='agent'){settings['Strategic goal']=priority??'';settings['Context & knowledge']=process.description??'';settings['Instructions']=scope;}
 if(kind==='sharepoint')settings['What this site is for']=process.description??'';
 return {type:kind,title:steps[0]?.description?.trim().slice(0,100)||({prompt:'Prompt',skill:'Skill',agent:'Agent',form:'Microsoft Forms',sharepoint:'SharePoint'})[kind]||kind,body:'',settings};
}
