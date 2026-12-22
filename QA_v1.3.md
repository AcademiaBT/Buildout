# QA Studio v1.3 RC — 22 decembrie 2026

## Executat local
- TypeScript și Vite build cu configurație fictivă Supabase: PASS.
- 19 teste Node: PASS, inclusiv 13 pași, 4 AI, 5 ciorne, 4/4 acoperire distinctă, 40 h/lună și 12,3 h potențial asistate, fără final asset în brief. 
- Test Playwright extins, dar **NEEXECUTAT**: wrapperul /usr/bin/chromium există, executabilul real lipsește. Nu s-a verificat vizual raportul PDF, mobilul, clipboardul și integrarea reală Supabase.
- Niciun apel de scriere în Supabase live. Nu am rulat SQL și nu am publicat în GitHub.
- Crearea unei soluții și asocierea sunt două operații; dacă legarea eșuează, ciorna rămâne recuperabilă. Mesajul cere să refaci legăturile din editor. Nu este tranzacție atomică.
- Brief-urile sunt generate local, nu prin API Copilot; deschiderea Copilot/Forms/SharePoint și compatibilitatea cu tenantul trebuie testate. SKILL.md și sharepoint.md sunt exporturi ale textului revizuit, nu import automat; skill-urile SharePoint sunt exportate consolidat, nu ZIP cu fișiere individuale. 
- Verificarea main remote și testele reale sunt condiții pentru acceptare, nu declarate realizate.

## Test manual în preview
1. Autentificare facilitator, participant și workspace personal. Deschide scenariu existent; verifică date, navigare, auto-save și status. Testează RO și EN.
2. Mapează 13 pași fictivi, AI 1,4,5,12, restul Uman. Creează asset din 12, verifică prebifarea și dezactivarea Uman. Bifează 1, creează, verifică acoperirea și reîncarcă. Anulează un dialog și verifică lipsa modificărilor. Asociază asset existent cu alt pas, elimină legătura. Schimbă AI în Uman și verifică eliminarea legăturilor. Testează o soluție comună și mai multe soluții per pas.
3. Creează câte un Prompt, Skill, Agent, Forms, SharePoint. Completează câmpurile, adaugă/șterge întrebări/skills, setează surse/restricții/programare, Save & close, redeschide, refresh; verifică persistența și statusurile.
4. Previzualizează/copiază brief RO/EN pentru toate tipurile, verifică pașii selectați, lipsa exemplelor istorice și lipsa rezultatului final. Testează cu date fictive în Copilot, lipește rezultatul, descarcă, verifică clipboard și tab extern. Forms copiază finalul spre Forms. SharePoint: export separat site și conținut consolidat skills. Verifică și blocarea popup/clipboard.
5. Setează 1200 min, 1 execuție, 2 persoane, 4/13 AI, fără eficiență. Așteptat 40 h/lună, 480 h/an, 12,3 h/lună asistabile, economie —. Acoperă 4 pași cu 5 ciorne: 4/4 acoperiți, 0/5 validați. Marchează o soluție Validat și confirmă că acoperirea nu se schimbă.
6. Raport: confirmă 13 pași în ordine o singură dată, titlu, instrumente, Uman/AI, mai multe soluții per pas, neasociate, rezultate, strategie și observații; fără conținut final/surse. Print / Save as PDF: A4, verifică toate paginile, text lung, fără tăieri, comenzi sau pași duplicați. Verifică și fără soluții.
7. Test mobil și tastatură, dialog cancel/Escape, conflict între două browsere, offline, retry și draft backup. Verifică manualele în Help / Manual.
8. Testează duplicare scenariu: finalul anterior nu trebuie transferat. Verifică RLS pe cont diferit și scenarii personale/echipe. 
