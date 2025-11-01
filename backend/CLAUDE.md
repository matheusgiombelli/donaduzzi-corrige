# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with the backend API.

## Project Overview

**Donaduzzi Corrige Backend** is a FastAPI REST API for managing exam corrections. The API provides endpoints for authentication, user management, exam management, and grading functionality.

## Technology Stack

- **Framework**: FastAPI 0.116+
- **Database**: PostgreSQL 16 with SQLAlchemy 2.0+ (async)
- **Authentication**: JWT (python-jose) with Bearer tokens
- **Password Hashing**: Bcrypt (passlib)
- **Migrations**: Alembic
- **Validation**: Pydantic v2
- **ASGI Server**: Uvicorn
- **ORM**: SQLAlchemy with async support (asyncpg)

## Development Commands

### Running the API
```bash
# Development with auto-reload
python -m uvicorn main:app --reload

# Or using main.py directly
python main.py

# Production-like
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --workers 4
```

### Database
```bash
# Create a new migration
alembic revision --autogenerate -m "description"

# Apply migrations
alembic upgrade head

# Rollback migration
alembic downgrade -1
```

### Dependencies
```bash
# Install dependencies
pip install -r requirements.txt

# Update dependencies
pip freeze > requirements.txt
```

## Architecture

### Core Patterns
- **Layered Architecture**: Routers → Services → Repository → Models
  - **Routers**: HTTP endpoint definitions and request/response handling
  - **Services**: Business logic layer
  - **Repository**: Data access layer abstraction
- **Dependency Injection**: FastAPI's Depends() for database sessions
- **Async/Await**: Full async support throughout the application
- **Middleware**: Custom authentication middleware

### Directory Structure
```
backend/
├── main.py                      # Application entry point, CORS, lifespan
├── requirements.txt
├── Dockerfile
├── test/                        # Test files
└── app/
    ├── database.py              # Database configuration, engine, session
    ├── middleware.py            # AuthMiddleware for protected routes
    ├── login.py                 # JWT authentication logic & /api/login endpoint
    ├── models/                  # SQLAlchemy ORM models
    │   ├── UsuarioModel.py
    │   ├── TurmaModel.py
    │   ├── DisciplinaModel.py
    │   ├── ProvaModel.py
    │   ├── QuestaoModel.py
    │   ├── AlternativaModel.py
    │   ├── RespostaModel.py
    │   ├── ProvasTurmaModel.py          # Junction table: Prova ↔ Turma
    │   ├── QuestoesProvaModel.py        # Junction table: Questao ↔ Prova
    │   └── AlternativasQuestaoModel.py  # Junction table: Alternativa ↔ Questao
    ├── schemas/                 # Pydantic validation schemas
    │   ├── UsuarioSchema.py
    │   ├── TurmaSchema.py
    │   ├── QuestaoSchema.py
    │   ├── DisciplinaSchema.py
    │   └── ...
    ├── services/                # Business logic layer
    │   ├── UsuarioService.py
    │   ├── QuestaoService.py
    │   └── DisciplinaService.py
    ├── repository/              # Data access layer
    │   └── UsuarioRepository.py # (To be expanded)
    └── routers/                 # API route definitions (naming: singular)
        ├── __init__.py          # Main api_router aggregator (prefix="/api")
        ├── AuthRoute.py         # RESTRICTED_PATHS configuration
        ├── HealthRoute.py       # Health check endpoint
        ├── UsuarioRoute.py
        ├── QuestaoRoute.py
        └── DisciplinaRoute.py
```

## Database Layer

### Connection & Session Management
The database configuration is in `app/database.py`:

```python
from app.database import db_dependency, get_db, init_db, close_db

# Dependency injection (preferred)
async def endpoint(db: db_dependency):
    # db is AsyncSession
    pass

# Manual session (advanced use)
async for db in get_db():
    # Use db
    pass
```

**Important**:
- All database operations must be async (`await`)
- Use `db_dependency` type annotation for route dependencies
- Sessions auto-rollback on exceptions
- Connection pool: size=5, max_overflow=10

### Models
SQLAlchemy models inherit from `Base` and use async patterns:

