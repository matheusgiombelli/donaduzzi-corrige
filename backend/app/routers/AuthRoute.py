# Este conjunto conterá os caminhos que exigem autenticação.
# Caminhos como "/login", "/docs" e "/openapi.json" NÃO devem ser incluídos aqui.
RESTRICTED_PATHS = set([
    "/api/questoes",
    "/api/questoes/{path_param}",
    "/api/questoes/disciplina/{path_param}/estatisticas",
    "/api/disciplinas",
    "/api/disciplinas/{path_param}",
    "/api/turmas",
    "/api/turmas/{path_param}",
    "/api/turmas/disciplina/{path_param}",
])