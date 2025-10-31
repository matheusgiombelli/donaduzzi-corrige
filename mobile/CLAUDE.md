# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Donaduzzi Corrige** is a Flutter application for correcting exams/tests for Donaduzzi Institution. The app is built using:
- Flutter SDK 3.0.0+
- Cupertino (iOS-style) design system (NOT Material Design)
- Riverpod for state management
- Dio for HTTP networking
- Phosphor Icons for iconography (with CupertinoIcons for native widgets)
- SVG support (flutter_svg)
- PDF viewing capabilities (pdfx)

## Development Commands

### Running the App
```bash
flutter run
```

### Testing
```bash
# Run all tests
flutter test

# Run a specific test file
flutter test test/widget_test.dart
```

### Build
```bash
# Build for Android
flutter build apk

# Build for iOS
flutter build ios

# Build for Windows
flutter build windows
```

### Code Quality
```bash
# Run linter
flutter analyze

# Format code
flutter format lib/

# Get dependencies
flutter pub get

# Clean build artifacts
flutter clean
```

## Architecture

### Core Patterns
- **UI Framework**: Pure Cupertino widgets (CupertinoApp, not MaterialApp)
- **State Management**: Flutter Riverpod with NotifierProvider pattern
- **Routing**: Named routes with onGenerateRoute in `lib/core/routes.dart`
- **Feature Structure**: Features are organized in `lib/features/` with subdirectories for each feature (login, home, etc.)

### Directory Structure
```
lib/
├── main.dart                    # App entry point, system configuration
├── app.dart                     # Root widget with ProviderScope and CupertinoApp
├── core/
│   ├── routes.dart             # Route definitions and navigation
│   ├── network/
│   │   ├── dio_client.dart     # HTTP client configuration
│   │   └── auth_middleware.dart # Bearer token interceptor
│   ├── theme/
│   │   ├── app_colors.dart     # Color palettes (light/dark themes)
│   │   ├── theme_provider.dart # Theme state management
│   │   └── theme_extensions.dart # WidgetRef & BuildContext extensions
│   ├── utils/
│   │   └── color_utils.dart    # Color manipulation utilities (darken, lighten)
│   └── widgets/                # Shared/reusable widgets
│       ├── app_page_scaffold.dart   # Scaffold for simple pages
│       ├── app_tab_scaffold.dart    # Scaffold for tab navigation
│       └── scaffolds.dart           # Barrel file for scaffolds
└── features/
    ├── main/                   # Main shell (post-login)
    │   └── pages/
    │       └── main_shell.dart # Tab navigation shell
    ├── login/
    │   └── pages/
    ├── home/
    │   └── pages/
    ├── provas/
    │   └── pages/
    ├── corrigir/
    │   └── pages/
    ├── questoes/
    │   └── pages/
    └── ajustes/
        └── pages/
```

### Theme System
The app uses a custom type-safe theme system with light/dark mode support:

- **Colors**: Defined in `lib/core/theme/app_colors.dart` with `AppColorsBase` abstract class
  - Light and dark palettes implement the base interface
  - Primary brand color: `#A90F2E` (Donaduzzi red)

- **Theme State**: Managed by Riverpod NotifierProvider in `theme_provider.dart`
  - State persisted using SharedPreferences
  - Three providers: `themeProvider`, `colorsProvider`, `brightnessProvider`

- **Accessing Theme**:
  ```dart
  // In ConsumerWidget via WidgetRef:
  final colors = ref.colors;
  final isDark = ref.isDark;
  ref.toggleTheme();

  // In regular widgets via BuildContext:
  final colors = context.colors;
  final isDark = context.isDark;
  ```

### Widget System
The app provides reusable scaffold widgets in `lib/core/widgets/`:

- **AppPageScaffold**: For simple pages with navigation bar
  - Automatically theme-aware (light/dark mode)
  - Optional back button and trailing actions
  - Usage: Detail pages, form pages, etc.

- **AppTabScaffold**: For tab-based navigation
  - Configurable via `TabConfig` class
  - Used in `main_shell.dart` (main navigation after login)
  - Receives list of tabs with page, icon, and label
  - **IMPORTANT**: Pages used inside tabs should NOT use `AppPageScaffold` or add their own navigation bar
  - Tab pages should return `CupertinoPageScaffold` directly without a navigation bar

- **Example**:
  ```dart
  // Simple page (NOT for tabs)
  AppPageScaffold(
    title: 'Details',
    child: YourContent(),
  )

  // Tab navigation (in main_shell.dart)
  AppTabScaffold(
    defaultTitle: 'App Name',
    tabs: [
      TabConfig(
        page: HomePage(),
        icon: PhosphorIconsRegular.house,
        label: 'Home',
      ),
    ],
  )

  // CORRECT: Page for use inside a tab
  class HomePage extends ConsumerWidget {
    @override
    Widget build(BuildContext context, WidgetRef ref) {
      final colors = ref.colors;
      return CupertinoPageScaffold(
        backgroundColor: colors.background,
        child: SafeArea(
          child: YourContent(),
        ),
      );
    }
  }

  // WRONG: Do NOT use AppPageScaffold inside tab pages
  class HomePage extends ConsumerWidget {
    @override
    Widget build(BuildContext context, WidgetRef ref) {
      return AppPageScaffold(  // ❌ WRONG - creates duplicate navbar
        title: 'Home',
        child: YourContent(),
      );
    }
  }
  ```

