# Configuração Docker - Donaduzzi Corrige Mobile

## Estrutura de Arquivos

```
mobile/
├── Dockerfile.dev     # Desenvolvimento (Flutter Web)
├── Dockerfile.build   # Produção (APK Android)
└── .dockerignore      # Arquivos ignorados no build
```

## Desenvolvimento

### Opção 1: Stack Completo (Recomendado)

Inicia todos os serviços: Flutter Web + FastAPI + PostgreSQL

```bash
# Na raiz do projeto
docker-compose up
```

Serviços disponíveis:
- Flutter Web: http://localhost:3000
- FastAPI: http://localhost:8000
- PostgreSQL: localhost:5432

### Opção 2: Apenas Flutter Web

Inicia somente o frontend (útil se o backend já estiver rodando localmente):

```bash
docker-compose up flutter-web
```

### Comandos Úteis

```bash
# Iniciar em background
docker-compose up -d

# Ver logs de todos os serviços
docker-compose logs -f

# Ver logs de um serviço específico
docker-compose logs -f flutter-web

# Rebuild após mudanças no pubspec.yaml ou Dockerfiles
docker-compose up --build

# Rebuild de um serviço específico
docker-compose up --build flutter-web

# Parar todos os serviços
docker-compose down
```

## Produção (Build APK)

Gera o APK Android de produção:

```bash
# Na pasta /mobile
docker build -f Dockerfile.build -t flutter-apk .
docker create --name flutter-temp flutter-apk
docker cp flutter-temp:/output/app-release.apk ./app-release.apk
docker rm flutter-temp
```

O arquivo `app-release.apk` será criado em `mobile/`

## Configuração de Ambiente

As variáveis de ambiente estão centralizadas no arquivo `.env` na raiz do projeto.

Variáveis disponíveis:
- Configurações do PostgreSQL (DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_NAME)
- FastAPI (HOST, PORT, BASE_URL)
- JWT (SECRET_KEY, JWT_EXPIRATION_MINUTES)
- Mobile (BASE_URL é lida pelo Flutter para acessar a API)

Para criar o arquivo `.env`:

```bash
# Na raiz do projeto
cp .env.example .env
```

Edite o `.env` conforme necessário para seu ambiente.