```python
from app.database import Base
from sqlalchemy import Column, Integer, String
from sqlalchemy.orm import relationship

class MyModel(Base):
    __tablename__ = 'my_table'

    id = Column(Integer, primary_key=True, autoincrement=True)
    name = Column(String(100), nullable=False)
```

**Domain Models**:
- **Usuario**: Users (professor, coordenador types)
- **Turma**: Classes/Classrooms
- **Disciplina**: Subjects/Disciplines
- **Prova**: Exams/Tests
- **Questao**: Questions
- **Alternativa**: Answer options/alternatives
- **Resposta**: Student responses
- **ProvasTurma**: Many-to-many: Prova ↔ Turma
- **QuestoesProva**: Many-to-many: Questao ↔ Prova
- **AlternativasQuestao**: Many-to-many: Alternativa ↔ Questao

### Querying
Use SQLAlchemy 2.0 style with `select()`:

```python
from sqlalchemy import select
from app.models.UsuarioModel import Usuario

# Fetch one
result = await db.execute(select(Usuario).where(Usuario.id == user_id))
user = result.scalar_one_or_none()

# Fetch many
result = await db.execute(select(Usuario).where(Usuario.ativo == True))
users = result.scalars().all()

# Create
new_user = Usuario(nome="Name", email="email@example.com")
db.add(new_user)
await db.commit()
await db.refresh(new_user)

# Update
user.nome = "New Name"
await db.commit()

# Delete
await db.delete(user)
await db.commit()
```

## Authentication System

### JWT Configuration
Located in `app/login.py`:

- **Algorithm**: HS256
- **Token Expiry**: 30 minutes (configurable)
- **Secret Key**: Configured via environment variable (production) or hardcoded (development)

### Authentication Flow

1. **Login** (`POST /api/login`):
   - Accepts email + password
   - Returns JWT access token
   - Validates against hashed password (bcrypt)

2. **Protected Routes**:
   - Must include `Authorization: Bearer <token>` header
   - Middleware validates token on all routes in `RESTRICTED_PATHS`
   - User object available via `request.state.user`

3. **Password Hashing**:
   ```python
   from app.login import get_password_hash, verify_password

   # Hash password
   hashed = get_password_hash("plain_password")

   # Verify password
   is_valid = verify_password("plain_password", hashed)
   ```

### Response Serialization Best Practice

**CRITICAL**: When returning responses from endpoints, especially with nested Pydantic models, always return the Pydantic schema directly instead of mixing dict with Pydantic objects:

```python
# ❌ WRONG - Mixing dict with Pydantic objects causes inconsistent serialization
@router.post("/login", response_model=LoginResponseSchema)
async def login(data: LoginRequestForm):
    user_data = UserDataSchema(...)
    return {
        "access_token": token,
        "token_type": "bearer",
        "user": user_data  # Pydantic object in dict - may serialize as null!
    }

# ✅ CORRECT - Return Pydantic schema directly
@router.post("/login", response_model=LoginResponseSchema)
async def login(data: LoginRequestForm):
    user_data = UserDataSchema(...)
    return LoginResponseSchema(
        access_token=token,
        token_type="bearer",
        user=user_data  # FastAPI handles serialization correctly
    )
```

**Why this matters**: FastAPI's serialization engine works best when you return Pydantic models directly. Mixing Python dicts with Pydantic objects can lead to incorrect JSON serialization, causing fields to be serialized as `null` or with incorrect types.

### Middleware (`app/middleware.py`)

**AuthMiddleware** intercepts requests and validates JWT tokens:
- Checks if route is in `RESTRICTED_PATHS` (from `app/routers/AuthRoute.py`)
- Extracts Bearer token from `Authorization` header
- Validates token and loads user into `request.state.user`
- Returns 401 if authentication fails

**IMPORTANT**: Add protected routes to `RESTRICTED_PATHS` in `app/routers/AuthRoute.py`:
```python
RESTRICTED_PATHS = set([
    "/api/users",
    "/api/provas",
    # Add more protected paths here (include /api prefix)
])
```

### Getting Current User
```python
from app.login import get_current_user

async def protected_endpoint(
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    # current_user is the authenticated Usuario object
    pass
```

