# Documentação - Sistema de Login e Persistência

## Visão Geral

Este documento descreve a arquitetura de autenticação e persistência de sessão do aplicativo, incluindo o fluxo de login, armazenamento de tokens e gerenciamento de estado de autenticação.

---

## Estrutura de Arquivos

### Frontend (Mobile - Flutter)

| Arquivo | Localização | Função |
|---------|------------|--------|
| **login_page.dart** | `mobile/lib/features/login/pages/` | Tela de login com campos de email e senha |
| **auth_middleware.dart** | `mobile/lib/core/network/` | Gerenciamento de token JWT e interceptor HTTP |
| **dio_client.dart** | `mobile/lib/core/network/` | Configuração do cliente HTTP (Dio) |
| **ajustes_page.dart** | `mobile/lib/features/ajustes/pages/` | Página de ajustes com função de logout |
| **app.dart** | `mobile/lib/` | Configuração inicial e rotas do aplicativo |
| **routes.dart** | `mobile/lib/core/` | Definição de rotas do aplicativo |

### Backend (Python/FastAPI)

| Arquivo | Localização | Função |
|---------|------------|--------|
| **login.py** | `backend/app/` | Autenticação JWT, validação de credenciais |
| **UsuarioModel.py** | `backend/app/models/` | Model SQLAlchemy do usuário |
| **middleware.py** | `backend/app/` | Middleware de verificação de autenticação |
| **AuthRoutes.py** | `backend/app/routers/` | Configuração de rotas protegidas |

---

## Como Funciona a Persistência

### 1. Armazenamento do Token (SharedPreferences)

O token JWT é armazenado localmente no dispositivo usando `SharedPreferences`:

```dart
// Arquivo: mobile/lib/core/network/auth_middleware.dart

class AuthTokenNotifier extends Notifier<String?> {
  @override
  String? build() {
    _loadToken();
    return null;
  }

  // Carrega o token quando o app inicia
  Future<String?> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token != null) {
      state = token;
    }
    return token;
  }

  // Salva o token após login bem-sucedido
  Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    state = token;
  }

  // Remove o token no logout
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    state = null;
  }
}
```

**Características:**
- [OK] Persiste após fechar o aplicativo
- [OK] Carregado automaticamente na inicialização
- [OK] Gerenciado via Riverpod (state management)
- Chave de armazenamento: `'auth_token'`

### 2. Injeção do Token nas Requisições HTTP

O `AuthInterceptor` adiciona automaticamente o token JWT no header de todas as requisições:

```dart
// Arquivo: mobile/lib/core/network/auth_middleware.dart

class AuthInterceptor extends Interceptor {
  final Ref _ref;

  AuthInterceptor(this._ref);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _ref.read(authTokenProvider);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Se receber 401 (não autorizado), limpa o token
    if (err.response?.statusCode == 401) {
      _ref.read(authTokenProvider.notifier).clearToken();
    }
    super.onError(err, handler);
  }
}
```

**Funcionamento:**
- [OK] Adiciona `Authorization: Bearer {token}` automaticamente
- [OK] Limpa token em caso de erro 401 (Unauthorized)
- [OK] Integrado com Dio (cliente HTTP)

### 3. Autenticação no Backend (JWT)

O backend usa JWT (JSON Web Tokens) para autenticação:

```python
# Arquivo: backend/app/login.py

# Configuração JWT
SECRET_KEY = os.getenv('SECRET_KEY', 'your-secret-key-here')
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 30

# Autentica usuário
async def authenticate_user(email: str, password: str):
    user = await get_user_by_email(email)
    if not user:
        return None
    if not pwd_context.verify(password, user.senha):
        return None
    return user

# Cria token JWT
def create_access_token(data: dict):
    to_encode = data.copy()
    expire = datetime.now(timezone.utc) + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)

# Valida token e retorna usuário
async def get_current_user(token: str):
    payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    email: str = payload.get("sub")
    user = await get_user_by_email(email)
    return user
```

**Características:**
- [OK] Tokens expiram em 30 minutos (configurável)
- [OK] Senhas hasheadas com bcrypt
- [OK] Algoritmo HS256 para assinatura JWT
- SECRET_KEY configurável via variável de ambiente

---

## Fluxo de Autenticação

### Estado Atual (com problemas identificados)

