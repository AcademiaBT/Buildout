import {useEffect,useRef,useState} from 'react';
import type {SupabaseClient} from '@supabase/supabase-js';
type Watch={table:string;filter?:string};
// Polling is a recovery path for missed/deleted events and reconnects. RLS stays authoritative.
export function useLive(db:SupabaseClient|null,enabled:boolean,key:string,watches:Watch[],refresh:()=>void){
 const latest=useRef(refresh);latest.current=refresh;
 const [state,setState]=useState('connecting');
 useEffect(()=>{if(!db||!enabled)return;let timer:ReturnType<typeof setTimeout>;let active=true;
 const schedule=()=>{clearTimeout(timer);timer=setTimeout(()=>{if(active)latest.current()},350)};
 const channel=db.channel('live-'+key+'-'+Math.random().toString(36).slice(2));
 // DELETE events are recovered by polling, not subscribed to: their authorization/filter semantics differ.
 for(const w of watches)for(const event of ['INSERT','UPDATE'] as const)channel.on('postgres_changes',{event,schema:'public',table:w.table,...(w.filter?{filter:w.filter}:{})},schedule);
 channel.subscribe(status=>{if(active){setState(status==='SUBSCRIBED'?'live':'reconnecting');if(status==='SUBSCRIBED')schedule()}});
 const interval=setInterval(()=>{if(document.visibilityState==='visible')schedule()},12000);
 window.addEventListener('focus',schedule);
 return()=>{active=false;clearInterval(interval);clearTimeout(timer);window.removeEventListener('focus',schedule);void db.removeChannel(channel)};
 },[db,enabled,key]);
 return state;
}
