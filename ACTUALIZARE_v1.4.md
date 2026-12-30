# The Buildout v1.4 RC — actualizare controlată
Bazat pe main e979b9dae6c645e54b79ee5140eeca10b7b73273 (v1.3 RC). Arhiva este sursă completă, nu build de producție. Nu conține chei, .env, node_modules sau baza de date.

## 1. Pregătire
1. Descarcă arhiva și extrage într-un dosar nou. Păstrează v1.3.
2. În GitHub AcademiaBT/Buildout verifică main: commit-ul de bază este e979b9d; dacă s-a schimbat, compară modificările și rezolvă conflictele înainte de a continua.
3. În GitHub Desktop: Clone repository dacă nu ai o copie locală; Fetch origin, alege main, Pull. Branch > New branch > feature/v1.4-workshop-management. Nu lucra în main.
4. Copiază conținutul arhivei în dosarul repository-ului (inclusiv .github, src, supabase, public, docs, tests; acceptă înlocuirea fișierelor existente). Nu înlocui .git și nu copia configurații secrete.
5. În GitHub Desktop verifică lista Changes. Commit: "Buildout v1.4 workshop management RC". Publish branch. Nu apăsa Merge încă.
6. Alternativ cu terminal în copia locală existentă (după fetch și pull main): git switch -c feature/v1.4-workshop-management; copiază fișierele; git add .; git commit -m "Buildout v1.4 workshop management RC"; git push -u origin feature/v1.4-workshop-management.
7. Deschide GitHub > Pull requests > New pull request (base main, compare feature/v1.4-workshop-management); creează draft PR. Verifică Build and test. Pipeline-ul Pages publică numai main.

## 2. Supabase: mai întâi staging
Fă o copie de siguranță verificată a bazei (backup/restore disponibil în planul tău sau export administrativ, inclusiv schema, datele și Auth conform politicii organizației). Nu folosi date confidențiale pentru staging. Într-un proiect de test nou, activează Auth cu email și Anonymous sign-ins conform instalării inițiale, aplică 001–008 în ordine numai dacă baza este nouă; seed.sql numai la instalare nouă dacă ai nevoie de șabloane. Pentru instalarea deja existentă NU relua migrările vechi sau seed-ul.

Verifică baza actuală cu SQL Editor > New query, fără să modifice date:
```sql
select column_name from information_schema.columns
where table_schema='public' and table_name='sessions'
and column_name in ('archived','strategy_options','example_process','launched_at');
select column_name from information_schema.columns
where table_schema='public' and table_name='scenarios'
and column_name in ('revision','result_destination','copied_from');
select count(*) as workshops from public.sessions;
select count(*) as teams from public.teams;
select count(*) as scenarios from public.scenarios;
select count(*) as assets from public.assets;
```
Dacă primele 3 coloane sessions și revision/result_destination nu există, oprește-te, verifică istoricul migrărilor. Dacă launched_at/copied_from există, verifică dacă 009 a fost deja aplicată: nu o executa din nou.

Deschide fișierul supabase/migrations/009_workshop_management.sql din arhivă, copiază TOT textul în SQL Editor > New query, în proiectul de test. Run o singură dată. Scriptul are BEGIN/COMMIT și nu conține DROP TABLE sau TRUNCATE. Modifică RLS și RPC, motiv pentru care este necesar staging. Dacă apare orice eroare, oprește-te; nu executa fragmente separat.
Verifică:
```sql
select column_name from information_schema.columns
where table_schema='public' and table_name='profiles' and column_name='can_facilitate';
select column_name from information_schema.columns
where table_schema='public' and table_name='scenarios' and column_name='copied_from';
select proname from pg_proc where pronamespace='public'::regnamespace
and proname in ('create_workshop_v14','copy_scenario','workshop_roster','can_facilitate','assign_participant','duplicate_workshop');
select tablename from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' order by tablename;
```
Compară numărul de workshops, teams, scenarios, assets înainte/după; nicio înregistrare din aceste tabele nu trebuie pierdută.

## 3. Roluri
Administratorii și proprietarii/managerii existenți sunt păstrați; conturile permanente fără rol devin cont personal, nu facilitator. Pentru contul tău fără workshop anterior, acordă explicit rolul din ecranul administratorului (Templates/Administration → Grant facilitator) sau prin SQL Editor cu contul email verificat:
```sql
-- Înlocuiește doar textul de mai jos cu emailul EXACT al contului tău,
-- după ce ai confirmat că există în Authentication > Users.
insert into public.profiles(id,can_facilitate)
select id,true from auth.users where lower(email)=lower('EMAILUL_TAU_VERIFICAT')
and email is not null
on conflict(id) do update set can_facilitate=true;
```
Nu acorda roluri tuturor conturilor. După schimbare, deconectează și reconectează contul. Administratorul global folosește profilul is_admin existent; nu este creat automat un admin nou. Revocarea dreptului de creare nu transferă proprietatea workshopurilor; RPC refuză revocarea unui manager existent.

## 4. Teste de staging
În dosarul sursei: Node 22+, npm ci, npm test, npm run test:sql, npm run build. Copiază .env.example ca .env.local și configurează URL-ul și cheia publică anon/publishable **ale proiectului de test**, niciodată service_role. npm run dev. Deschide adresa locală. Într-un browser separat sau incognito testează participantul.
Urmează QA_v1.4.md. Verifică ZDELETE → My scenarios → Actions → Copy to workshop → selectează destinația, echipa, Assets și confirmarea; originalul trebuie să rămână neschimbat.

## 5. Producție numai după acceptare
Planifică o fereastră de mentenanță: export/backup, confirmă proiectul Supabase corect și numărul de date, rulează 009 o singură dată și verifică rezultatele. În acest interval clienții v1.3 pot avea comportamente diferite (de ex. workshop nou devine draft și drepturile de facilitator devin explicite). Dacă testele QA sunt verzi, marchează PR ready, merge la main. Verifică GitHub Actions > Deploy The Buildout to GitHub Pages; nu schimba secretele GitHub dacă proiectul existent rămâne același. Accesează https://academiabt.github.io/Buildout/ și reîncarcă pagina. Verifică Studio v1.4 RC, datele vechi, rolul și invitațiile.
În cazul unei erori nu repeta scriptul și nu reseta DB. Pentru frontend revino prin revert PR la commit-ul stabil, dar migrarea SQL schimbă contractul; restaurarea DB trebuie coordonată cu backupul și cu toate scrierile de după backup, altfel poți pierde date. Nu este furnizată o migrare inversă automată.

## Diferențe intenționate
Duplicarea workshopului copiază configurația și numele echipelor (nu persoane, scenarii sau răspunsuri, nu data). Scenariile se copiază explicit. Workshopurile istorice deschise sunt marcate ca lansate la migrare (nu se inventează data istorică reală); cele anterior închise pot apărea Ciornă până la prima lansare nouă. Codurile vechi de 12 caractere rămân valabile. Arhiva permite consultare și restaurare, plus ștergerea întregului workshop cu confirmare. Membru înscris nu înseamnă prezență online. Cifrele de finalizare sunt numărul scenariilor marcate finalizate, nu un scor semantic.
