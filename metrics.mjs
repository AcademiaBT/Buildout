export function metrics({minutes,rounds,people,steps,efficiency=50}) {
 const n=x=>Math.max(0,Number(x)||0); const monthly=n(minutes)*n(rounds)*n(people)/60;
 const ai=steps.filter(s=>s.ai).length; const assisted=steps.length?monthly*ai/steps.length:0;
 return {monthly,annual:monthly*12,assisted,saved:assisted*Math.min(100,n(efficiency))/100};
}
export function progress(s){
 const steps=s.steps||[], assets=s.assets||[], ai=steps.filter(x=>x.ai);
 const text=x=>typeof x==='string'&&x.trim().length>0;
 const groups=[[text(s.description),!!s.frequency],[text(s.trigger),steps.length>=4&&steps.length<=10,steps.length>0&&steps.every(x=>x.tools?.length),steps.length>0&&!steps.at(-1).ai,text(s.result)],[!!s.priority,s.minutes>0&&s.rounds>0&&s.people>0,text(s.timeUse),!!s.reuse],[...ai.map(x=>assets.some(a=>a.stepIds.includes(x.id))),...assets.map(a=>a.status==='works')]];
 const done=groups.flat().filter(Boolean).length, total=groups.flat().length;
 return {done,total,percent:Math.round(100*done/total),groups:groups.map(g=>g.length?Math.round(100*g.filter(Boolean).length/g.length):0)};
}
