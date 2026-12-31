# The Buildout v1.5 RC — actualizare din v1.4
31.12.2026 • Cod complet • Nu reprezintă publicare sau acceptare în producție.

## 1. Pregătire în GitHub (fără modificarea main)
1. În AcademiaBT/Buildout → Code selectează main, descarcă ZIP-ul versiunii curente pentru backup al sursei (nu este backup de bază de date).
2. Creează din main branch-ul `v1.5-test-from-main`. Nu modifica main.
3. Dezarhivează pachetul local. În branch-ul nou, Add file → Upload files. Încarcă fișierele și directoarele, nu fișierul ZIP și nu un folder exterior. Verifică în mod special `src/`, `supabase/migrations/`, `tests/`, `docs/`, `public/manuals/`, package.json, package-lock.json, engine.test.mjs și `.github/workflows/ci.yml`. Directoarele ascunse pot necesita GitHub Desktop sau încărcare separată. Nu suprascrie setările/secret-ele repository-ului.
4. Commit mesaj `The Buildout v1.5 RC — catalog and solution intelligence`. Deschide PR către main, dar **nu apăsa Merge**. Actions → Build and test: așteaptă toate verificările. Vercel Preview se poate construi fără a publica GitHub Pages.

## 2. Baza de date: recomandare fermă de izolare
Branch-ul GitHub/Vercel nu izolează Supabase. Dacă ambele frontend-uri au aceleași variabile, testul v1.5 va scrie în baza de producție. Nu folosi baza de producție pentru acest pilot. Planul Free nu oferă backup automat programat; consultă documentația oficială pentru backup prin CLI/pg_dump: https://supabase.com/docs/guides/platform/going-into-prod/backup-and-restore . Salvează și verifică posibilitatea de restaurare înainte de o migrare live. Nu partaja parola bazei ori service_role. Un export CSV nu înlocuiește backup complet.
1. Creează un proiect Supabase separat pentru test; dacă planul nu permite, folosește un mediu local sau eliberează un proiect de test numai cu acordul titularului.
2. Pentru un DB complet nou, rulează în ordine 001–009 din repo și seed.sql conform instalării existente; nu rula seed pe producție. Pentru o clonă restaurată v1.4, nu repeta migrările 001–009.
3. Configurează în Vercel → Project → Settings → Environment Variables, numai Preview/branch de test, URL-ul și cheia publică/anon ale proiectului de test (VITE_SUPABASE_URL, VITE_SUPABASE_ANON_KEY). Nu folosi service_role. Configurează URL Auth și conturi de test; verifică domeniul preview autorizat. Redeploy numai Preview.
4. În proiectul Supabase de test → SQL Editor → New query, copiază integral fișierul `supabase/migrations/010_scenario_catalog.sql`. Apasă Run o singură dată. Este tranzacțional, aditiv, fără DROP TABLE sau ștergerea scenariilor. Creează trei tabele, modul de selecție, RPC-uri, RLS/grants și publicare realtime. În caz de eroare, oprește-te; nu modifica SQL-ul la întâmplare.
5. Într-un query nou rulează următoarele verificări de citire:

```sql
select to_regclass('public.workshop_catalog') as catalog,
       to_regclass('public.workshop_catalog_payload') as payload,
       to_regclass('public.workshop_catalog_claims') as claims;
select selection_mode, count(*) from public.sessions group by selection_mode;
select proname from pg_proc where pronamespace='public'::regnamespace
  and proname in ('create_workshop_v15','create_catalog_offer','list_workshop_catalog',
  'claim_catalog_offer','publish_catalog_offer','set_catalog_mode','copy_personal_to_team')
  order by proname;
select tablename, rowsecurity from pg_tables
 where schemaname='public' and tablename like 'workshop_catalog%';
select tablename from pg_publication_tables where pubname='supabase_realtime'
 and tablename like 'workshop_catalog%';
```
Așteptat: 3 tabele existente, 7 funcții, RLS true pe toate cele trei, 2 tabele publicate (metadata și claims, NU payload). Workshopurile istorice au implicit free.
6. Confirmă că utilizatorii de test au rolurile potrivite prin mecanismul v1.4; nu acorda facilitator global tuturor și nu dezactiva RLS.

## 3. Validare în Vercel Preview
Deschide PR → comentariul Vercel → Preview. Confirmă „Studio v1.5 RC”. Testează cu conturi fictive. Urmează QA_v1.5.md.
- Facilitator: creează workshop de test, două echipe, publică două teme. Alege liber/exclusiv. Nu altera workshopurile istorice.
- Participanți: două sesiuni/browser profiles distincte; înscrie-i în echipe diferite; alege aceeași temă în mod liber; editează un text și verifică independența. În workshop exclusiv, selectează simultan aceeași temă; un singur claim reușește. Retrage o temă și verifică lucrările existente.
- Verifică editorul pe desktop și telefon, RO/EN; salvare și reîncărcare, arhivă, conflict și Realtime.
- Copilot: folosește date sintetice și protocolul din QA. Niciun output nu trebuie tratat drept validat automat. Nu încărca materiale confidențiale.
- Verifică v1.4 pe date de test după migrare: listă, echipe, scenarii, rapoarte, acces. Noua migrare este aditivă, dar compatibilitatea reală trebuie testată.

## 4. Numai după aprobarea ta
După backup verificat, pilot în mediu izolat și aprobarea rezultatului, rulează fișierul 010 pe proiectul de producție (care are deja 009), efectuează verificările SQL de mai sus, apoi Merge PR. GitHub Actions publică main pe Pages. Nu executa manual Deploy înainte. Reîncarcă pagina și verifică versiunea, autentificarea, rolurile, vechile scenarii și un workshop nou. Nu aplica un rollback distructiv SQL; pentru rollback frontend poți reveni la commitul v1.4, iar catalogul nou rămâne stocat. Orice restaurare DB se face după plan de recuperare validat, nu prin ștergere manuală de tabele.
