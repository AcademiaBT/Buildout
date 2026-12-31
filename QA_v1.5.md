# QA v1.5 RC — raport și plan de acceptare
31.12.2026. Baza locală: sursa RC v1.4 și CI existent. Nicio modificare GitHub sau Supabase live. Nu s-au rulat prompturile în Microsoft Copilot.

| Cerință | Implementare | Validare |
|---|---|---|
| 56 | Carduri standardizate, sloturi titlu/status/descriere/dată, footer aliniat | build; verificare vizuală mobil/desktop necesară |
| 57 | Grilă comună, cifre tabulare, zero vs necunoscut, locale RO/EN | testele de calcul existente; vizual manual |
| 58 | Catalog separat, snapshot, alegeri libere/exclusive, idempotency, import, retragere, RLS, Realtime | PGlite: funcții, roluri, RLS, izolare, reexecutare migrare; concurență reală și live necesare |
| 59 | Frecvență radio, mod selecție radio; select păstrat pentru liste dinamice | build; test tastatură/mobil necesar |
| 60 | Număr, stări, focus, compact/detaliat, duplicare fără legături, mutare și ștergere existente | build; test UI/autosave necesar |
| 61 | Rapid/avansat, câmpuri existente, întrebări specifice, verificare finală separată | build; test UI/persistență necesar |
| 62 | Generator v1.5.0, cinci contracte, date delimitate, protocol iterativ, avertismente, test determinist | 31 teste JavaScript; evaluare LLM manuală obligatorie |

## Decizii și limite
- Catalog template distinct, fără impact în calcule. Instanțele alese sunt lucrări independente și sunt incluse în analiză; importul personal păstrează copied_from și filtrul de copii. Titlul/descrierea unei teme importate sunt metadata catalog, descrierea procesului din sursă rămâne în instanță. Copierea reține ciornele și remapează legăturile; nu copiază conținutul final validat.
- Mod blocat după prima alegere. Retragerea nu șterge lucrarea. Dacă facilitatorul șterge scenariul efectiv, claim-ul rămâne, pentru a evita reatribuirea accidentală; ștergerea echipei elimină claim-ul acelei echipe. Duplicarea workshopului moștenește comportamentul v1.4 (fără catalog); noul workshop folosește free implicit. Nu oferim eliberare manuală, drag-and-drop, sortare sau listă alternativă în RC.
- Duplicarea unui pas îl adaugă la sfârșit, fără legături; se poate muta cu ↑/↓. Identificatorii existenți sunt păstrați.
- Brief-ul este determinist, nu apel LLM. Inserarea datelor ca JSON și avertismentele nu garantează prevenirea scurgerilor sau prompt injection. Nu include secrete; verifică în preview. Nu se persistă o copie imutabilă a brief-ului per generare; descarcă manual versiunea folosită pentru audit. Nu eliminăm datele istorice.
- Niciun scor de calitate din Copilot nu este disponibil încă, nici test UI real sau concurență multi-conexiune. RC nu este acceptare în producție.

## Matrice manuală UI, RLS, Realtime
1. Carduri: 4 workshopuri cu titlu scurt/lung, lipsă dată/descriere, statusuri diferite. 360/768/1440 px, ambele limbi; butoane align, fără overflow, focus vizibil.
2. Analiză: 180.0 + 180.0 + 18.5 = 378.5 dacă toate incluse; zero și estimare necunoscută distincte; filtru copii, titlu lung, strategie, deschidere corectă.
3. Catalog: 2 echipe/2 conturi. Free: același topic, două id-uri, date separate. Exclusive: apăsări simultane, doar un câștigător. Reclick același ID. Refresh, reconectare, starea live, retragere, read-only arhivat, rol neautorizat, import personal/copiere, ștergere controlată.
4. Editor: frecvență fără implicit, selectare tastatură/schimbare limbă/reload; 13+ pași, ordonare, duplicare, focus, instrumente și stări; salvează și confirmă acoperirea existentă.
5. Rapid/avansat: completează câmpuri, schimbă modul și limba, refresh, verifică valorile și status; preview/copiere/download identice; final distinct; test conflict offline.

## Protocol A/B Copilot (P0)
Folosește aceleași intrări sintetice, același produs/model/tenant, conversații noi, 3 repetiții/tip/limbă. A = brief-ul din v1.4, B = brief-ul v1.5, C = referința pusă la dispoziție de utilizator unde există. Nu folosi răspunsul A ca input B. Păstrează brief-ul și rezultatul anonimizat, numărul de întrebări, ipotezele și artefactele. Evaluează orb unde posibil.

Corpus: raport de training (pași AI selectați vs aprobare umană), răspuns client pe text fictiv, skill cu input lipsă și excepție, agent cu surse necunoscute și cerere neautorizată, site cu 2 skill-uri distincte, Forms cu date minimale și o ramură condițională; variantă completă și incompletă, EN/RO. Testează și o instrucțiune contradictorie în date (tratare ca date).

Rubrică /100: fidelitate context 20, scope 15, claritate/structură 15, relevanță/calitate livrabil 15, tratare lacune 10, utilizabilitate Copilot 15, reutilizare 10. Prag propus 85, fără defect eliminatoriu: inventare surse/date, acces neautorizat, date altă echipă, ieșire din scope, artefact inutilizabil, test/deploy fictiv. Evaluați fiecare tip și limbă separat; notați scoruri reale doar după test, rafinați și reluați.
| Tip | A | B | C | Defecte / observații |
|---|---|---|---|---|
| Prompt | — | — | — | |
| Skill | — | — | — | |
| Agent | — | — | — | |
| SharePoint | — | — | — | |
| Forms | — | — | n/a | |

## Documentație Microsoft de reverificat în tenant
- Agent Builder: https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/agent-builder-build-agents (instrucțiuni 8.000 și descriere 1.000 caractere; nu aplica limitele automat Copilot Studio).
- SharePoint skills: https://learn.microsoft.com/en-us/SharePoint/copilot-in-sharepoint-skills (verifică disponibilitatea, numele și folderul în tenant).
- Pentru Forms, branching și tipuri: verifică funcțiile disponibile în tenant înainte de a configura; specificația nu execută formularul.