### Routing System
The app uses a simplified two-route architecture:

- **Public Route**: `/login` - Authentication page (initial route)
- **Private Route**: `/app` - Main application (post-login, requires authentication)

All routes are defined in `lib/core/routes.dart` with the `AppRoutes` class:
```dart
AppRoutes.login  // '/login'
AppRoutes.app    // '/app'
```

Navigation is handled via named routes:
```dart
Navigator.pushReplacementNamed(context, AppRoutes.app);
```

### Utilities
**ColorUtils** (`lib/core/utils/color_utils.dart`): Color manipulation utilities
- `ColorUtils.darken(Color color, [double amount])` - Darkens a color
- `ColorUtils.lighten(Color color, [double amount])` - Lightens a color
- Used for creating button disabled states and color variations

### Network Layer
- **Dio Client**: Configured in `lib/core/network/dio_client.dart`
- **Authentication**: Bearer token handled by `AuthInterceptor` in `auth_middleware.dart`
- Add token to requests: `options.headers['Authorization'] = 'Bearer $token'`

### JSON Parsing & Validation Best Practice

**CRITICAL**: Always validate JSON data before parsing, especially for authentication and sensitive operations. Use multi-layered validation to prevent null pointer exceptions and provide clear error messages.

#### Pattern for Robust fromJson Methods

```dart
// ✅ CORRECT - Validate before parsing
factory LoginResponse.fromJson(Map<String, dynamic> json) {
  try {
    // Layer 1: Validate required fields exist and are not null
    if (!json.containsKey('access_token') || json['access_token'] == null) {
      throw Exception('Campo access_token não encontrado ou é null');
    }

    if (!json.containsKey('user') || json['user'] == null) {
      throw Exception('Campo user não encontrado ou é null');
    }

    // Layer 2: Validate types
    if (json['user'] is! Map<String, dynamic>) {
      throw Exception('Campo user não é um objeto válido');
    }

    // Layer 3: Parse with validated data
    return LoginResponse(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  } catch (e) {
    rethrow;
  }
}
```

#### Pattern for API Response Validation

```dart
// ✅ CORRECT - Validate API response before parsing
Future<LoginResponse> login(String email, String password) async {
  final response = await _dio.post('/api/login', data: {...});

  if (response.statusCode == 200) {
    // Validate response.data is not null
    if (response.data == null) {
      throw AuthException('Resposta vazia do servidor');
    }

    // Validate response.data is a Map
    if (response.data is! Map<String, dynamic>) {
      throw AuthException('Formato de resposta inválido do servidor');
    }

    final data = response.data as Map<String, dynamic>;

    // Validate required fields before parsing
    if (!data.containsKey('access_token') || data['access_token'] == null) {
      throw AuthException('Token de acesso não encontrado na resposta');
    }

    return LoginResponse.fromJson(data);
  }

  throw AuthException('Erro ao fazer login. Código: ${response.statusCode}');
}
```

**Why this matters**:
- Prevents crashes from null values or invalid types
- Provides clear error messages to users instead of technical exceptions
- Makes debugging easier by pinpointing exactly which field is problematic
- Follows defensive programming principles

#### Error Handling Pattern

```dart
// ✅ CORRECT - Specific exception types with clear messages
class AuthException implements Exception {
  final String message;
  final int? statusCode;

  AuthException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

// Usage in UI
try {
  await authService.login(email, password);
} on AuthException catch (e) {
  // Show user-friendly error message
  showErrorDialog(e.message);
} catch (e) {
  // Unexpected errors
  showErrorDialog('Erro inesperado ao fazer login');
}
```

### Fonts & Assets
- Custom font: **Inter** (variable weight 400)
- Assets location: `assets/fonts/` and `assets/images/`

## Coding Standards

The project enforces strict linting rules via `analysis_options.yaml`:
- `avoid_print: true` - Use proper logging instead of print
- `prefer_const_constructors: true` - Use const where possible
- `prefer_final_locals: true` - Prefer final for local variables
- `avoid_dynamic_calls: true` - Avoid dynamic type calls
- `avoid_positional_boolean_parameters: true` - Use named parameters for booleans
- `public_member_api_docs: false` - Documentation not enforced

### Import Style

**CRITICAL**: Follow these import rules strictly:

**1. Absolute imports for cross-directory/cross-feature files:**
```dart
// ✅ CORRECT - Use package imports for anything outside current directory
import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/features/questoes/models/disciplina.dart';
import 'package:donaduzzi_corrige/features/questoes/providers/questoes_provider.dart';
```

**2. Simple relative imports ONLY for files in the same directory:**
```dart
// ✅ CORRECT - Same directory, no path navigation
import 'criar_disciplina_page.dart';
import 'visualizar_questoes_disciplina_page.dart';
```

