# Instalare de test, exclusiv din browser

## 1. GitHub
Dezarhivează ZIP-ul. Creează un repository privat la https://github.com/new. Încarcă **conținutul** directorului buildout-v10, nu ZIP-ul. Verifică prezența package.json, src, supabase, .github/workflows/ci.yml, .gitignore și .env.example. Dacă browserul nu încarcă fișierele ascunse, creează-le separat cu Add file > Create new file, copiind conținutul din arhivă. Pentru workflow poate fi necesară permisiunea de editare a workflowurilor. În Actions verifică Build and test. Dacă e roșu, oprește instalarea și transmite logul erorii.

## 2. Supabase
Creează un proiect separat de test la https://supabase.com/dashboard. În SQL Editor rulează pe rând 001_core.sql, 002_management.sql, 003_reporting.sql, 004_hardening.sql, 005_release.sql, apoi seed.sql. Fiecare script se execută o singură dată pe o bază nouă; oprește-te la prima eroare. Nu rerula migrarea peste o bază existentă. Activează email/password și anonymous sign-ins în Authentication. Nu distribui linkul public; configurează limite de acces și protecția anti-abuz. CAPTCHA necesită integrare client suplimentară, care nu este inclusă în RC. Copiază Project URL și cheia publică anon/publishable compatibilă cu clientul. Niciodată service_role sau secret key.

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
