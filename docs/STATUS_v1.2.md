# Situație implementare v1.2 RC — 22.12.2026
31 de cerințe autorizate pentru dezvoltare. Implementare locală pregătită, nu publicată, fără migrare live. Nicio cerință nu este încă acceptată în producție.

| ID | Implementare locală / stare |
|---|---|
|01| RPC cu impact și confirmare, delete personal/manager, echipe/workshopuri, arhivare/restaurare. SQL/RLS live obligatoriu înainte de utilizare. |
|02| Manual facilitator RO detaliat, EN rezumat; integrat și descărcabil. Capturi și PDF după acceptare. |
|03| Manual participant RO detaliat, EN ghid, exemplu complet; integrat și descărcabil. Capturi/PDF după acceptare. |
|04| Centru de ajutor cu selecție de rol. |
|05| Ajutor contextual în editor; nu fiecare câmp are tooltip individual. |
|06| Quick start pentru ambele roluri. |
|07| Save and continue, Back și taburi cu flush înainte de navigare. |
|08| Exemple originale în proces/mapare și manuale; extindere pe câmpuri după pilot. |
|09| Instrucțiuni explicative în etapele principale și manual. |
|10| Feedback de lungime, explicit orientativ, nu semantic. |
|11| Progres global și per grup, validare separată; raportul este etapa 5 fără procent artificial. |
|12| Hartă stânga, pliabilă mobil, checklist și ancore pentru criterii; unele criterii indică secțiunea, nu un câmp unic. |
|13| Recomandare prima secțiune incompletă. |
|14| Comutare și creare rapidă în workspace personal/echipă, după salvare; facilitatorul poate reveni în management. |
|15| Carduri compacte, design petrol, responsiv. Editorul rămâne vizibil în card (nu colapsare individuală). |
|16| Contor dinamic pași AI/Uman. |
|17| Tags și switcher petrol păstrat. |
|18| Săgeți accesibile, RPC swap atomic cu revizii. |
|19| Exemplu configurabil per workshop. |
|20| Declanșator → pași → rezultat → destinație. |
|21| Add step jos, focus pe noul pas. |
|22| 4–10 recomandare, nu limitare. |
|23| Autosave 800 ms, flush, salvare per entitate, status, retry, draft JSON, conflict prin revision. Editor dezactivat pe durata salvării; nu există îmbinare automată. Concurență/telefon de testat. |
|24| Câmp distinct destination; result_text existent păstrat. |
|25| Etichete revizuite și ajutor; revizie lingvistică completă după pilot. |
|26| Avertismente anonimizare în editor și manuale. |
|27| Carduri strategice cu explicații. |
|28| Ghidare per workshop, ordine și reutilizare; selecție strategică unică, valori istorice păstrate. |
|29| Strategie și urgență implementare distincte. |
|30| Filtru și distribuție impact pe priorități. |
|31| Calcule comune; efficiency opțională, caz de regresie verificat. Durata egală per pas este o ipoteză explicită; durate individuale rămân opționale de explorat după pilot. |

## QA efectuat
- TypeScript + Vite build cu configurație fictivă, base /Buildout/: PASS.
- Node unit tests: 16/16 PASS (metrics, analytics, engine, collaboration).
- GitHub read-only: codul principal și 007/workflow comparate cu local, 008 absent remote.
- SQL 008: script pregătit și teste extinse, **neexecutate** (motor PostgreSQL/PGlite indisponibil).
- Browser: test mock pregătit; pornirea Chromium a eșuat deoarece executabilul real lipsește. **Nevalidat**. Niciun apel către Supabase real efectuat.
- Live: migrare, Auth, RLS, Realtime, ștergere, PDF, UX mobil și multiuser nevalidate. Folosește checklistul QA_v1.2.md; test pe date fictive înainte de producție.

Decizii de implementare: alegere strategică unică, ștergere scenarii echipă numai manager permanent, ștergere confirmată prin denumire plus impact verificat, durate egale, autosave cu blocarea scurtă a editorului, manuale Markdown. Testarea reală și capturile vor determina lista următoare.
