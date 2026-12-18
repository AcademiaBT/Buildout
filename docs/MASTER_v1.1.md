# The Buildout — specificație de livrare v1.1

Acest document completează specificația master v1.0, fără a înlocui analiza originală. În caz de diferențe, descrie starea codului livrat, nu funcționalități validate în producție.

## Arhitectură
React 18, TypeScript, Vite, CSS, Supabase Auth/PostgreSQL/Realtime, GitHub Actions și Vercel. Două moduri: cont permanent individual și workshop cu autentificare anonimă, cod de șase caractere hexazecimale și echipă. Orice cont permanent poate crea workshopuri. Administratorul global este desemnat prin SQL de către proprietarul proiectului. 12 tabele, șase migrări și seed de șabloane.

## Flux
Process → Map the process → Value & strategy → Build the asset → Readout. Scenariile pot fi redenumite, duplicate, arhivate și restaurate. Dashboardul agregă scenariile active din spațiul curent; biblioteca permite căutare. Facilitatorul gestionează sesiuni, camere și cereri de ajutor. Administratorul editează șabloanele.

## Generatoare
Prompt (GCSE), Skill, Agent, Microsoft Form, SharePoint site. Patru șabloane provin din materialele originale; Forms utilizează un șablon propriu. Copy & open Forms copiază descrierea exactă. Write it with Copilot deschide Copilot; comportamentul original al clipboardului pentru acest buton nu este confirmat. Exportul Markdown este o ciornă. Nu există API AI integrat.

## Indicatori
Ore lunare = minute × repetări lunare × persoane / 60. Ore asistate = ore lunare × proporția pașilor AI. Economie estimată = ore asistate × eficiență. Duratele pașilor sunt presupuse egale. Raport PDF prin imprimarea browserului.

## Securitate și limite
RLS și permisiuni SQL, fără chei secrete în client. Migrarea 006 definește explicit permisiunile clientului autentificat pe cele 12 tabele, fără a depinde de expunerea automată Data API. Salvare manuală, notificări Realtime fără rezolvare automată a conflictelor, traducere parțială RO/EN, fără CAPTCHA integrat, fără paginare completă. Nu se garantează fidelitatea vizuală integrală. Testele unitare nu validează securitatea sau integrarea. Folosirea în producție este condiționată de acceptanța QA.

## Actualizare v1.1 RC
Starea descrisă anterior este v1.0. Pentru codul RC actual, consultă REGISTRU_v1.1.md și ACTUALIZARE_v1.1.md. Securitatea live și validarea multiutilizator rămân condiții de acceptanță.
