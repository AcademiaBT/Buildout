export function sameSnapshot(a:unknown,b:unknown):boolean;
export function classifySnapshot(local:unknown,baseline:unknown,remote:unknown):'accept'|'keep-local'|'conflict';
export function briefSettings(settings:Record<string,string>):Record<string,string>;
