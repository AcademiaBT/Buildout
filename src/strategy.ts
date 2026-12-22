export type Strategy={title:string;description:string;key?:string};
export const defaultStrategies=(ro:boolean):Strategy[]=>ro?[
 {key:'operational',title:'Eficiență operațională',description:'Simplifică activitățile și reduce timpul de lucru.'},
 {key:'innovation',title:'Inovație și transformare digitală',description:'Îmbunătățește procesele prin tehnologie și AI.'},
 {key:'quality',title:'Calitate și experiența beneficiarului',description:'Crește calitatea serviciilor și rezultatelor.'}
]:[
 {key:'operational',title:'Operational efficiency',description:'Simplify tasks and reduce manual work.'},
 {key:'innovation',title:'Innovation and digital transformation',description:'Improve processes through technology and AI.'},
 {key:'quality',title:'Quality and customer experience',description:'Improve service quality and outcomes.'}
];

export function strategyLabel(value:string|null|undefined,ro:boolean,strategies:Strategy[]=defaultStrategies(ro)){return strategies.find(x=>(x.key??x.title)===value)?.title??value??'—'}
