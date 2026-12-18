import {createContext,useContext} from 'react';
export type Language='en'|'ro';
export const LanguageContext=createContext<Language>('en');
export function useText(){const lang=useContext(LanguageContext);return (en:string,ro:string)=>lang==='ro'?ro:en}
export const terms:Record<string,string>={
 daily:'zilnic',weekly:'săptămânal',monthly:'lunar',low:'scăzută',medium:'medie',high:'ridicată',yes:'da',no:'nu',maybe:'posibil',draft:'Ciornă',needs_tweaking:'Necesită ajustări',works:'Validat',prompt:'Prompt',skill:'Skill',agent:'Agent',form:'Formular Microsoft',sharepoint:'Site SharePoint',
 'Goal':'Obiectiv','Context':'Context','Expectation':'Rezultat așteptat','What it does':'Ce face','Use it when':'Când se folosește','Description':'Descriere','Strategic goal':'Obiectiv strategic','Context & knowledge':'Context și cunoștințe','Role':'Rol','Tone & format':'Ton și format','What this site is for':'Scopul site-ului'
};
const enTerms:Record<string,string>={draft:'Draft',needs_tweaking:'Needs refinement',works:'Validated',prompt:'Prompt',skill:'Skill',agent:'Agent',form:'Microsoft Form',sharepoint:'SharePoint site'};
export const display=(value:string,lang:string)=>lang==='ro'?(terms[value]??value):(enTerms[value]??value.replaceAll('_',' '));
export function localError(e:unknown,lang:string){const s=String((e as {message?:string})?.message??e);const ro=lang==='ro';if(/Invalid session|Access denied/i.test(s))return ro?'Acces indisponibil. Verifică invitația sau contactează facilitatorul.':'Access unavailable. Check your invitation or contact the facilitator.';if(/Already assigned/i.test(s))return ro?'Ești deja membru al unei echipe. Revino în echipa ta.':'You already belong to a team. Return to your assigned team.';if(/Failed to fetch|network/i.test(s))return ro?'Conexiunea a fost întreruptă. Încearcă din nou.':'Connection interrupted. Please try again.';return s}
