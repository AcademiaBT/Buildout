export const kinds:string[];
export function listSetting(settings:Record<string,string>|undefined,key:string):Record<string,string>[];
export function coverageSummary(steps:{id:string;ai:boolean}[],assets:{id:string;status:string}[],links:{step_id:string;asset_id:string}[]):{total:number;covered:number;validated:number};
export function initialAsset(kind:string,steps:{description:string}[],process:{description:string},priority:string|null,ro?:boolean):{type:string;title:string;body:string;settings:Record<string,string>};
