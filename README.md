# Donaduzzi Corrige

Sistema de correção de provas e exames desenvolvido para a Instituição Donaduzzi. Aplicação full-stack com interface mobile e API backend robusta.

## Visão Geral

O **Donaduzzi Corrige** é uma plataforma completa para gestão e correção de avaliações acadêmicas. O projeto foi estruturado como um monorepo contendo uma aplicação mobile desenvolvida em Flutter e uma API backend em FastAPI, garantindo alta performance e escalabilidade.

### Principais Funcionalidades

- Correção automatizada de provas e exames
- Interface mobile intuitiva com design iOS-style (Cupertino)
- Sistema de autenticação seguro com JWT
- Suporte a tema claro e escuro
- Arquitetura escalável e manutenível

## Tecnologias Utilizadas

### Mobile
- **Flutter 3.0.0+** - Framework multiplataforma
- **Cupertino Widgets** - Design iOS-style
- **Riverpod** - Gerenciamento de estado
- **Dio** - Cliente HTTP
- **flutter_dotenv** - Gerenciamento de variáveis de ambiente

### Backend
- **FastAPI** - Framework web assíncrono (Python)
- **SQLAlchemy** - ORM para banco de dados
- **PostgreSQL** - Banco de dados relacional
- **Alembic** - Migrações de banco de dados
- **JWT** - Autenticação e autorização

### Infraestrutura
- **Docker & Docker Compose** - Containerização e orquestração
- **Git** - Controle de versão

## Estrutura do Projeto

```
donaduzzi-corrige/
├── mobile/                 # Aplicação Flutter
│   ├── lib/               # Código-fonte do app
│   ├── CLAUDE.md          # Documentação específica do mobile
│   └── pubspec.yaml       # Dependências Flutter
├── backend/               # API FastAPI
│   ├── app/               # Código-fonte da API
│   ├── alembic/           # Migrações do banco
│   ├── CLAUDE.md          # Documentação específica do backend
│   └── requirements.txt   # Dependências Python
├── docker-compose.yml     # Configuração dos serviços
├── .env                   # Variáveis de ambiente
├── CLAUDE.md              # Documentação geral do projeto
└── README.md              # Este arquivo
```

## Pré-requisitos

### Desenvolvimento com Docker (Recomendado)
- [Docker](https://www.docker.com/get-started) 20.10+
- [Docker Compose](https://docs.docker.com/compose/install/) 1.29+

### Desenvolvimento Local

#### Mobile
- [Flutter SDK](https://flutter.dev/docs/get-started/install) 3.0.0+
- [Dart SDK](https://dart.dev/get-dart) 2.17.0+
- Android Studio ou Xcode (para emuladores)

#### Backend
- [Python](https://www.python.org/downloads/) 3.9+
- [PostgreSQL](https://www.postgresql.org/download/) 13+
- pip (gerenciador de pacotes Python)

## Configuração e Instalação

### 1. Clone o Repositório

```bash
git clone <url-do-repositorio>
cd donaduzzi-corrige
```

### 2. Configure as Variáveis de Ambiente

Crie um arquivo `.env` na raiz do projeto baseado no `.env.example`:

```bash
cp .env.example .env
```

Edite o arquivo `.env` com suas configurações locais.

### 3. Executar o Projeto

#### Opção 1: Docker Compose (Recomendado)

Execute todos os serviços com um único comando:

```bash
docker-compose up --build
```

Os serviços estarão disponíveis em:
- **Flutter Web**: http://localhost:3000
- **API Backend**: http://localhost:8000
- **API Docs (Swagger)**: http://localhost:8000/docs
- **PostgreSQL**: localhost:5432

#### Opção 2: Execução Individual

**Backend:**

```bash
cd backend

# Criar ambiente virtual
python -m venv venv

# Ativar ambiente virtual
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

# Instalar dependências
pip install -r requirements.txt

# Executar servidor
python -m uvicorn main:app --reload
```

**Mobile:**

```bash
cd mobile

# Instalar dependências
flutter pub get

# Executar aplicação
flutter run
```

## Comandos Docker Úteis

### Iniciar Serviços

```bash
docker-compose up --build
```

### Parar Serviços

```bash
docker-compose down
```

### Reiniciar Apenas um Serviço

```bash
docker-compose restart fastapi
```

### Ver Logs

```bash
# Todos os serviços
docker-compose logs -f

# Serviço específico
docker-compose logs -f fastapi
```

### Limpar Docker Completamente

Use este comando para remover todos os containers, imagens, volumes e cache do Docker (útil para resolver problemas ou começar do zero):

```bash
docker-compose down -v && \
docker system prune -a --volumes --force && \
docker builder prune --all --force && \
docker image prune -a --force && \
docker container prune --force && \
docker volume prune --force && \
docker network prune --force
```

**Atenção**: Este comando remove TODOS os containers, imagens e volumes do Docker no seu sistema, não apenas deste projeto.

## Documentação Adicional

Para informações detalhadas sobre cada parte do projeto, consulte:

- **[Documentação Geral](/CLAUDE.md)** - Visão geral do monorepo
- **[Documentação Mobile](/mobile/CLAUDE.md)** - Arquitetura Flutter, widgets, rotas e padrões
- **[Documentação Backend](/backend/CLAUDE.md)** - Estrutura da API, modelos, autenticação e endpoints

## Testes

### Mobile

```bash
cd mobile
flutter test
```

### Backend

```bash
cd backend
pytest
```