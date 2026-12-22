# Buildout / Studio v1.2 — Manualul facilitatorului / Facilitator manual

## RO — Primii pași
1. Deschide https://academiabt.github.io/Buildout/. Selectează RO în antet. Alege **Autentificare**, nu „Participă la workshop”. Introdu emailul și parola contului permanent. Creează cont dacă nu ai unul și confirmă emailul dacă ți se cere.
2. În antet se afișează identitatea contului, rolul și contextul. **Workshopuri** deschide administrarea; **Spațiul meu** este zona ta personală, nu a participanților.
3. Scrie numele unui workshop și apasă **Creează workshop**. Selectează-l din listă. **Copiază codul** și trimite invitația participanților prin canalul aprobat.
4. În fila **Echipe**, creează camerele cu nume explicite. Fiecare participant intră cu codul și alege echipa indicată. Scenariile sunt create de participanți în echipa lor; o echipă nouă poate fi goală.

## RO — Administrare și ghidare
- **Închide accesul**: oprește înscrierile noi. Membrii existenți își păstrează accesul. **Redeschide accesul** permite înscrierile.
- **Arhivează workshop**: păstrează datele, închide înscrierile și mută workshopul în lista Arhivate. Bifează **Arată workshopurile arhivate** pentru a-l selecta. **Restaurează workshop** îl readuce în lista activă; redeschide înscrierile separat.
- **Ghidare workshop**: configurează cardurile de prioritate strategică (titlu și descriere). Săgețile schimbă ordinea, Elimină scoate o opțiune pentru selecții noi. Reutilizează lista unui alt workshop sau pornește de la exemple. Introdu un proces demonstrativ anonimizat. Apasă **Salvează ghidarea**. Alegerile istorice ale scenariilor se păstrează.
- **Șterge definitiv / Șterge echipa / Șterge**: dialogul arată câte echipe, scenarii, pași, soluții, solicitări și înregistrări de apartenență sunt afectate. Pentru confirmare tastează exact denumirea. Anulează dacă nu ești sigur. Ștergerea poate elimina datele dependente, este ireversibilă din aplicație și nu elimină conturile Auth. Folosește-o numai pentru date de test sau date aprobate pentru eliminare.
- **Echipe**: afișează scenarii active și arhivate, indicatori de finalizare și solicitări. Deschide scenariul pentru consultare/editare autorizată. Lista membrilor înscriși nu reprezintă prezență online.
- **Solicitări**: filtrează după echipă, scrie răspunsul, trimite-l, marchează rezolvată când solicitarea a fost tratată.
- **Analiză**: indicatori agregați pentru workshop. Filtrează după prioritatea strategică. Orele asistate reprezintă potențial, nu economie măsurată. Filtrul de copii folosește sufixul „(copy)” și nu detectează copiile redenumite. Compară scenarii și caută soluții după text, tip și status; Deschide soluția duce în editor.
- **Actualizează** citește manual datele din server dacă actualizarea live întârzie. „Reconectare” nu dovedește pierderea datelor.
- **Șabloane** apare doar administratorului global. Modifică numai șabloane autorizate și salvează; facilitatorul obișnuit nu are dreptul.
- **Deconectare** închide sesiunea de autentificare; înainte de aceasta revino din editor și așteaptă confirmarea salvarii.

## RO — Scenariul și raportul
Consultă manualul participantului pentru cele cinci etape și toate controalele editorului. Verifică descrierea, pașii AI, strategia și soluțiile: un scenariu documentat nu este automat validat. Raportul permite marcarea finalizării (există avertisment pentru criterii incomplete), redeschiderea și tipărire / salvare PDF din browser. Exportul Markdown al brief-ului nu creează automat un agent sau formular. Nu introduce date personale ori secrete. Utilizează numai instrumentele AI aprobate de organizație.

## RO — Întrebări frecvente
- Cod invalid: verifică cele șase caractere și dacă înscrierea este deschisă.
- Nicio echipă: creează echipe în workshopul selectat.
- Nu vezi scenariile: verifică workshopul și echipa; scenariile personale nu sunt cele din workshop.
- Salvare întreruptă: participantul poate reîncerca, descărca draftul și reîncărca după conflict. Nu cere să suprascrie în mod repetat.
- Recuperare parolă: dacă emailul de resetare nu vine, administratorul Supabase trebuie să verifice Auth logs, limita de email și URL-urile de redirecționare. Funcționalitatea resetării live nu este validată în v1.2.
- Pagina nu se deschide de la serviciu: verifică adresa GitHub Pages și politica IT; nu dezactiva protecțiile companiei.

## EN — Facilitator quick start and controls
Sign in with a permanent account. Workshops manages your sessions; My workspace contains personal scenarios. Create a workshop, copy the six-character code, add named teams, and distribute the code. Close joining for new registrations; existing members retain access. Archive retains data and closes joining; restore does not automatically reopen. Use Workshop guidance to define priority cards and an example process, reorder, reuse a list and save. Teams shows scenarios; open a scenario to review it. Help requests supports team filtering, replies and resolution. Analytics shows the selected workshop's estimates, strategic categories and asset filters. Refresh if live changes are delayed. Templates is restricted to the global administrator. Delete permanently previews the scope and requires typing the name; do not delete data without authorization. Use the participant guide for the editor, report and exports. Keep confidential data out. If a password-reset email is rate limited or redirects fail, ask the project administrator to inspect Supabase Auth configuration. Do not bypass workplace controls.

Version v1.2 RC. UI screenshots and live operational acceptance will be added after pilot validation.
