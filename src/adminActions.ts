import type {SupabaseClient} from '@supabase/supabase-js';
export async function confirmedDelete(db:SupabaseClient,kind:'scenario'|'team'|'workshop',id:string,name:string,t:(en:string,ro:string)=>string){
 const preview=await db.rpc('delete_impact',{p_kind:kind,p_id:id});if(preview.error)throw preview.error;
 const labels:Record<string,string>={teams:t('Teams','Echipe'),scenarios:t('Scenarios','Scenarii'),steps:t('Steps','Pași'),assets:t('Assets','Soluții'),requests:t('Requests','Solicitări'),memberships:t('Membership records','Înscrieri'),catalog_offers:t('Catalog topics','Teme din catalog'),catalog_claims:t('Catalog selections','Alegeri din catalog')};
 const result=prompt(t('Permanent deletion — cannot be undone. Type the exact name to confirm:','Ștergere definitivă — ireversibilă. Scrie exact denumirea pentru confirmare:')+'\n'+name+'\n'+Object.entries(preview.data??{}).map(([k,v])=>(labels[k]??k)+': '+v).join('\n'));
 if(result!==name)return false;
 const r=await db.rpc('delete_confirmed',{p_kind:kind,p_id:id,p_impact:preview.data});if(r.error)throw r.error;return true;
}
