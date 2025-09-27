# Guia de Uso de Temas no Donaduzzi Corrige

## Regra Principal: SEMPRE use ConsumerWidget para widgets que dependem do tema

### ❌ ERRADO - StatelessWidget com tema
```dart
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // PROBLEMA: Não reagirá a mudanças de tema!
    final colors = context.colors; // ❌ NÃO FUNCIONA

    return Container(
      color: colors.background,
      child: Text('Hello', style: TextStyle(color: colors.text)),
    );
  }
}
```

### ❌ ERRADO - StatelessWidget recebendo cores como parâmetro
```dart
class MyWidget extends StatelessWidget {
  final AppColorsBase colors;

  const MyWidget({required this.colors});

  @override
  Widget build(BuildContext context) {
    // PROBLEMA: As cores foram capturadas no momento da criação
    // e não serão atualizadas quando o tema mudar!
    return Container(color: colors.background);
  }
}
```

### ✅ CORRETO - ConsumerWidget
```dart
class MyWidget extends ConsumerWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ CORRETO: Reagirá automaticamente a mudanças de tema
    final colors = ref.colors;

    return Container(
      color: colors.background,
      child: Text('Hello', style: TextStyle(color: colors.text)),
    );
  }
}
```

## Como acessar o tema corretamente

### 1. Em ConsumerWidget (PREFERIDO)
```dart
class MyPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;        // Paleta de cores
    final isDark = ref.isDark;         // Verifica se é modo escuro
    final brightness = ref.brightness; // Brightness atual

    // Use colors em todo o widget
    return Container(color: colors.background);
  }
}
```

### 2. Em ConsumerStatefulWidget (para widgets com estado)
```dart
class MyStatefulWidget extends ConsumerStatefulWidget {
  @override
  ConsumerState<MyStatefulWidget> createState() => _MyStatefulWidgetState();
}

class _MyStatefulWidgetState extends ConsumerState<MyStatefulWidget> {
  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;

    return Container(color: colors.background);
  }
}
```

## Cores disponíveis

A paleta `AppColorsBase` contém:
- `primary` - Cor primária do app
- `background` - Cor de fundo
- `surface` - Cor de superfícies elevadas
- `text` - Cor de texto principal
- `muted` - Cor de texto secundário/desabilitado
- `border` - Cor de bordas
- `error` - Cor de erro
- `success` - Cor de sucesso
- `warning` - Cor de aviso
- `callToAction` - Cor de botões de ação

## Widgets que já estão corretos

Todos os widgets do projeto agora usam `ConsumerWidget` quando dependem do tema:
- ✅ `AppPageScaffold` - Scaffold padrão com navegação
- ✅ `AppTabScaffold` - Scaffold com tabs
- ✅ `AjustesPage` - Página de ajustes
- ✅ `_SectionHeader` - Cabeçalho de seção
- ✅ `_SettingItem` - Item de configuração
- ✅ `_LogoutButton` - Botão de logout
- ✅ `_PlaceholderPage` - Página placeholder
- ✅ `MainShell` - Shell principal
- ✅ `_PillField` - Campo de formulário
- ✅ `LoginPage` - Página de login

## Checklist ao criar novos widgets

Antes de criar um novo widget, pergunte-se:

1. **Este widget usa cores do tema?**
   - ✅ SIM → Use `ConsumerWidget`
   - ❌ NÃO → Pode usar `StatelessWidget`

2. **Este widget exibe texto com estilo?**
   - ✅ SIM → Use `ConsumerWidget` (texto usa `colors.text`)
   - ❌ NÃO → Pode usar `StatelessWidget`

3. **Este widget tem background colorido?**
   - ✅ SIM → Use `ConsumerWidget` (usa `colors.background/surface`)
   - ❌ NÃO → Pode usar `StatelessWidget`

4. **Este widget tem ícones coloridos?**
   - ✅ SIM → Use `ConsumerWidget` (usa `colors.primary/muted`)
   - ❌ NÃO → Pode usar `StatelessWidget`

**Se respondeu SIM a qualquer pergunta acima, use `ConsumerWidget`!**

## Como verificar se há problemas

Execute este comando para encontrar possíveis problemas:
```bash
cd mobile
grep -r "extends StatelessWidget" lib/ --include="*.dart"
```

Depois, verifique cada arquivo manualmente para garantir que:
1. Se o widget usa cores/tema → deve ser `ConsumerWidget`
2. Se o widget NÃO usa cores/tema → pode continuar `StatelessWidget`

## Exemplo completo de migração

**Antes (❌ ERRADO):**
```dart
class MyCard extends StatelessWidget {
  final String title;
  final AppColorsBase colors;

  const MyCard({required this.title, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: colors.surface,
      child: Text(title, style: TextStyle(color: colors.text)),
    );
  }
}

// Uso
MyCard(title: 'Hello', colors: ref.colors) // ❌ Não atualizará!
```

**Depois (✅ CORRETO):**
```dart
class MyCard extends ConsumerWidget {
  final String title;

  const MyCard({required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return Container(
      color: colors.surface,
      child: Text(title, style: TextStyle(color: colors.text)),
    );
  }
}

// Uso
MyCard(title: 'Hello') // ✅ Atualizará automaticamente!
```

## Resumo

- **SEMPRE use `ConsumerWidget`** para widgets que dependem do tema
- **NUNCA passe cores como parâmetro** - sempre obtenha via `ref.colors`
- **O tema atualizará automaticamente** em todos os widgets que usam `ref.colors`
- **Teste sempre** mudando o tema em Ajustes para verificar que tudo atualiza
