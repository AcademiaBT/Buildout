# Acceptanță v1.1 RC (pe proiect de test)

- [ ] SQL: migrările 001–007 + seed pe un proiect nou; alternativ 006 dacă lipsește și 007 pe pilotul existent. Verifică păstrarea workshopurilor/scenariilor.
- [ ] GitHub CI: npm test și npm run build.
- [ ] RO/EN: antet, meniu, facilitator, learner, editor, raport; reîncărcarea păstrează limba.
- [ ] Acces: participant nou, cod greșit/închis, revenire în echipa proprie, cont permanent, scenariu personal.
- [ ] Două echipe: a doua echipă nu vede scenariile/solicitările primei; verifică și REST folosind tokenurile proprii, nu service_role.
- [ ] Două persoane în aceeași echipă: participare, modificare descriere, salvare; colegul fără editări vede automat modificarea. Creează o editare locală în al doilea browser, salvează de pe primul; al doilea păstrează textul, semnalează conflict și nu poate suprascrie. Testează și conflictul între verificare și salvare (revizie).
- [ ] Adaugă/editează/șterge pas, valori, asset, coverage. Salvează înaintea schimbărilor structurale.
- [ ] Verifică solicitare, răspuns, rezolvarea și actualizare automată în ambele browsere.
- [ ] Duplicare, arhivare, restaurare; copia nu este validată automat; final asset nu este copiat.
- [ ] Testează cele cinci generatoare, previzualizarea, clipboardul și fișierele complete; rezultatul final lipit manual exclude conținutul final din brief.
- [ ] Citire raport, indicatori, previzualizare PDF și paginare.
- [ ] Analiză separat, căutare/tip/status, copie inclusă/exclusă și acces direct la asset.
- [ ] Testează mobil, tastatură, contrast, refresh, deconectare/reconectare, expirare token, lipsa rețelei.
- [ ] Verifică rolurile/izolarea la nivel server și limitele de acces anti-abuz; nu distribui public înainte de completarea acceptanței. Clientul nu integrează CAPTCHA.

SQL smoke local (opțional, nu conectează Supabase): `npm install --no-save @electric-sql/pglite`, apoi `node tests/sql-smoke.mjs`. Scriptul simulează JWT și rolurile printr-un PostgreSQL local; nu verifică serviciul Auth / PostgREST / Realtime real.
