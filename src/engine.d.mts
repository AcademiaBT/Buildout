export function buildBrief(template:string,a:{type:string;title:string;body:string;settings:Record<string,string>},p:{title:string;description:string;trigger_text:string;result_text:string;frequency:string;result_destination?:string},v:{rounds:number;minutes:number;people:number;priority:string;strategy_priority?:string|null},steps:{position:number;description:string;tools:string[]}[],lang?:string):string;
export const GENERATOR_VERSION:string;
export function buildContext(a:any,p:any,v:any,steps:any[]):any;

export function reviewBrief(a:any,p:any,v:any,steps:any[],lang?:string):string[];
