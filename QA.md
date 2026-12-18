# Checklist de acceptanță (neexecutat live)
1. GitHub Actions: npm install, npm test, npm run build; toate verzi.
2. Supabase nou: execută 001–004 și seed, activează email și anonymous auth cu CAPTCHA/rate limiting.
3. Două conturi permanente: fiecare vede doar scenariile proprii; încercările directe REST de acces la UUID străin nu returnează date.
4. Două echipe: participanții nu citesc scenariile celeilalte echipe și nu pot modifica rolurile sau apartenența direct prin REST.
5. Facilitator: creează workshop, echipe, închide accesul, rezolvă solicitări. Participant nou nu intră după închidere.
6. Admin: numai contul desemnat poate edita șabloanele; conturile obișnuite nu pot modifica is_admin.
7. Editor: modifică descrierea, adaugă pas, verifică păstrarea descrierii locale; salvează și reîncarcă. Repetă pentru asset-uri.
8. Testează două editoare simultane: notificarea apare, nu presupune îmbinare automată. Evită editarea aceluiași câmp simultan.
9. Verifică toate cele cinci generatoare, clipboard Forms exact, export Markdown, print PDF.
10. Verifică mobil, logout, expirarea sesiunii, erori de rețea, arhivare/restaurare și duplicare.
