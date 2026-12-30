# The Buildout / Studio 1.1 — Release candidate

Actualizare a versiunii 1.0, cu interfață proprie, bilingvă și responsive. Nu este necesară reinstalarea bazei de date.

- **Actualizare:** [docs/ACTUALIZARE_v1.1.md](docs/ACTUALIZARE_v1.1.md)
- **Instalare nouă:** [docs/INSTALARE.md](docs/INSTALARE.md)
- **Acceptanță:** [QA.md](QA.md)
- **Registrul celor 11 cerințe:** [docs/REGISTRU_v1.1.md](docs/REGISTRU_v1.1.md)

Necesită migrarea 007 înainte de deploy. Nu distribui public linkurile de workshop sau date reale înainte de validarea Supabase live. Nu se includ chei, fișiere .env, node_modules ori datele pilotului. Folosește cheia publică Supabase, niciodată service_role în client. Nu se integrează API AI; instrucțiunile se transferă către Copilot/Forms prin clipboard.

Compilarea și testele locale nu înlocuiesc acceptanța pe serviciul real.

## v1.2 RC
Consultă ACTUALIZARE_v1.2.md, QA_v1.2.md și docs/STATUS_v1.2.md. Manuale actualizate: docs/FACILITATOR_v1.2.md și docs/PARTICIPANT_v1.2.md.

## v1.4 RC
Installation: ACTUALIZARE_v1.4.md. QA: QA_v1.4.md. Requirements: docs/MASTER_v1.4.md. Migration 009 required; test on staging first.
