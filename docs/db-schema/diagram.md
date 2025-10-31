```mermaid
erDiagram
    usuarios ||--o{ disciplinas : "possui"
    disciplinas ||--o{ turmas : "tem"
    provas ||--o{ provas_turma : "aplicada_em"
    turmas ||--o{ provas_turma : "recebe"
    provas ||--o{ questoes_prova : "contem"
    questao ||--o{ questoes_prova : "usada_em"
    questoes_prova ||--o{ alternativas_questao : "tem"
    alternativa ||--o{ alternativas_questao : "opcao_de"
    provas ||--o{ respostas : "respondida"
    questoes_prova ||--o{ respostas : "respondida"
    alternativa ||--o{ respostas : "escolhida"

    usuarios {
        int id PK
        varchar nome
        varchar email UK
        varchar senha
        enum tipo_usuario "professor, coordenador"
        boolean ativo
    }

    disciplinas {
        int id PK
        varchar nome
        int usuario_id FK
        boolean ativo
    }

    turmas {
        int id PK
        varchar nome
        int ano
        tinyint semestre
        int disciplina_id FK
        boolean ativo
    }

    provas {
        int id PK
        decimal valor_total
        decimal peso_multipla_escolha
        decimal peso_dissertativa
        date data_aplicacao
    }

    questao {
        int id PK
        int disciplina_id FK
        text titulo
        text enunciado
        varchar imagem_url
        enum tipo_questao "multipla_escolha, dissertativa"
        enum nivel_peso "baixo, medio, alto"
    }

    alternativa {
        int id PK
        text texto
    }

    provas_turma {
        int id PK
        int prova_id FK
        int turma_id FK
    }

    questoes_prova {
        int id PK
        int prova_id FK
        int questao_id FK
        tinyint ordem_questao
        enum nivel_peso_personalizado "baixo, medio, alto"
    }

    alternativas_questao {
        int id PK
        int questao_id FK
        int alternativa_id FK
        boolean correta
    }

    respostas {
        int id PK
        varchar matricula_aluno
        int prova_id FK
        int questoes_prova_id FK
        int alternativa_escolhida_id FK
        decimal nota_questao
        boolean acertou
    }
```