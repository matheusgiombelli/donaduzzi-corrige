# AGENTS.md

This document guides OpenAI-based agents when working in the Donaduzzi Corrige monorepo. Always read the relevant `CLAUDE.md` files in parallel; this file highlights the essentials so you can move fast without missing the local conventions.

## Quick Checklist
- Inspect existing changes with `git status` and never discard work you did not create.
- Load `.env` (see `.env.example`) before running local services.
- Prefer Docker Compose for full-stack bring-up: `docker-compose up --build`.
- When touching only one side of the repo, use the native tooling (`flutter run`, `python -m uvicorn main:app --reload`, `flutter test`, `pytest`).
- Run formatters/linters the project already uses (`flutter analyze`, `flutter format`, `pytest`, etc.) instead of introducing new ones.

## Repository Map
- `/mobile`: Flutter 3 app built with Cupertino widgets, Riverpod, Dio, Phosphor icons, and a custom light/dark theme system. Detailed rules live in `mobile/CLAUDE.md`.
- `/backend`: FastAPI API with async SQLAlchemy, JWT auth, Alembic migrations, and repository/controller layering. See `backend/CLAUDE.md`.
- `/docker-compose.yml`: Local orchestration for API, database, and Flutter web.
- `/README.md`: Portuguese high-level overview; character encoding may look odd but content is authoritative.

## Coordination Workflow
1. Identify the subsystem (mobile, backend, infra) and read its `CLAUDE.md` start to finish.
2. Look for additional guidance in sibling `AGENTS.md` files (e.g., `mobile/AGENTS.md` or `backend/AGENTS.md`) for condensed checklists.
3. Plan edits, keeping Cupertino-only UI on mobile and async patterns on backend.
4. Run the lowest-cost validation available (widget tests, unit tests, lint) before returning work.
5. Document assumptions, remaining risks, and manual verification steps in collaborator summaries.

## Gotchas
- Source files may contain accented characters; stick to UTF-8 but avoid introducing new encoding issues.
- The mobile app forbids Material widgets; mixing them in causes design regressions.
- Backend routes live under `/api`; authentication is enforced via middleware and `RESTRICTED_PATHS`.
- Docker-compose services expect PostgreSQL credentials from `.env`; missing values break bring-up.

## See Also
- `mobile/AGENTS.md`: condensed Flutter-specific playbook.
- `backend/AGENTS.md`: condensed FastAPI-specific playbook.
- `CLAUDE.md`: canonical, long-form documentation for each scope.
