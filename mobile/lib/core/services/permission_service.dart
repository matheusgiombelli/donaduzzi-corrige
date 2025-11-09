import 'package:donaduzzi_corrige/core/models/user.dart';

/// Serviço para verificação de permissões baseadas em roles (tipos de usuário).
///
/// Este serviço centraliza a lógica de permissões da aplicação,
/// facilitando manutenção e garantindo consistência.
class PermissionService {
  /// Verifica se o usuário pode criar disciplinas.
  ///
  /// Apenas coordenadores podem criar disciplinas.
  static bool canCreateDisciplina(User? user) {
    if (user == null) return false;
    return user.tipoUsuario == TipoUsuario.coordenador;
  }

  /// Verifica se o usuário pode editar disciplinas.
  ///
  /// Apenas coordenadores podem editar disciplinas.
  static bool canEditDisciplina(User? user) {
    if (user == null) return false;
    return user.tipoUsuario == TipoUsuario.coordenador;
  }

  /// Verifica se o usuário pode deletar disciplinas.
  ///
  /// Apenas coordenadores podem deletar disciplinas.
  static bool canDeleteDisciplina(User? user) {
    if (user == null) return false;
    return user.tipoUsuario == TipoUsuario.coordenador;
  }

  /// Verifica se o usuário pode gerenciar professores.
  ///
  /// Apenas coordenadores podem atribuir disciplinas a professores.
  static bool canManageProfessores(User? user) {
    if (user == null) return false;
    return user.tipoUsuario == TipoUsuario.coordenador;
  }

  /// Verifica se o usuário pode criar questões.
  ///
  /// Tanto professores quanto coordenadores podem criar questões.
  static bool canCreateQuestao(User? user) {
    if (user == null) return false;
    return true; // Todos os usuários autenticados podem criar questões
  }

  /// Verifica se o usuário pode criar provas.
  ///
  /// Apenas professores podem criar provas.
  static bool canCreateProva(User? user) {
    if (user == null) return false;
    return user.tipoUsuario == TipoUsuario.professor;
  }

  /// Verifica se o usuário pode corrigir provas.
  ///
  /// Apenas professores podem corrigir provas.
  static bool canCorrigirProva(User? user) {
    if (user == null) return false;
    return user.tipoUsuario == TipoUsuario.professor;
  }

  /// Verifica se o usuário é coordenador.
  static bool isCoordenador(User? user) {
    if (user == null) return false;
    return user.tipoUsuario == TipoUsuario.coordenador;
  }

  /// Verifica se o usuário é professor.
  static bool isProfessor(User? user) {
    if (user == null) return false;
    return user.tipoUsuario == TipoUsuario.professor;
  }

  /// Retorna a rota correta para o tipo de usuário após login.
  ///
  /// Coordenadores vão para /app/coordenador
  /// Professores vão para /app/professor
  static String getHomeRouteForUser(User? user) {
    if (user == null) return '/login';

    switch (user.tipoUsuario) {
      case TipoUsuario.coordenador:
        return '/app/coordenador';
      case TipoUsuario.professor:
        return '/app/professor';
    }
  }
}