## API Routes

### Router Organization
Routes are organized in `app/routers/`:

- **Main Router**: `api_router` in `app/routers/__init__.py`
  - Configured with `prefix="/api"` - all routes will have `/api` prefix
  - Aggregates all feature routers
  - Included in `main.py` via `app.include_router(api_router)`

- **Authentication**: Handled in `app/login.py` with `login_router`
  - `POST /api/login` - Authenticate and get JWT token

- **Health Check**: Handled in `app/routers/HealthRoute.py`
  - `GET /api/health` - Check database connection and API status

- **Feature Routers**: Add new routers in `app/routers/` (naming convention: singular)
  ```python
  from fastapi import APIRouter

  my_router = APIRouter(prefix="/my-feature", tags=["MyFeature"])

  @my_router.get("/")
  async def list_items(db: db_dependency):
      # Implementation
      pass

  # Register in app/routers/__init__.py
  api_router.include_router(my_router)

  # Final route: GET /api/my-feature/
  ```

**IMPORTANT**: All routes automatically receive the `/api` prefix from `api_router`. When defining RESTRICTED_PATHS or calling endpoints, always include the `/api` prefix.

### Schemas (Pydantic)
Located in `app/schemas/`, used for request/response validation:

```python
from pydantic import BaseModel, EmailStr

class MySchema(BaseModel):
    name: str
    email: EmailStr
    age: int | None = None

    class Config:
        from_attributes = True  # Enable ORM mode for SQLAlchemy models
```

## Environment Variables

Required variables (defined in root `.env`):

```bash
# Database
DB_HOST=localhost          # postgres (in Docker)
DB_PORT=5432
DB_USER=your_user
DB_PASSWORD=your_password
DB_NAME=donaduzzi_db

# JWT (production)
SECRET_KEY=your-secret-key-here
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
```

## Error Handling

Use FastAPI's `HTTPException` for API errors:

```python
from fastapi import HTTPException, status

# Not found
raise HTTPException(
    status_code=status.HTTP_404_NOT_FOUND,
    detail="User not found"
)

# Unauthorized
raise HTTPException(
    status_code=status.HTTP_401_UNAUTHORIZED,
    detail="Invalid credentials",
    headers={"WWW-Authenticate": "Bearer"}
)

# Validation error
raise HTTPException(
    status_code=status.HTTP_400_BAD_REQUEST,
    detail="Invalid email format"
)
```

## Important Notes

1. **API Prefix**: All API routes use `/api` prefix (configured in `api_router`)
2. **Async Everywhere**: All database operations and route handlers should be async
3. **Session Management**: Always use `db_dependency` for database sessions
4. **Authentication**: Add protected routes to `RESTRICTED_PATHS` in `AuthRoutes.py` (include `/api` prefix)
5. **Password Security**: Never store plain passwords; always use `get_password_hash()`
6. **API Documentation**: Available at `/docs` (Swagger UI) and `/redoc` (ReDoc)
7. **Health Check**: `GET /api/health` endpoint for monitoring (checks DB connection)
8. **CORS**: Currently set to allow all origins (`*`) - configure properly for production
9. **Environment**: Use `.env` file for configuration (see `.env.example`)
10. **Migrations**: Use Alembic for database schema changes
11. **Type Annotations**: Use type hints for better IDE support and validation

## Coding Standards

- Use **snake_case** for Python variables, functions, and files
- Use **PascalCase** for classes and Pydantic models
- **File naming convention**: Use singular form (e.g., `QuestaoRoute.py`, `UsuarioService.py`, `UsuarioRepository.py`)
- **Language convention**:
  - **Domain entities**: Portuguese (e.g., `Usuario`, `Questao`, `Disciplina`, `Turma`, `Prova`, `Alternativa`, `Resposta`)
  - **Technical terms**: English (e.g., `Model`, `Schema`, `Service`, `Repository`, `Route`)
  - **Example**: `UsuarioModel.py`, `UsuarioSchema.py`, `UsuarioService.py`, `UsuarioRepository.py`, `UsuarioRoute.py`
  - ❌ **Never mix**: `UserRepository.py` or `UsuarioModel.py` with `User` inside the class
