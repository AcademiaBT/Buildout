# Depanare

- GitHub Actions roșu: deschide Actions → ultimul run → job check → pasul eșuat. Copiază eroarea completă, fără secrete. Nu continua cu publicarea până la remediere.
- SQL: oprește-te la prima eroare; notează numele migrării și mesajul. Nu executa din nou toate migrările peste o bază parțial instalată.
- Setup required: verifică cele două variabile VITE_SUPABASE_URL și VITE_SUPABASE_ANON_KEY în Vercel și redeploy. Folosește doar cheia publică.
- Confirmare e-mail: verifică spam, URL-ul site-ului și redirecturile permise în Supabase Auth.
- Cod invalid: verifică sesiunea deschisă, codul și autentificarea anonimă activată. Folosește profiluri de browser separate pentru teste.
- Clipboard: folosește HTTPS și permite accesul la clipboard; dacă browserul blochează fila nouă, deschide Copilot/Forms manual.
- Modificări concurente: salvează înainte de schimbarea editorului; coordonează editarea cu echipa. Nu reîncărca datele peste modificări locale nesalvate.
- PDF: în dialogul Print selectează Save as PDF și verifică previzualizarea.
- Incident de acces: oprește utilizarea, restricționează accesul și verifică politicile RLS; nu trimite chei secrete sau date reale în loguri.
