export function metrics({minutes,rounds,people,steps=[],efficiency=null}) {
 const n=x=>Math.max(0,Number(x)||0);const monthly=n(minutes)*n(rounds)*n(people)/60;
 const assisted=steps.length?monthly*steps.filter(s=>s.ai).length/steps.length:0;
 const saved=efficiency==null||efficiency===''?null:assisted*Math.min(100,n(efficiency))/100;
 return {monthly,annual:monthly*12,assisted,saved};
}
export function progress(s){
 const steps=s.steps||[],assets=s.assets||[],ai=steps.filter(x=>x.ai),text=x=>typeof x==='string'&&x.trim().length>0;
 const groups=[[text(s.description),!!s.frequency],[text(s.trigger),steps.length>0&&steps.every(x=>text(x.description)),steps.length>0&&steps.every(x=>x.tools?.some(text)),steps.length>0&&!steps.at(-1).ai,text(s.result),text(s.destination)],[!!s.strategyPriority,s.minutes>0&&s.rounds>0&&s.people>0,text(s.timeUse),!!s.reuse],[...ai.map(x=>assets.some(a=>a.stepIds.includes(x.id)))]];
 const done=groups.flat().filter(Boolean).length,total=groups.flat().length;
 return {done,total,percent:Math.round(100*done/total),groups:groups.map(g=>g.length?Math.round(100*g.filter(Boolean).length/g.length):100)};
}
