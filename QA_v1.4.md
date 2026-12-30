# QA v1.4 RC
## Verificări realizate local
- npm ci / npm install dependența PGlite: PASS.
- TypeScript și Vite cu URL și cheie fictive și base /Buildout/: PASS.
- npm test: 19/19 PASS (metrici, brief-uri, coverage, conflicte).
- npm run test:sql: PASS; schema 001–008, testele vechi, apoi 009 pe date existente; roluri, ciornă, roster, copiere, ID-uri și acoperire, resetarea finalului, original intact, reintrare, blocare arhivă, restaurare.
- Browser-smoke extins pentru wizard și catalog, verificat sintactic; neexecutat: executabil Chromium absent și descărcare Playwright eșuată. Validarea vizuală și live sunt restante.
- SQL include suplimentar grant/revoke facilitator, reasignare, copiere fără assets. PASS.
- Niciun acces la Supabase producție. Niciun push, PR sau deploy.
## Pilot înainte de merge (obligatoriu)
- [ ] Cont administrator: grant facilitator unui cont permanent test; deconectare/reconectare. Cont personal nu vede Workshops și RPC refuză creare.
- [ ] Facilitator existent: toate workshopurile și scenariile vechi apar. Caută workshop, arhivă, revenire din editor păstrează workshopul și fila.
- [ ] Wizard: creează Draft cu descriere/datǎ/echipe/priorități; deschide acces. Workshop fără echipă nu se poate lansa.
- [ ] Invită participant prin cod și link, testează cod vechi 12 caractere; participant alege echipa; altă echipă nu poate vedea scenariile.
- [ ] Facilitator creează scenariu direct, redenumește echipa, vede roster; reasignează participant (accesul anterior este retras).
- [ ] Copiază personal→echipă, echipă→personal, echipă→echipă autorizată; selectează și fără assets. Revizuiește sursele; verifică pașii, valori, legături, status Draft și original intact. Copie redenumită este exclusă de filtrul Analytics.
- [ ] Editează scenariu v1.3 complet; toate cele 5 etape, toate 5 tipurile de soluții, autosave, conflict, PDF.
- [ ] Închide înscrieri: cont nou respins, participant înscris revine cu același cont; anonymous nou de pe alt dispozitiv NU recuperează identitatea după ștergerea stocării.
- [ ] Solicitare help, răspuns facilitator, rezolvare, progres echipe; indicatori clarificați și bibliotecă.
- [ ] Realtime în 2 browsere, refresh cu focus, reconectare, fallback periodic, eroare vizibilă.
- [ ] Arhivare: participant și facilitator pot consulta, nu edita. Restaurare nu redeschide înscrieri. Ștergerea workshop de test cere confirmare, verifică impact și nu șterge date personale.
- [ ] Duplicarea workshopului crează draft cu echipe fără membrii sau scenariile originale.
- [ ] Desktop 1360×900 și mobil 390×844, limbi RO/EN, print/PDF și clipboard.
- [ ] CI draft PR verde înainte de merge; staging testat și backup verificat.
