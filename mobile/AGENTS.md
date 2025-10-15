# AGENTS.md (Mobile)

Reference this checklist alongside `mobile/CLAUDE.md` whenever you touch the Flutter client.

## Core Principles
- Use **Cupertino** widgets only; do not import `material.dart`.
- Manage state with **Riverpod** (NotifierProvider pattern). Avoid other state managers.
- Fetch data with **Dio**; configure it through `lib/core/network/dio_client.dart`.
- Respect the custom theme system (`AppColorsBase`, `theme_provider.dart`) and expose new colors through the established abstractions.
- Prefer **Phosphor Icons** (`phosphor_flutter`) for custom icons; reserve `CupertinoIcons` for native controls.

## Project Layout
- `lib/app.dart`: ProviderScope + CupertinoApp entry.
- `lib/core/routes.dart`: Centralized named routes (`/login`, `/app`).
- `lib/core/theme`: Colors, providers, extensions.
- `lib/features/<feature>/`: Feature slices with `pages/`, `widgets/`, `controllers/`, etc.
- `lib/core/widgets`: Shared scaffolds (page/tab), dialogs, and helpers.

## Daily Commands
- `flutter pub get` to sync dependencies.
- `flutter analyze` before committing.
- `flutter test` for automated coverage; add targeted widget/unit tests when editing functional code.
- `flutter format lib/` if formatter drift appears.

## Dialogs and Navigation
- When showing dialogs use the builder `BuildContext` to close the dialog; use the outer context for navigation.
- Inside tab scaffolds, call `Navigator.of(context, rootNavigator: true)` for cross-tab navigation (e.g., logout).
- Avoid `isDestructiveAction` unless the action permanently deletes or damages data.

## Theming Notes
- Primary brand color: `#A90F2E`.
- Use `ref.colors` or `context.colors` helpers instead of hard-coded values.
- Keep dark/light parity; adjust both palettes when adding colors.

## Testing Expectations
- Favor widget tests for UI changes and Riverpod unit tests for providers.
- Verify dialogs, navigation, and theme toggles remain stable after modifications.

## Common Pitfalls
- Forgetting `const` constructors triggers lints (`prefer_const_constructors`).
- Using bare `print` statements violates `avoid_print`; prefer logging utilities.
- Intermixing Material widgets causes UI regressions and inconsistent styles.