```
+-------------------------------------------------------------+
| 1. ABRIR APP                                                |
+-------------------------------------------------------------+
| [OK] AuthTokenNotifier.build() é chamado                    |
| [OK] _loadToken() carrega token do SharedPreferences        |
| [!!] App SEMPRE inicia em AppRoutes.initial ('/login')      |
| [!!] Mesmo com token válido, usuário vê tela de login       |
+-------------------------------------------------------------+
                          |
                          v
+-------------------------------------------------------------+
| 2. FAZER LOGIN                                              |
+-------------------------------------------------------------+
| [OK] Usuário preenche email e senha                         |
| [OK] Clica no botão "Entrar"                                |
| [!!] _entrar() apenas espera 500ms (não chama API!)         |
| [!!] Nenhum token é salvo                                   |
| [OK] Navega para AppRoutes.app ('/app')                     |
+-------------------------------------------------------------+
                          |
                          v
+-------------------------------------------------------------+
| 3. USAR APLICATIVO                                          |
+-------------------------------------------------------------+
| [!!] AuthInterceptor definido mas NÃO adicionado ao Dio     |
| [!!] Requisições HTTP NÃO incluem token no header           |
| [!!] Backend pode rejeitar requisições (se rotas protegidas)|
+-------------------------------------------------------------+
                          |
                          v
+-------------------------------------------------------------+
| 4. FAZER LOGOUT                                             |
+-------------------------------------------------------------+
| [OK] Usuário clica em "Sair" na página de ajustes           |
| [OK] Dialog de confirmação é exibido                        |
| [OK] clearToken() remove token do SharedPreferences         |
| [OK] Navega de volta para AppRoutes.login ('/login')        |
+-------------------------------------------------------------+
                          |
                          v
+-------------------------------------------------------------+
| 5. FECHAR E REABRIR APP                                     |
+-------------------------------------------------------------+
| [OK] Token (se existir) ainda está no SharedPreferences     |
| [OK] _loadToken() carrega o token novamente                 |
| [!!] App volta para tela de login (sem auto-login)          |
+-------------------------------------------------------------+
```

---

## Problemas Identificados

### 1. Login não conectado ao backend

**Arquivo:** `mobile/lib/features/login/pages/login_page.dart:133-139`

```dart
Future<void> _entrar() async {
  FocusScope.of(context).unfocus();
  setState(() => _carregando = true);

  // [!!] PROBLEMA: Apenas delay de 500ms, não chama API!
  await Future.delayed(const Duration(milliseconds: 500));

  setState(() => _carregando = false);
  if (mounted) {
    Navigator.of(context).pushReplacementNamed(AppRoutes.app);
  }
}
```

**Impacto:**
- [X] Qualquer email/senha permite "login"
- [X] Nenhum token é gerado ou salvo
- [X] Não há validação de credenciais
- [X] Backend não é consultado

**Solução necessária:**
- Chamar endpoint de login do backend (`POST /login`)
- Validar resposta e extrair token JWT
- Salvar token usando `authTokenProvider.notifier.setToken(token)`
- Tratar erros de autenticação

---

### 2. Sem auto-login ao reabrir o app

**Arquivo:** `mobile/lib/app.dart:18`

```dart
@override
Widget build(BuildContext context) {
  return CupertinoApp(
    // [!!] PROBLEMA: Sempre inicia em '/login'
    initialRoute: AppRoutes.initial, // = '/login'
    onGenerateRoute: AppRouter.generateRoute,
    // ...
  );
}
```

**Impacto:**
- [X] Usuário precisa fazer login toda vez que abre o app
- [X] Token salvo não é utilizado
- [X] Má experiência do usuário

**Solução necessária:**
- Criar rota inicial condicional baseada no token
- Se token existir e for válido -> navegar para `/app`
- Se token não existir ou for inválido -> navegar para `/login`
- Validar token com backend antes de auto-login

---

### 3. AuthInterceptor não está sendo usado

**Arquivo:** `mobile/lib/core/network/dio_client.dart:40`

```dart
static Dio getDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: kBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // [!!] PROBLEMA: Só adiciona ErrorInterceptor
  dio.interceptors.add(_ErrorInterceptor());

  // [X] FALTANDO: dio.interceptors.add(authInterceptor)

  return dio;
}
```

**Impacto:**
- [X] Token não é incluído nas requisições HTTP
- [X] Backend rejeita chamadas a rotas protegidas
- [X] Usuário "logado" não consegue acessar recursos

**Solução necessária:**
- Adicionar `AuthInterceptor` à lista de interceptors do Dio
- Garantir que Ref do Riverpod está disponível
- Testar requisições autenticadas

---

### 4. Rotas protegidas não configuradas no backend

**Arquivo:** `backend/app/routers/AuthRoutes.py`

```python
# [!!] PROBLEMA: Lista vazia
RESTRICTED_PATHS = []
```

**Impacto:**
- [X] Todas as rotas estão públicas
- [X] Não há proteção de recursos sensíveis
- [X] Token não é validado pelo middleware

**Solução necessária:**
- Definir quais rotas requerem autenticação
- Adicionar paths ao `RESTRICTED_PATHS`
- Exemplo: `["/usuarios", "/turmas", "/atividades"]`

---

## O que está funcionando

### 1. Persistência de Token
- [OK] Token é salvo em `SharedPreferences`
- [OK] Token persiste após fechar o app
- [OK] Token é carregado automaticamente ao abrir o app
- [OK] Gerenciamento via Riverpod (`AuthTokenNotifier`)

### 2. Logout Completo
- [OK] Botão de logout na página de ajustes
- [OK] Dialog de confirmação antes de sair
- [OK] Remove token do armazenamento local
- [OK] Navega para tela de login corretamente
- [OK] Usa `rootNavigator` para sair do contexto de tabs

**Arquivo:** `mobile/lib/features/ajustes/pages/ajustes_page.dart:259-291`

