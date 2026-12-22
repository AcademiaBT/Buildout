export function buildBrief(template,a,p,v,steps){
 const val=x=>String(x??'').trim()||'(not filled in yet)';
 const context=`Name: ${val(p.title)}\nWhat happens today: ${val(p.description)}\nIt starts when: ${val(p.trigger_text)}\nResult: ${val(p.result_text)}\nWhere the result goes: ${val(p.result_destination)}\nHow often: ${val(p.frequency)}, ${v.rounds??0}x per month, ${v.minutes??0} minutes each time\nPeople doing this: ${v.people??1}\nStrategic objective: ${val(v.strategy_priority)}\nImplementation priority: ${val(v.priority)}`;
 const scope=steps.map(x=>`Step ${x.position}. ${x.description} (tools: ${x.tools.join(', ')})`).join('\n')||'(no steps selected)';
 const draft=`Name: ${val(a.title)}\nInstructions: ${val(a.body)}\n`+Object.entries(a.settings??{}).map(([k,x])=>`${k}: ${val(x)}`).join('\n');
 if(a.type==='form')return template.replace('{{context}}',()=>`${context}\n${scope}\n${draft}`);
 const start=template.indexOf('## THE PROCESS'),end=template.indexOf('## HOW TO HELP ME');if(start<0||end<start)throw Error('Invalid template');
 let prefix=template.slice(0,start);if(a.type==='agent')prefix=prefix.slice(prefix.indexOf('I am building an agent'));if(a.type==='sharepoint')prefix=prefix.slice(prefix.indexOf('Help me set up Copilot'));
 return `${prefix}## THE PROCESS\n${context}\n\n## THE STEPS THIS MUST HANDLE\n${scope}\n\nBuild it for these steps only, not for the rest of the process.\n\n## MY DRAFT SO FAR\n${draft}\n\n${template.slice(end)}`;
}
