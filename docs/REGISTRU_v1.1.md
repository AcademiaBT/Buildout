# Registru implementare — v1.1 RC

| Nr | Cerință | Implementare RC | Rămâne de acceptat / completat |
|---|---|---|---|
| 01 | RO/EN | Interfață bilingvă, termeni, antet, editor, rapoarte; limbă persistentă | Mesaje interne server necunoscute pot rămâne EN; șabloanele AI și datele originale netraduse |
| 02 | UI/UX | Design Studio distinct, layout extensibil, carduri, butoane clare, responsive, focus, formulare separate | Acceptanță vizuală și accesibilitate reală pe dispozitive |
| 03 | Salvare/Realtime | Reîncărcare automată dacă nu există editări locale, revizii server pentru actualizări, blocare conservatoare la conflict, backup local JSON | Fără autosave și fără îmbinare automată; test pe două sesiuni live |
| 04 | Previzualizare | Brief integral, copiere separată, Copilot, Forms | Copiere/deblocare popup în browserul real |
| 05 | Export | Brief complet și câmp distinct pentru rezultatul final lipit manual, export Markdown separat | Nu generează final asset prin API; utilizator validează rezultatul |
| 06 | Readout | Indicatori, bară impact, pași, portofoliu, stil de print, blocare export dacă există editări locale | Validare PDF efectiv pe browser |
| 07 | Progres | Documentație/acoperire diferite de validare, criterii rămase explicate, confirmare finalizare incompletă | Acceptanță asupra criteriilor |
| 08 | Navigare | Secțiuni permanente, acțiuni contextuale, mesaje și context; sesiunea de echipă poate reveni după refresh | Unele acțiuni folosesc dialoguri native, nu wizard complet |
| 09 | Monitorizare live | Facilitator monitorizează echipe și cereri; participantul primește răspuns; lista membrilor echipei; sync de rezervă | Prezență online exactă, notificări sonore, broadcast general și validare live rămân ulterioare |
| 10 | Analytics | Dashboard separat, tip/status/căutare, link direct la asset, comparație și opțiune excludere copie | Excludere pe sufix, nu identificator robust; fără economii măsurate |
| 11 | Identitate | Antet cont, rol, context, numele echipei/workshopului; administrarea șabloanelor | Admin multi-workshop dashboard separat și profil editabil ulterior |

Datele private, tabelele existente și integrarea Supabase sunt păstrate. Pachetul nu este certificat pentru producție.