### 3. Backend JWT Robusto
- [OK] Geração de tokens JWT com expiração configurável
- [OK] Validação de tokens em requisições
- [OK] Hash de senhas com bcrypt
- [OK] Função `get_current_user()` para extrair usuário do token
- [OK] Middleware de autenticação implementado

### 4. Tratamento de Erro 401
- [OK] `AuthInterceptor.onError()` detecta 401
- [OK] Limpa token automaticamente quando expirado
- [OK] Força re-autenticação do usuário

---

## Checklist de Implementação Completa

Para ter um sistema de autenticação funcional completo, é necessário:

### Frontend (Mobile)

- [ ] **Conectar login ao backend**
  - [ ] Importar `dio_client.dart` no `login_page.dart`
  - [ ] Criar requisição `POST /login` com email/senha
  - [ ] Extrair token da resposta
  - [ ] Salvar token usando `authTokenProvider.notifier.setToken()`
  - [ ] Adicionar tratamento de erros (credenciais inválidas, timeout, etc.)

- [ ] **Implementar auto-login**
  - [ ] Criar `AuthGuard` ou função de verificação de token
  - [ ] Adicionar rota condicional em `app.dart`
  - [ ] Validar token com backend antes de auto-login
  - [ ] Navegar para `/app` se token válido, `/login` se inválido

- [ ] **Ativar AuthInterceptor**
  - [ ] Modificar `dio_client.dart` para aceitar `Ref` do Riverpod
  - [ ] Adicionar `AuthInterceptor` aos interceptors do Dio
  - [ ] Testar que header `Authorization` é enviado

- [ ] **Melhorar UX de login**
  - [ ] Adicionar loading indicator durante autenticação
  - [ ] Mostrar mensagens de erro específicas
  - [ ] Validar formato de email
  - [ ] Adicionar feedback visual de sucesso

### Backend (Python/FastAPI)

- [ ] **Configurar rotas protegidas**
  - [ ] Listar todas as rotas que requerem autenticação
  - [ ] Adicionar paths ao `RESTRICTED_PATHS` em `AuthRoutes.py`
  - [ ] Testar que middleware bloqueia acessos não autorizados

- [ ] **Endpoint de validação de token**
  - [ ] Criar rota `GET /auth/validate` ou similar
  - [ ] Retornar dados do usuário se token válido
  - [ ] Retornar 401 se token inválido/expirado

- [ ] **Refresh token (opcional)**
  - [ ] Implementar refresh token para sessões longas
  - [ ] Endpoint para renovar token sem re-login
  - [ ] Armazenar refresh token separadamente

### Testes

- [ ] **Testes de autenticação**
  - [ ] Login com credenciais válidas
  - [ ] Login com credenciais inválidas
  - [ ] Auto-login com token válido
  - [ ] Auto-login com token expirado
  - [ ] Logout e limpeza de token
  - [ ] Requisições autenticadas
  - [ ] Requisições sem token em rotas protegidas

---

## Providers e State Management

### Riverpod Providers

```dart
// Arquivo: mobile/lib/core/network/auth_middleware.dart

// Provider do token de autenticação
final authTokenProvider = NotifierProvider<AuthTokenNotifier, String?>(
  () => AuthTokenNotifier(),
);

// Provider do interceptor de autenticação
final authInterceptorProvider = Provider<AuthInterceptor>((ref) {
  return AuthInterceptor(ref);
});
```

### Uso dos Providers

```dart
// Ler o token atual
final token = ref.read(authTokenProvider);

// Observar mudanças no token
final token = ref.watch(authTokenProvider);

// Salvar token após login
await ref.read(authTokenProvider.notifier).setToken(jwtToken);

// Limpar token no logout
await ref.read(authTokenProvider.notifier).clearToken();

// Obter interceptor
final interceptor = ref.read(authInterceptorProvider);
```

---

## Referências

### Pacotes Utilizados

- **shared_preferences** (^2.3.4) - Persistência local de dados
- **dio** (^5.7.0) - Cliente HTTP
- **flutter_riverpod** (^2.6.1) - State management
- **go_router** (^14.6.2) - Navegação e rotas

### Backend

- **FastAPI** - Framework web Python
- **SQLAlchemy** - ORM para banco de dados
- **python-jose** - Implementação JWT
- **passlib + bcrypt** - Hash de senhas

---

## Notas Importantes

1. **Segurança:**
   - Nunca armazene senhas em texto plano
   - Use HTTPS em produção
   - Configure `SECRET_KEY` do JWT via variável de ambiente
   - Implemente rate limiting no endpoint de login

2. **Experiência do Usuário:**
   - Mostre feedback claro durante operações assíncronas
   - Trate todos os casos de erro (rede, servidor, credenciais)
   - Implemente "Esqueci minha senha" se necessário
   - Considere biometria para re-autenticação rápida

3. **Manutenção:**
   - Monitore expiração de tokens
   - Considere implementar refresh tokens para sessões longas
   - Log de tentativas de login (para segurança)
   - Documentar mudanças em autenticação

---

**Última atualização:** 2025-10-17
**Versão:** 1.0.0
