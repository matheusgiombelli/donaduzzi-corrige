# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with this monorepo.

## Project Overview

**Donaduzzi Corrige** is an exam/test correction application for Donaduzzi Institution. The project is organized as a monorepo containing a mobile app and a backend API.

## Technology Stack

- **Mobile**: Flutter 3.0.0+ with Cupertino (iOS-style) design
- **Backend**: FastAPI (Python) with SQLAlchemy and PostgreSQL
- **Infrastructure**: Docker Compose for local development

## Monorepo Structure

```
/
├── mobile/          # Flutter mobile application
│   └── CLAUDE.md   # Mobile-specific documentation
├── backend/         # FastAPI backend application
│   └── CLAUDE.md   # Backend-specific documentation
├── docker-compose.yml
└── .env
```

### Mobile (`/mobile`)
Flutter application with:
- Cupertino (iOS-style) widgets
- Riverpod for state management
- Dio for HTTP networking
- Custom theme system (light/dark mode)

**For mobile development details, see: `/mobile/CLAUDE.md`**

### Backend (`/backend`)
FastAPI application with:
- SQLAlchemy with async PostgreSQL
- JWT authentication
- Repository pattern architecture
- Alembic for database migrations

**For backend development details, see: `/backend/CLAUDE.md`**

## Quick Start

### Running with Docker Compose
```bash
docker-compose up --build
```

Services:
- **flutter-web**: http://localhost:3000 (Flutter web)
- **fastapi**: http://localhost:8000 (API)
- **postgres**: localhost:5432 (Database)

### Running Individually

**Mobile:**
```bash
cd mobile
flutter run
```

**Backend:**
```bash
cd backend
python -m uvicorn main:app --reload
```

## Documentation Navigation

- **Mobile development**: See `/mobile/CLAUDE.md` for Flutter architecture, widgets, routing, theme system, and coding standards
- **Backend development**: See `/backend/CLAUDE.md` for API structure, database models, authentication, and endpoints

## Environment Variables

Required environment variables are defined in `.env` (see `.env.example` for template):
- Database credentials (PostgreSQL)
- JWT secret keys
- API configuration