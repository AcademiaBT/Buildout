import {useEffect,useRef,useState} from 'react';
import type {SupabaseClient} from '@supabase/supabase-js';
type Watch={table:string;filter?:string};
export function useLive(db:SupabaseClient|null,enabled:boolean,key:string,watches:Watch[],refresh:()=>void|Promise<void>){
 const latest=useRef(refresh);latest.current=refresh;
 const [state,setState]=useState('connecting');
 useEffect(()=>{if(!db||!enabled){setState('idle');return}let timer:ReturnType<typeof setTimeout>;let active=true,subscribed=false,running=false,again=false;
 const status=()=>!navigator.onLine?'offline':subscribed?'live':'periodic';
 setState(navigator.onLine?'connecting':'offline');
 const perform=async()=>{if(!active)return;if(running){again=true;return}running=true;try{await latest.current();if(active)setState(status())}catch{if(active)setState(navigator.onLine?'error':'offline')}finally{running=false;if(again&&active){again=false;schedule()}}};
 const schedule=()=>{clearTimeout(timer);timer=setTimeout(()=>void perform(),350)};
 const channel=db.channel('live-'+key+'-'+Math.random().toString(36).slice(2));
 for(const w of watches)for(const event of ['INSERT','UPDATE'] as const)channel.on('postgres_changes',{event,schema:'public',table:w.table,...(w.filter?{filter:w.filter}:{})},schedule);
 channel.subscribe(s=>{if(active){subscribed=s==='SUBSCRIBED';setState(status());if(subscribed)schedule()}});
 const interval=setInterval(()=>{if(document.visibilityState==='visible')schedule()},12000);
 const offline=()=>setState('offline'); const online=()=>{setState('connecting');schedule()};
 window.addEventListener('focus',schedule);window.addEventListener('offline',offline);window.addEventListener('online',online);
 return()=>{active=false;clearInterval(interval);clearTimeout(timer);window.removeEventListener('focus',schedule);window.removeEventListener('offline',offline);window.removeEventListener('online',online);void db.removeChannel(channel)};
 },[db,enabled,key]);
 return enabled?state:'idle';
}
export function liveLabel(state:string,t:(en:string,ro:string)=>string){switch(state){case 'live':return t('● Live updates','● Actualizări live');case 'offline':return t('Offline','Offline');case 'error':return t('Sync error','Eroare sincronizare');case 'idle':return t('Not connected to a workspace','Niciun spațiu selectat');case 'connecting':return t('Connecting…','Conectare…');default:return t('Periodic sync','Actualizare periodică')}}
