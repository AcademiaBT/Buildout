export const sameSnapshot=(a,b)=>JSON.stringify(a)===JSON.stringify(b);
export function classifySnapshot(local,baseline,remote){
 if(baseline===null||sameSnapshot(local,baseline))return 'accept';
 if(sameSnapshot(remote,baseline))return 'keep-local';
 return 'conflict';
}
export const briefSettings=settings=>Object.fromEntries(Object.entries(settings??{}).filter(([key])=>key!=='Final asset'));
