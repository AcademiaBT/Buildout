# The Buildout / Studio v1.3 RC — actualizare din v1.2

**Nu este o versiune publicată. Nu este necesar un script SQL 009.** Folosește baza de date existentă cu migrarea 008 deja aplicată, ca în verificările tale. Nu rula din nou 001–008 și nu rula seed.sql pe baza existentă. Generatorul de brief-uri nu mai citește prompt_templates.

## GitHub, pas cu pas
1. În AcademiaBT/Buildout, Code, selectează main și confirmă că versiunea v1.2 testată a fost integrată. Păstrează un backup/commit al acestei versiuni.
2. Din selectorul de branch, creează un branch nou din main, numit `v1.3-test-from-main`.
3. Dezarhivează pachetul local. În branch-ul nou, actualizează fișierele păstrând exact structura directoarelor. Nu încărca folderul-părinte; folosește conținutul arhivei. Nu modifica secretele existente. Dacă utilizezi GitHub Desktop, clonează repo, schimbă branch, copiază fișierele extrase peste copie, verifică modificările, Commit și Push. Alternativ Code → Add file → Upload files pentru directoarele/fișierele modificate. Lista modificărilor: src/AssetStudio.tsx, assetModel.mjs/.d.mts, engine.mjs/.d.mts, Workspace.tsx, strategy.ts, main.tsx, HelpCenter.tsx, style.css, package.json, package-lock.json, assetModel.test.mjs, engine.test.mjs, tests/browser-smoke.py, manualele, templates.json, supabase/seed.sql și documentația RC. **Nu schimba .github/workflows/deploy-pages.yml** dacă ai o variantă mai nouă în main.
4. Actions → Build and test: așteaptă verde. Creează Pull request base main ← compare v1.3-test-from-main. Nu da merge încă.
5. Dacă Vercel Preview este disponibil, deschide preview-ul din PR; verifică eticheta Studio v1.3 RC și că preview-ul are configurate variabilele publice Supabase. Folosește exclusiv scenarii fictive; dacă preview folosește baza live, modificările testului sunt reale. Pentru izolare folosește un proiect Supabase separat configurat cu migrațiile 001–008.
6. Parcurge QA_v1.3.md. După acceptare, merge PR; Actions → Deploy The Buildout to GitHub Pages; așteaptă verde. Deschide https://academiabt.github.io/Buildout/ cu Ctrl+F5. Dacă apar probleme, oprește pilotul și revino la commitul v1.2 (revert PR); noile setări rămân în JSON-ul assets, fără migrare.
7. Nu încărca node_modules, dist sau .env. Pachetul nu conține credențiale.