**3. NEVER use relative imports with directory navigation:**
```dart
// ❌ WRONG - Never use ../ for imports
import '../../../core/theme/theme_extensions.dart';
import '../models/disciplina.dart';
import '../../providers/questoes_provider.dart';
```

**Summary:**
- Same directory → Simple import (`arquivo.dart`)
- Different directory → Absolute import (`package:donaduzzi_corrige/...`)
- Never use `../` in imports

**Why this pattern:**
- Easier refactoring (moving files doesn't break cross-directory imports)
- Better IDE support (autocomplete, navigation)
- Clearer dependencies (explicit package structure)
- Consistent across the entire codebase
- No confusion with relative path depth (`../../../` vs `../../`)

## Important Notes

1. **Cupertino Only**: This app uses iOS-style Cupertino widgets exclusively. Do not import or use Material widgets.

2. **Icons**: Use `phosphor_flutter` for most icons. `cupertino_icons` is available for native Cupertino widgets (e.g., `CupertinoNavigationBarBackButton`). Import: `import 'package:phosphor_flutter/phosphor_flutter.dart';`

3. **Portrait Only**: The app is locked to portrait orientation (configured in `main.dart`).

4. **Riverpod Pattern**: All state management uses Riverpod. Features should follow the NotifierProvider pattern seen in `theme_provider.dart`.

5. **Type Safety**: The theme system demonstrates the project's preference for type-safe patterns (e.g., `AppColorsBase` abstract class).

6. **Feature Organization**: Each feature lives in `lib/features/<feature_name>/` with its own subdirectories for pages, widgets, models, etc.

7. **Scaffolds**: Use `AppPageScaffold` for simple pages and `AppTabScaffold` for tab navigation (see `main_shell.dart`).

8. **Routes**: Navigation is centralized in `lib/core/routes.dart` with a simplified two-route system: `/login` (public) and `/app` (private, post-authentication).

9. **JSON Parsing & Validation**: Always validate JSON data before parsing. See the "JSON Parsing & Validation Best Practice" section for multi-layered validation patterns that prevent null pointer exceptions and provide clear error messages. This is especially critical for authentication and sensitive operations.

10. **Cupertino Dialogs - IMPORTANT**:
   - Always use the CORRECT BuildContext when working with dialogs
   - The dialog builder provides its own context - use it for closing the dialog
   - Use the outer context for navigation after the dialog closes
   - **DO NOT** use `isDestructiveAction: true` unless the action is truly destructive (like deleting data permanently)
   - For simple confirmations (like logout), both buttons should have the same color (default blue)
   - **CRITICAL**: When navigating from inside a tab (CupertinoTabScaffold), ALWAYS use `rootNavigator: true`

   **CORRECT Pattern (from a regular page)**:
   ```dart
   void _showConfirmDialog(BuildContext context) {
     showCupertinoDialog<void>(
       context: context,
       builder: (dialogContext) => CupertinoAlertDialog(
         title: const Text('Confirm'),
         content: const Text('Are you sure?'),
         actions: [
           CupertinoDialogAction(
             child: const Text('Cancel'),
             onPressed: () => Navigator.of(dialogContext).pop(),
           ),
           CupertinoDialogAction(
             child: const Text('Confirm'),
             onPressed: () async {
               Navigator.of(dialogContext).pop();
               if (context.mounted) {
                 Navigator.of(context).pushReplacementNamed('/route');
               }
             },
           ),
         ],
       ),
     );
   }
   ```

   **CORRECT Pattern (from inside a TAB - like AjustesPage)**:
   ```dart
   void _showLogoutDialog(BuildContext context) {
     showCupertinoDialog<void>(
       context: context,
       builder: (dialogContext) => CupertinoAlertDialog(
         title: const Text('Logout'),
         content: const Text('Are you sure?'),
         actions: [
           CupertinoDialogAction(
             child: const Text('Cancel'),
             onPressed: () => Navigator.of(dialogContext).pop(),
           ),
           CupertinoDialogAction(
             child: const Text('Logout'),
             onPressed: () async {
               Navigator.of(dialogContext).pop();
               // Perform logout operations
               if (context.mounted) {
                 // IMPORTANT: Use rootNavigator: true when inside a tab
                 Navigator.of(context, rootNavigator: true).pushReplacementNamed('/login');
               }
             },
           ),
         ],
       ),
     );
   }
   ```

   **WRONG Patterns**:
   ```dart
   // ❌ WRONG - Using wrong context
   builder: (_) => CupertinoAlertDialog(
     actions: [
       CupertinoDialogAction(
         onPressed: () => Navigator.pop(context),  // Wrong context!
       ),
     ],
   )

   // ❌ WRONG - Missing rootNavigator when navigating from a tab
   // This will cause: "Could not find a generator for route"
   Navigator.of(context).pushReplacementNamed('/login');  // Missing rootNavigator: true

   // ❌ WRONG - Unnecessary isDestructiveAction for simple confirmations
   CupertinoDialogAction(
     isDestructiveAction: true,  // Don't use for logout/simple confirms
     child: const Text('Logout'),
   )
   ```
- lembre-se de dar prioridade a utilização da biblioteca phosphor icons para icones do aplicativo