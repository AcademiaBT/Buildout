# Actualizare de la v1.0 la v1.1 RC (fără Node.js local)

1. Păstrează ZIP-ul v1.0 și commitul GitHub care funcționează; fă backup al bazei de date Supabase înainte de migrare. Lucrează mai întâi cu un proiect de test dacă este posibil.
2. Deschide proiectul EXISTENT în Supabase → SQL Editor → New query. Dacă 006 nu a fost rulat integral, rulează `supabase/migrations/006_api_permissions.sql` o dată; poate fi reaplicat. Nu rerula 001–005 și seed.
3. Copiază integral `supabase/migrations/007_collaboration.sql` și apasă Run. Aceasta adaugă revizii, câmpuri pentru solicitări, funcția de context al echipei și tabele la Realtime. Nu șterge date existente. Oprește-te la prima eroare. Nu dezactiva RLS.
4. Dezarhivează pachetul. În repository-ul GitHub existent, creează un branch de test (de exemplu `studio-v11`) și încarcă conținutul directorului `buildout-v11`, păstrând structura. Nu încărca ZIP-ul ca fișier. Înlocuiește fișierele cu același nume, adaugă fișierele noi; nu șterge configurarea Vercel. Verifică fișierele ascunse (.github, .env.example, .gitignore). Nu încărca o cheie reală în GitHub.
5. În GitHub Actions verifică npm test și npm run build; dacă eșuează, oprește-te și transmite logul. Vercel Preview trebuie să folosească proiectul de test și variabilele VITE_SUPABASE_URL/VITE_SUPABASE_ANON_KEY potrivite.
6. După QA.md, integrează branchul în branchul publicat de Vercel, folosind variabilele deja existente. URL-ul Vercel poate rămâne același.
7. Testează contul permanent, participantul și facilitatorul, inclusiv două sesiuni separate. Pentru revenire la UI v1.0, redeploy commitul anterior; nu șterge coloanele 007 din baza de date (sunt aditive). 007 înlocuiește funcția de duplicare cu aceeași semnătură.
8. Dacă dorești să rămâi exclusiv pe proiectul pilot, 007 este compatibil cu datele existente, dar testarea pe copia de test este recomandată înainte de schimbarea publică.

## Fluxul nou
- Limba se alege din antet; utilizatorul și contextul activ sunt afișate. Datele utilizatorului nu sunt traduse automat, iar șabloanele Copilot rămân cele existente.
- Scenarii / Arhivă / Analiză / Ajutor sunt secțiuni distincte.
- Salvează fiecare secțiune sau asset înaintea operațiilor structurale. Dacă nu ai editări locale, modificările de la colegi se reîncarcă automat. Dacă ai editări locale și serverul a fost modificat, salvarea este oprită și datele locale sunt păstrate; descarcă o copie de siguranță, reîncarcă, apoi reintrodu modificările în cunoștință de cauză. Nu există editare simultană la nivel de caracter sau îmbinare automată.
- După introducerea brief-ului, previzualizează/copiază/exportă instrucțiunile; lipește rezultatul verificat din Copilot în câmpul „Soluție finală” și salvează. Exportul final nu pretinde că generează sau instalează automat un agent.
- Documentația și acoperirea sunt separate de validarea soluțiilor. Marcarea raportului incomplet solicită confirmare.
- La imprimare, debifează Headers and footers din dialog dacă dorești omiterea URL-ului. Datele nesalvate blochează exportul.

## Limitări RC
Realtime se bazează pe evenimente INSERT/UPDATE și reîmprospătare periodică la 12 secunde (inclusiv ștergeri sau reconectări); testarea cu două dispozitive pe Supabase real trebuie executată. Lista membrilor înscriși nu este indicator de prezență online. Nu există blocare la nivel de câmp sau mesaje generale către toate echipele. Nu sunt implementate notificări sonore ori editare simultană caracter cu caracter. Erorile interne necunoscute ale serverului pot rămâne în engleză. Textul AI și șabloanele sunt păstrate în limba originală. Analytics exclude opțional titlurile cu sufixul „(copy)”; copiile redenumite nu sunt detectate automat. Economia rămâne estimată, nu măsurată. Administratorul gestionează șabloanele și poate selecta workshopuri vizibile; nu există încă dashboard agregat multi-workshop separat.
