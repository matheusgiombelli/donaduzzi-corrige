# AGENTS.md (Backend)

Consult this digest alongside `backend/CLAUDE.md` before modifying the FastAPI service.

## Fundamentals
- Stack: FastAPI, async SQLAlchemy (asyncpg), Pydantic v2, JWT auth (python-jose), bcrypt password hashing.
- Keep everything **async** from routers to repositories; mixing sync calls leads to blocking issues.
- Routes are grouped under `/api` via `app/routers/__init__.py`. Extend `api_router` there when adding modules.
- Use dependency injection with `db_dependency` to access an `AsyncSession`.

## Layered Architecture
- **Models** (`app/models`): SQLAlchemy ORM classes; maintain naming consistency (`FooModel.py`).
- **Schemas** (`app/schemas`): Pydantic models; expose `from_attributes = True` on response schemas.
- **Repositories** (`app/repository`): Data access functions; keep SQL isolated here.
- **Controllers** (`app/controllers`): Business logic orchestrating repositories.
- **Routers** (`app/routers`): FastAPI endpoints and request/response binding.
- **Middleware** (`app/middleware.py`): JWT-based authorization; update `RESTRICTED_PATHS` for new protected routes.

## Essential Commands
- Run dev server: `python -m uvicorn main:app --reload`.
- Run tests (if configured): `pytest`.
- Handle migrations: `alembic revision --autogenerate -m "title"` and `alembic upgrade head`.
- Sync deps: `pip install -r requirements.txt`.

## Database Practices
- Always `await` repository calls; sessions auto-rollback on exceptions.
- Use SQLAlchemy `select()` instead of raw SQL whenever possible.
- When adding models, create matching Alembic migrations and schemas.
- Keep relationships explicit (ForeignKey, relationship) to enable eager loading where required.

## Security Notes
- Passwords must go through `get_password_hash` / `verify_password`.
- Tokens: issue via `create_access_token`, respect `ACCESS_TOKEN_EXPIRE_MINUTES`.
- Add new protected endpoints to `RESTRICTED_PATHS` (with `/api` prefix).

## Validation and Errors
- Raise `HTTPException` with FastAPI status codes for predictable API responses.
- Leverage Pydantic `EmailStr`, `conint`, etc., for stricter validation.

## Pitfalls to Avoid
- Mixing sync and async DB calls.
- Returning ORM instances directly; convert to Pydantic schemas.
- Forgetting to register routers in `app/routers/__init__.py`.
- Leaving migrations out of sync with model changes.