- Prefer **explicit imports** over wildcard imports
- Keep **HTTP handling** in **routers** (endpoints, request/response)
- Keep **business logic** in **services** layer
- Keep **data access** in **repository layer**
- Use **Pydantic schemas** for all API input/output
- Follow **FastAPI best practices** for dependency injection
- Write **async functions** for all I/O operations
- Use **type annotations** consistently

## Common Patterns

### Creating a New Feature

Follow this step-by-step guide to add a new feature following the layered architecture:

1. **Model** (`app/models/MyModel.py`):
   ```python
   from app.database import Base
   from sqlalchemy import Column, Integer, String

   class MyModel(Base):
       __tablename__ = 'my_table'
       id = Column(Integer, primary_key=True, autoincrement=True)
       name = Column(String(100), nullable=False)
   ```

2. **Schema** (`app/schemas/MySchema.py`):
   ```python
   from pydantic import BaseModel

   class MyCreateSchema(BaseModel):
       name: str

   class MyResponseSchema(BaseModel):
       id: int
       name: str

       class Config:
           from_attributes = True
   ```

3. **Repository** (`app/repository/EntityRepository.py`) - Optional, for complex data access:
   ```python
   from sqlalchemy import select
   from app.models.EntityModel import Entity

   async def get_by_id(db, id: int):
       result = await db.execute(select(Entity).where(Entity.id == id))
       return result.scalar_one_or_none()

   async def create(db, data):
       item = Entity(**data.dict())
       db.add(item)
       await db.commit()
       await db.refresh(item)
       return item
   ```

   **Note**: Replace `Entity` with your domain entity name in Portuguese (e.g., `Usuario`, `Questao`, etc.)

4. **Service** (`app/services/MyService.py`):
   ```python
   from sqlalchemy import select
   from sqlalchemy.ext.asyncio import AsyncSession
   from app.models.MyModel import MyModel
   from app.schemas.MySchema import MyCreateSchema

   class MyService:
       def __init__(self, db: AsyncSession):
           self.db = db

       async def get_by_id(self, id: int):
           result = await self.db.execute(
               select(MyModel).where(MyModel.id == id)
           )
           return result.scalar_one_or_none()

       async def create(self, data: MyCreateSchema):
           # Business logic here
           item = MyModel(**data.dict())
           self.db.add(item)
           await self.db.commit()
           await self.db.refresh(item)
           return item
   ```

5. **Router** (`app/routers/MyRoute.py`) - Note: singular naming:
   ```python
   from fastapi import APIRouter, HTTPException, status, Depends
   from app.database import db_dependency
   from app.login import get_current_user
   from app.models.UsuarioModel import Usuario
   from app.schemas.MySchema import MyCreateSchema, MyResponseSchema
   from app.services.MyService import MyService

   router = APIRouter(prefix="/my-feature", tags=["MyFeature"])

   @router.post("/", response_model=MyResponseSchema)
   async def create(
       data: MyCreateSchema,
       db: db_dependency,
       current_user: Usuario = Depends(get_current_user)
   ):
       service = MyService(db)
       return await service.create(data)

   @router.get("/{id}", response_model=MyResponseSchema)
   async def get_by_id(
       id: int,
       db: db_dependency,
       current_user: Usuario = Depends(get_current_user)
   ):
       service = MyService(db)
       item = await service.get_by_id(id)
       if not item:
           raise HTTPException(
               status_code=status.HTTP_404_NOT_FOUND,
               detail=f"Item {id} not found"
           )
       return item
   ```

6. **Register Router** in `app/routers/__init__.py`:
   ```python
   from app.routers.MyRoute import router as my_router

   api_router.include_router(my_router)
   ```

7. **Add Protected Routes** in `app/routers/AuthRoute.py` if needed:
   ```python
   RESTRICTED_PATHS = set([
       "/api/my-feature",
       "/api/my-feature/{path_param}",
       # ... other paths
   ])
   ```

8. **Migration**:
   ```bash
   alembic revision --autogenerate -m "Add MyModel table"
   alembic upgrade head
   ```