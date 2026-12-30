# Master Requirements — addendum v1.4
Cerințele 1–41 din registrul existent rămân în vigoare. Lotul 42–55 aprobat în conversație; implementare RC locală, nu acceptare de producție.
| ID | Implementare RC | Acceptare |
|---|---|---|
| 42 | Catalog cu KPI și analytics transversal | KPI din DB, nu demonstrativi |
| 43 | Carduri, căutare, active/arhivă | Selectare explicită, stări goale |
| 44 | Wizard 4 pași, create_workshop_v14 tranzacțional | Draft sau deschidere cu echipe; scenariile inițiale după creare |
| 45 | Detalii workshop, cod/link, acces, setări | Rămâne în context |
| 46 | Echipe, rename, roster, reasignare | RLS, membri înscriși nu online |
| 47 | Form direct în Scenarios | Echipa aleasă explicit |
| 48 | CopyScenario + copy_scenario | Original intact, destinație autorizată, opțiune assets, draft fără final |
| 49 | Rename și duplicare configurație/echipe | Cod nou, draft, fără persoane/scenarii |
| 50 | can_facilitate, grant explicit admin | Cont personal, participant, facilitator, administrator |
| 51 | Realtime status/fallback, refresh ghidare | Pilot live obligatoriu |
| 52 | sessionStorage pe user pentru workshop/filă | Revenire din editor în același context |
| 53 | Draft, open/closed, archive/restore; read-only RLS | Membri existenți pot consulta |
| 54 | Analytics scenarii active, copied_from, progres finalizare | Copii vechi doar sufix legacy; nu economii măsurate |
| 55 | Manuale RO/EN, test SQL local/CI, QA pilot | Acceptare QA manuală încă restantă |
Nu publicăm fără staging și validare. Limitări: nu există transfer proprietate sau acordare co-facilitator specific din UI; rolul global de creare se acordă de admin, apartenențele istorice sunt păstrate. Wizard inițializează echipe și ghidare, scenarii se creează/importă ulterior. Progresul echipelor este finalizare declarată, nu prezență sau procent completitudine.
