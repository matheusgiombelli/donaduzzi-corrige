# Este conjunto conterá os caminhos que exigem autenticação.
# Caminhos como "/login", "/docs" e "/openapi.json" NÃO devem ser incluídos aqui.
RESTRICTED_PATHS = set([
    "/api/questoes",
    "/api/questoes/{path_param}",
    "/api/disciplinas",
    "/api/disciplinas/{path_param}",
    "/api/turmas",
    "/api/turmas/{path_param}",
    "/api/turmas/disciplina/{path_param}",
    "/api/provas",
    "/api/provas/{path_param}",
    "/api/statistics",
    "/api/statistics/{path_param}",
])