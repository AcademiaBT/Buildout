import {metrics} from '../metrics.mjs';
export function summarize(rows){return rows.reduce((total,row)=>{const v=Array.isArray(row.scenario_values)?row.scenario_values[0]:row.scenario_values;const m=metrics({...v,efficiency:v?.efficiency??50,steps:row.process_steps??[]});for(const k of Object.keys(total))total[k]+=m[k];return total},{monthly:0,annual:0,assisted:0,saved:0})}
