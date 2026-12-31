# The Buildout — Core Infrastructure v0.1
Pachet de dezvoltare, nu aplicație completă. Nu instala în producție.

## Instalare într-un proiect Supabase de test
1. Creează un proiect nou Supabase.
2. În Authentication activează autentificarea anonimă și email/parolă. Configurează CAPTCHA și limite de acces înainte de utilizare publică.
3. În SQL Editor rulează integral supabase/migrations/001_core.sql, apoi supabase/seed.sql. Scriptul este destinat unei baze noi.
4. Creează un cont permanent în Authentication. Pentru administrator, rulează din SQL Editor: `insert into public.profiles(id,display_name,is_admin) values ('UUID_CONT','Administrator',true) on conflict(id) do update set is_admin=true;` înlocuind UUID_CONT cu ID-ul real.
5. Pentru testele locale instalează Node.js și rulează `node --test metrics.test.mjs`.

## Model
12 tabele: instrumentele sunt momentan un array în process_steps; activity_logs și app_settings sunt amânate. Scenariile personale sunt private, inclusiv față de admin. Orice cont permanent poate crea o sesiune în această versiune; restricția facilitatorilor globali este amânată. Codurile de sesiune sunt invitații, nu parole; participanții pot selecta o singură echipă per sesiune. Nu există încă interfață, sincronizare Realtime, transfer de scenarii, limitare RPC a încercărilor de cod sau audit. Politicile SQL nu au fost executate într-un server PostgreSQL/Supabase. Înainte de producție testează izolarea între două echipe, două conturi personale, accesul anonim, escaladarea rolurilor și concurența editării. Nu expune service_role în browser.

## Șabloane
Patru texte extrase din paragrafele documentelor originale; Forms este o propunere proprie. Nu există încă motor de interpolare. Copy & open Forms va copia textul exact, nu șablonul.

## Calcule
Progresul este numărul criteriilor îndeplinite împărțit la total. Exemplul original: 14/19 = 74%. Timpul AI presupune pași cu durată egală. Economia estimată nu este economie măsurată.

## v0.2 — interfață React (pre-alpha)
Încarcă conținutul acestui director în GitHub. În Vercel importă repository-ul, alege Vite, build `npm run build`, output `dist`. Adaugă VITE_SUPABASE_URL și VITE_SUPABASE_ANON_KEY (cheia publică, niciodată service_role). În Supabase rulează migrarea și seed-ul din v0.1, activează autentificarea anonimă și email/password. Pentru workshop trebuie creată o sesiune și echipe de către un utilizator autorizat; interfața facilitatorului nu există încă. Activează protecția anti-abuz înainte de expunerea publică. Nu folosi date reale până la testarea RLS. Interfața permite autentificare, alegere echipă și listare/creare scenarii; editorul și generatoarele nu sunt încă conectate. Compilarea React și testele de integrare Supabase nu au fost validate în acest mediu.

## v0.3 – Scenario Workspace
Open a scenario from the workspace. Four tabs support process details, step editing, value calculations and basic asset editing with AI-step coverage. Save each section or item explicitly before switching or reloading; add/remove actions reload saved data and discard unsaved changes. No autosave or realtime yet. Asset briefs are manually authored; dynamic template integration is pending. Forms copies the exact description and opens Forms in the current tab. Save before opening external sites. No Supabase integration or React build has been verified for this release. Existing 001 migration remains unchanged. Do not rerun it on an already configured database.

## v0.4 – Dynamic Prompt Engine
- Run seed.sql after the initial migration to populate templates. The editor reads them from Supabase.
- Five type-specific field sets, coverage, sources, constraints, manual Save asset, Markdown draft export (not a validated final skill).
- Copilot briefs replace the example process and draft with current data and selected AI steps. Forms retains exact clipboard behavior; its custom template is tested but not used by the Forms launch button.
- Tests: npm test (8 passing). TSX syntax transpilation passed; full type check/build unavailable because dependencies are not cached. No live Supabase/browser validation. Autosave and realtime remain pending. Save before leaving the editor or reloading.

