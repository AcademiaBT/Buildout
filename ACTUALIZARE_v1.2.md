# The Buildout / Studio v1.2 RC — actualizare de la v1.1 + UI 03
Data: 22.12.2026. Destinație: AcademiaBT/Buildout, GitHub Pages. Pachetul nu este încă publicat. Nu conține date sau chei reale.

## Înainte de actualizare
- Verifică dacă main are modificări după commitul din testul tău (44e78bf). Fișierele principale v1.1+UI03 și workflow-ul au fost comparate cu GitHub la pregătirea pachetului. Dacă ai editat între timp, integrează diferențele, nu suprascrie orbește.
- Salvează commitul anterior și fă backup autorizat al bazei Supabase. Ideal folosește un proiect Supabase de test cu date fictive, nu copii care expun date private.
- v1.2 cere migrarea 008. Ea adaugă câmpuri, funcții și trigger-e, nu șterge date la rulare. Funcțiile noi de ștergere sunt invocate doar prin acțiunea confirmată a unui utilizator autorizat. **SQL 008 nu a fost rulat în această sesiune; validează pe proiectul de test înainte de producție.**
- Nu rerula 001–005 sau seed pe baza existentă. Nu rerula 006 sau 007 după 008: acestea pot reseta drepturile sau funcțiile extinse.

## Pasul 1 — Supabase
În proiectul de TEST, SQL Editor → New query, verifică existența structurii 007:
```sql
select table_name,column_name
from information_schema.columns
where table_schema='public' and
 ((table_name in ('scenarios','process_steps','scenario_values','assets') and column_name='revision')
  or (table_name='help_requests' and column_name in ('reply','resolved_at')));
select to_regprocedure('public.team_context(uuid)');
select has_table_privilege('authenticated','public.scenarios','SELECT');
```
Dacă lipsesc câmpuri, funcția ori permisiunile, oprește-te și verifică 006/007. Nu executa scripturi la întâmplare.
1. Deschide local fișierul supabase/migrations/008_studio_workflow.sql.
2. Copiază integral codul în SQL Editor, apasă Run. Dacă apare orice eroare, oprește-te și trimite mesajul. Tranzacția are BEGIN/COMMIT; nu executa fragmente izolate.
3. Verifică:
```sql
select table_name,column_name
from information_schema.columns
where table_schema='public' and column_name in ('result_destination','strategy_priority','strategy_options','example_process','archived');
select to_regprocedure('public.delete_impact(text,uuid)'),
       to_regprocedure('public.delete_confirmed(text,uuid,jsonb)'),
       to_regprocedure('public.swap_steps(uuid,uuid,uuid,bigint,bigint)'),
       to_regprocedure('public.scenario_guidance(uuid)');
```
Verifică drepturile și ștergerea folosind conturi de test în aplicație, nu prin apeluri cu rol SQL administrator care ocolesc RLS.
4. Numai după succesul pe test și acceptare, aplică migrarea 008 pe proiectul pilot existent, după backup. Datele din result_text rămân intacte, destinația nouă pornește goală. Economiile deja estimate își păstrează valoarea numerică stocată; o valoare absentă nu mai primește implicit 50%.

## Pasul 2 — GitHub (fără Node.js pe calculator)
1. Dezarhivează pachetul. Deschide folderul buildout-v12. Nu încărca ZIP-ul ca fișier în repository.
2. Recomandat: branch pentru verificare / test înainte de main. Copiază conținutul sursă în rădăcina repository-ului, păstrând folderele. În GitHub Web, la fiecare folder, Add file → Upload files, selectează fișierele corespunzătoare și înlocuiește numele identice. Nu dubla directoarele (src/src sau public/public).
3. Lista modificată: src/Workspace.tsx, main.tsx, Management.tsx, Overview.tsx, style.css, analytics.mjs, analytics.d.mts, engine.mjs, adminActions.ts, strategy.ts, HelpCenter.tsx; metrics.mjs, metrics.d.mts, metrics.test.mjs, analytics.test.mjs, package.json, package-lock.json; public/manuals/*, docs noile manuale și status, supabase/migrations/008_studio_workflow.sql, tests/sql-smoke.mjs, tests/browser-smoke.py. Workflow-ul existent .github/workflows/deploy-pages.yml rămâne neschimbat. Poți încărca întregul pachet dacă repository-ul corespunde bazei de referință.
4. GitHub Actions → Build and test; după integrarea în main, „Deploy The Buildout to GitHub Pages” trebuie să fie verde. Variabilele VITE_SUPABASE_URL/VITE_SUPABASE_ANON_KEY rămân cele publice configurate; nu publica service_role.
5. Nu publica branchul de test pe adresa producției dacă proiectul Supabase necesar nu este compatibil. După actualizarea main și deploy, deschide https://academiabt.github.io/Buildout/ și reîncarcă prin Ctrl+F5. În aplicație trebuie să vezi „Studio v1.2”.
6. Verifică manualele în Ajutor / Manual, toate fluxurile din QA_v1.2.md, rolurile și datele păstrate. Raportează orice abatere pentru următoarea listă.

## Revenire
Dacă editorul nou nu poate salva sau apar erori de acces, oprește utilizarea versiunii noi. Revino la commitul v1.1 confirmat (revert prin GitHub, apoi redeploy), nu șterge coloanele v1.2 și nu rerula migrări vechi. Câmpurile noi sunt aditive, dar verifică funcționalitatea de duplicare și permisiuni după revenire. Nu folosi ștergerea definitivă pentru a încerca rollback.
