# Instalare de test, exclusiv din browser

## 1. GitHub
Dezarhivează ZIP-ul. Creează un repository privat la https://github.com/new. Încarcă **conținutul** directorului buildout-v11, nu ZIP-ul. Verifică prezența package.json, src, supabase, .github/workflows/ci.yml, .gitignore și .env.example. Dacă browserul nu încarcă fișierele ascunse, creează-le separat cu Add file > Create new file, copiind conținutul din arhivă. Pentru workflow poate fi necesară permisiunea de editare a workflowurilor. În Actions verifică Build and test. Dacă e roșu, oprește instalarea și transmite logul erorii.

## 2. Supabase
Creează un proiect separat de test la https://supabase.com/dashboard. În SQL Editor rulează pe rând 001_core.sql, 002_management.sql, 003_reporting.sql, 004_hardening.sql, 005_release.sql, 006_api_permissions.sql, 007_collaboration.sql, apoi seed.sql. Pentru un proiect nou poți păstra opțiunea de expunere automată a tabelelor prin Data API dezactivată și RLS activat: migrarea 006 acordă explicit permisiunile de care are nevoie aplicația. Execută migrările 001–005 și seed-ul o singură dată; oprește-te la prima eroare. Migrările 006 și 007 pot fi reaplicate. Activează email/password și anonymous sign-ins în Authentication. Nu distribui linkul public; configurează limite de acces și protecția anti-abuz. CAPTCHA necesită integrare client suplimentară, care nu este inclusă în RC. Copiază Project URL și cheia publică anon/publishable compatibilă cu clientul. Niciodată service_role sau secret key.

### Actualizare pentru un proiect deja instalat (001–005 + seed)

**Pentru v1.1 urmează [ACTUALIZARE_v1.1.md](ACTUALIZARE_v1.1.md) și rulează 007 după 006.**
1. Deschide proiectul existent în Supabase → SQL Editor → New query.
2. Deschide din arhivă `supabase/migrations/006_api_permissions.sql`, copiază tot conținutul în editor și apasă Run. Dacă ai executat deja comenzile GRANT manual, poți rula această migrare pentru a uniformiza drepturile.
3. Nu rerula 001–005 sau seed.sql. Nu șterge tabelele și nu dezactiva RLS.
4. Reîncarcă aplicația și testează accesul la My workspace, crearea și salvarea unui scenariu, Manage workshops și accesul participanților.
5. Nu este necesar un redeploy Vercel pentru această corecție SQL. Poți adăuga migrarea 006 și documentația în repository pentru a păstra sursa la zi.

## 3. Vercel
La https://vercel.com/new importă repository-ul GitHub. Framework Vite, Root Directory directorul care conține package.json, Build Command npm run build, Output Directory dist. Adaugă VITE_SUPABASE_URL și VITE_SUPABASE_ANON_KEY cu valorile publice din Supabase. Deploy. Verifică logurile. Pentru utilizare de companie verifică eligibilitatea planului Vercel; nu presupune că planul gratuit acoperă utilizarea comercială.

## 4. Conturi și administrator
Deschide URL-ul de test, My workspace > Create account. Confirmă e-mailul, apoi autentifică-te. În Supabase Authentication > Users copiază UUID-ul contului permanent verificat. În SQL Editor rulează, înlocuind UUID_CONT:
```sql
insert into public.profiles(id,is_admin) values ('UUID_CONT',true) on conflict(id) do update set is_admin=true;
```
Nu acorda rolul conturilor anonime. Pentru workshop, intră în Manage workshops, creează workshop și două camere. Folosește profiluri de browser distincte pentru participanți.

## 5. Acceptanță
Execută QA.md. Nu utiliza date reale până la trecerea tuturor verificărilor. Pentru actualizări ulterioare păstrează backup și nu reaplica migrările deja executate. Nicio comandă npm locală nu este necesară.
