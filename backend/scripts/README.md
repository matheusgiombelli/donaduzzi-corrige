# Scripts de Inicializacao do Banco de Dados

Este diretorio contem scripts para popular o banco de dados com dados de teste para o sistema Donaduzzi Corrige.

## Scripts Disponiveis

### `seed_database.py` (RECOMENDADO)
Script principal que executa todos os outros scripts na ordem correta.

**Uso:**
```bash
# Local
cd backend
python scripts/seed_database.py

# Docker
docker-compose exec fastapi python scripts/seed_database.py
```

Este script cria:
- 5 usuarios (3 professores + 2 coordenadores)
- 6 disciplinas de Engenharia de Software
- 12 turmas (2 por disciplina)
- 36 questoes (6 por disciplina)

### Scripts Individuais

Caso precise executar apenas uma parte do seed:

#### `init_users.py`
Cria usuarios (professores e coordenadores)

```bash
python scripts/init_users.py
```

#### `init_disciplinas.py`
Cria disciplinas de Engenharia de Software

```bash
python scripts/init_disciplinas.py
```

**Dependencia:** Requer que `init_users.py` tenha sido executado primeiro.

#### `init_turmas.py`
Cria turmas para cada disciplina

```bash
python scripts/init_turmas.py
```

**Dependencia:** Requer que `init_disciplinas.py` tenha sido executado primeiro.

#### `init_questoes.py`
Cria questoes (multipla escolha e dissertativas) para cada disciplina

```bash
python scripts/init_questoes.py
```

**Dependencia:** Requer que `init_disciplinas.py` tenha sido executado primeiro.

## Dados Criados

### Usuarios

**Professores:**
- Maria Silva - maria.silva@donaduzzi.com
- Joao Santos - joao.santos@donaduzzi.com
- Ana Costa - ana.costa@donaduzzi.com

**Coordenadores:**
- Carlos Souza - carlos.souza@donaduzzi.com
- Paula Lima - paula.lima@donaduzzi.com

**Senha padrao para todos:** `senha123`

### Disciplinas

1. Desenvolvimento para Dispositivos Moveis (Prof. Maria Silva)
2. Banco de Dados (Prof. Joao Santos)
3. Persistencia em Banco de Dados (Prof. Ana Costa)
4. Programacao Orientada a Objetos (Prof. Maria Silva)
5. Arquitetura de Software (Prof. Joao Santos)
6. Testes de Software (Prof. Ana Costa)

### Turmas

Cada disciplina possui 2 turmas:
- Turma A (2025/1)
- Turma B (2025/1)

Total: 12 turmas

### Questoes

Cada disciplina possui 6 questoes:
- 60% multipla escolha (4 questoes)
- 40% dissertativas (2 questoes)
- Niveis variados: baixo, medio, alto

Total: 36 questoes

## Observacoes

- Todos os scripts sao idempotentes - podem ser executados multiplas vezes sem criar duplicatas
- Os scripts verificam se os registros ja existem antes de criar novos
- Cada script fornece feedback detalhado sobre o que foi criado ou ja existia
- Em caso de erro, as transacoes sao revertidas automaticamente

## Ordem de Execucao

Se executar scripts individualmente, siga esta ordem:

1. `init_users.py`
2. `init_disciplinas.py`
3. `init_turmas.py`
4. `init_questoes.py`

Ou simplesmente execute `seed_database.py` que faz tudo automaticamente.