## v0.5 – Workshop management
Run migration `002_management.sql` after `001_core.sql` (only once each). Permanent accounts can create workshops, add rooms, copy six-character codes, close joining and view team scenarios and help requests. Existing participants retain access when joining is closed. Participants can send help requests. Mark scenarios completed in the editor. Dashboard refresh is manual. Administrators can edit seeded templates; bootstrap an administrator from the Supabase SQL editor using a verified account UUID: `insert into public.profiles(id,is_admin) values ('YOUR-UUID',true) on conflict(id) do update set is_admin=true;`. Never expose service-role keys. Enable anonymous sign-ins and configure CAPTCHA/rate limiting before public use. No automatic save or realtime yet; manual saves remain required. No live database or full browser build validated.

## v0.6 – Reporting & collaboration preview
Run migration `003_reporting.sql` after 002. Readout prints the current editor snapshot via browser Print / Save as PDF. Rename, archive and duplicate are available in the scenario list; duplicate copies child records and resets asset status. Archived scenarios are hidden; restore UI is not included. Realtime notifications flag changes, including own writes, rather than automatically overwriting local edits. Experimental autosave is opt-in, pauses on notifications or errors, and is not conflict-safe. Manual save remains recommended. Full browser, SQL and multi-user testing are pending. Do not use production data until validated.

## v0.7 — Analytics & UX
- Selector EN/RO persistent pentru pagina de acces, lista de scenarii și noul dashboard. Editorul și administrarea rămân în engleză.
- Analytics & assets: totaluri pentru scenariile active din spațiul curent, bibliotecă cu căutare și deschiderea scenariului. Estimări bazate pe durate egale ale pașilor; posibile suprapuneri. Datele sunt limitate de RLS și de limita de rânduri Supabase; nu reprezintă un raport exhaustiv pentru volume mari.
- Archived scenarios / Restore: filtrare și restaurare. Fără migrare SQL nouă.
- CSS responsive și focus vizibil. Colaborarea rămâne experimentală, neschimbată față de v0.6.
- Teste: npm test. Compilarea și testele live Supabase rămân obligatorii înainte de producție.

## v0.8 — QA & security preview
Rulează și 004_hardening.sql după migrările anterioare. Restricționează modificarea apartenenței și a câmpurilor de asociere. Crearea workshopurilor rămâne prin RPC. Autosave experimental este dezactivat; salvarea manuală rămâne obligatorie. Reîncărcarea după adăugare/ștergere încearcă să păstreze modificările locale ale celorlalte câmpuri. Nu este o rezolvare completă a conflictelor. Copilot și Forms se deschid în filă nouă (browserul poate bloca popup-ul). CI GitHub verifică testele și build-ul după încărcare; nu a fost executat aici. Nu utiliza date reale înainte de validarea SQL și testele de izolare.

## v1.0
Pachet de acceptanță, documentație actualizată, restricții SQL suplimentare și protecție la îmbinarea rândurilor lipsă.

## v1.0 — corecție instalare Supabase (006)
- Adăugată migrarea idempotentă 006_api_permissions.sql pentru permisiunile Data API explicite, inclusiv citirea scenariilor și sesiunilor. Normalizează drepturile la nivel de tabel pentru rolurile clientului, păstrează actualizările pe coloane și politicile RLS existente.
- Ghidurile de instalare, depanare și acceptanță actualizate; aplicația React și seed-ul au rămas neschimbate.
- Migrarea nu a fost validată pe un server Supabase live.

## v1.1 RC — Studio
Interfață distinctă responsive, navigare explicită, i18n, identitate, generator cu previzualizare și export separat, raport vizual, analytics, revizii optimiste și răspunsuri facilitator. Migrarea 007 aditivă, compatibilă cu 006. Vezi REGISTRU_v1.1.md pentru limite.

## v1.5 RC — 31.12.2026
Requirements 56–62: aligned workshop and comparison layouts; autonomous workshop catalog; visible frequency choices; compact workflow editor; quick/advanced solution editor; expanded five-type contextual generator. Migration 010 additive. Local deterministic and SQL smoke tests are not tenant acceptance.
