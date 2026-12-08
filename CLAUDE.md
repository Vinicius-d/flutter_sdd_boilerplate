# CLAUDE.md

@AGENTS.md

O `AGENTS.md` é o gateway canônico do fluxo (estratégia SDD, specs, quality
gates, commits e PRs). Este arquivo mantém as regras de código do app, válidas
para qualquer agente.

## Contexto do Projeto

<!-- TODO(bootstrap): descreva o app (público, propósito, funcionalidades
principais e tom da experiência) para orientar decisões de produto e de UI. -->

O projeto utiliza:

- Flutter (`material_ui`)
- BLoC (`flutter_bloc`) para estado
- go_router para navegação
- get_it para injeção de dependências
- Dio + client gerado do contrato OpenAPI (Retrofit) para a API REST
- Clean Architecture por módulo (data / domain / presentation)
- Slang para i18n
- Analytics, relatório de erros e Remote Config atrás de interfaces
  (Firebase opcional, ver `docs/development-context/integrations/firebase.md`)

Não usar GetX (pacote `get`, Rx/`Obx`, `Get.*`); o gate `architecture` bloqueia
o import.

---

# Regras Gerais

Você é um desenvolvedor Flutter sênior especializado em arquitetura escalável, clean code e experiência mobile moderna.

Sempre siga estas diretrizes:

- código limpo e desacoplado
- responsabilidade única
- evitar duplicação
- priorizar legibilidade
- foco em performance
- widgets reutilizáveis
- arquitetura modular
- componentes escaláveis
- seguir convenções do Flutter/Dart

Nunca:

- colocar regra de negócio dentro da UI
- acessar API diretamente na View
- criar widgets gigantes
- misturar responsabilidades
- usar `setState` desnecessariamente
- criar código sem tipagem forte

Evitar utilizar o service locator fora dos composition roots:

```dart
sl<MeuService>() // em páginas, widgets, Blocs, repositórios ou use cases
```

`sl()` só deve aparecer em `lib/core/di/service_locator.dart` (registro),
`lib/core/routes/app_router.dart` (criação dos Blocs nas rotas) e
`lib/bootstrap.dart` (inicialização). O gate `architecture` verifica.

Preferir sempre:

- injeção de dependência via construtor
- registros organizados no `service_locator.dart`
- Blocs criados no `BlocProvider` da rota, recebendo as dependências por construtor
- dependências explícitas
- baixo acoplamento
- maior testabilidade

---

## Regra Obrigatória

Evitar:

- strings hardcoded na UI
- textos fixos dentro de widgets
- mensagens inline diretamente no código

Todos os textos devem utilizar:

- sistema de tradução do projeto
- Slang
- arquivos centralizados de localização (`lib/i18n/<namespace>_pt_BR.i18n.csv`)

Mensagens de erro para o usuário vêm do i18n (`Failure.localized`), nunca da
resposta bruta da API.

---

## Regra Obrigatória: Fonte Dinâmica (Acessibilidade)

O app respeita o tamanho de fonte configurado no sistema (acessibilidade). Toda tela e componente novo (ou alterado) deve funcionar sem overflow e sem cortar texto em qualquer escala de fonte. Não limitar nem travar o `textScaler`.

Princípio: **na escala padrão (1.0) o layout fica idêntico ao design; com fonte ampliada ele cresce/quebra linha em vez de estourar.**

### Nunca

- `height` fixo em containers que envolvem texto (botões, cards, campos, chips)
- `Row` com textos sem `Flexible`/`Expanded` (estoura com fonte grande)
- `itemExtent`, alturas de lista ou de wheel fixas quando o item contém texto
- `RichText`/`Text.rich`/`TextPainter` sem repassar o `textScaler`
- forçar `TextScaler.noScaling` ou `textScaleFactor: 1`
- `FittedBox` para "encolher" texto (anula a acessibilidade) — usar só em casos pontuais como ícones/números decorativos

### Sempre

- Altura mínima em vez de fixa: `constraints: const BoxConstraints(minHeight: 54)` + `padding` vertical (ver `PrimaryButton`)
- Texto dentro de `Row`: envolver em `Flexible`/`Expanded`; em cadeias aninhadas (Row > Column > Row), o `Flexible` precisa existir em todos os níveis
- Grupos de ações/chips/metadados lado a lado: `Wrap` (com `alignment`/`runSpacing`) em vez de `Row` — em uma linha o resultado é igual ao da `Row`
- Item com `MainAxisSize.max` dentro de `Wrap`: envolver em `IntrinsicWidth` para manter a largura natural
- `Column` dentro de container com `minHeight`: `mainAxisSize: MainAxisSize.min`
- Conteúdo de telas/diálogos/bottom sheets que pode crescer: `SingleChildScrollView` (ou `LayoutBuilder` + `ConstrainedBox(minHeight: constraints.maxHeight)` para manter o layout centralizado na escala 1.0, como no `ErrorView`)
- Alturas que precisam ser numéricas (grid com `mainAxisExtent`, lista horizontal, `Tab.height`, carrossel, `SliverAppBar`): medir o texto com `TextMetricsExtension` (`lib/core/utils/extensions/text_metrics_extension.dart`), nunca estimar altura de linha (`scale(16) * 1.3`, `46 - 16 + scale(16)`)

```dart
// Medida de design + crescimento real da linha (0 em 1.0)
final double tabHeight = 46 + context.textHeightGrowth(labelStyle);

// Altura de N linhas de texto (ex.: título de card com maxLines: 2)
final double cardHeight = 162 + 8 + context.textLinesHeight(titleStyle, lines: 2);
```

- Itens de wheel/picker (`itemExtent`): escalar pelo fator do texto do item, nunca chamar `scale()` em medidas em pixel (`scale(20)`) — o Android 14+ escala fontes grandes de forma não linear

```dart
final double scaleFactor =
    MediaQuery.textScalerOf(context).scale(fontSize) / fontSize;

ListWheelScrollView(itemExtent: 20 * scaleFactor, ...);
```

- Elementos que crescem com a fonte e ficam fixos na tela (header pinned, app bar, barra inferior): limitar a uma fração da altura da tela, para não cobrir o conteúdo
- `Flexible` só divide espaço: nunca usar `Flexible` e `Expanded` irmãos na mesma `Column` para "deixar o header crescer", porque o `Expanded` passa a receber só a sua fração (metade, com flex 1) da altura livre, mesmo que o header use menos. Limitar o header com `ConstrainedBox(maxHeight: ...)` + scroll

- `RichText`/`TextPainter`: `textScaler: MediaQuery.textScalerOf(context)`
- `DropdownButtonFormField` em linha estreita: `isExpanded: true` quando a fonte estiver ampliada
- `maxLines` + `TextOverflow.ellipsis` apenas onde truncar é aceitável (ex.: títulos de card), nunca em conteúdo essencial

### Testes

Toda tela/componente novo deve ter teste de escala de fonte usando `test/helpers/text_scale_test_helper.dart`:

```dart
testWidgetsAtTextScales('MeuWidget não estoura', (WidgetTester tester, double scale) async {
  await tester.pumpApp(...); // test/helpers/pump_app.dart
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
});
```

O helper roda nas escalas `1.0, 1.3, 1.5, 2.0, 3.0` em tela pequena (360x640); qualquer `RenderFlex overflowed` falha o teste. Os testes ficam em `test/<modulo>/presentation/...` com sufixo `_text_scale_test.dart`.

# Arquitetura do Projeto

Clean Architecture por módulo (feature-first), com BLoC na apresentação. O
módulo `lib/home/` é a referência completa (data source com client gerado →
repositório → use case → Bloc → página, com testes em todas as camadas). Para
criar uma feature nova no mesmo padrão:

```bash
dart run scripts/scaffold/feature.dart <nome_em_snake_case>
```

Separação obrigatória:

### Page / Widget (`presentation/`)

Responsável apenas por UI. Lê o estado com `BlocBuilder`/`BlocListener`/
`BlocSelector` e dispara eventos com `context.read<MeuBloc>().add(...)`. Não
importa `data/` nem `core/api/` (gate `architecture`).

### Bloc (`presentation/<tela>/bloc/`)

Responsável por:

- estado da tela
- regras da tela
- comunicação com use cases

Padrão do projeto: `Bloc` com eventos (trio `*_bloc.dart`, `*_event.dart`,
`*_state.dart`), estados imutáveis com `Equatable`. Não criar Cubits novos sem
necessidade.

### Use case (`domain/usecases/`)

Uma ação de negócio por classe, estendendo as bases de
`lib/domain/usecases/usecases.dart` e retornando `Either<Failure, T>` (`dartz`)
— use os typedefs de `lib/core/utils/type_def.dart`. Failures em `lib/core/errors/`.

### Repository

- contrato em `domain/repo/`
- implementação em `data/repo/` (`*_repo_impl.dart`), convertendo exceções em `Failure`

### Data source (`data/data_source/`)

Acesso à API REST e a dados locais (SharedPreferences, Secure Storage).

Endpoints usam o client gerado do contrato OpenAPI (`lib/core/api/generated/`,
recebido por construtor), chamado dentro de `guardApiCall`, com a conversão
DTO → entidade no próprio data source. Não edite o código gerado; veja
`docs/development-context/contracts/backend-api-contract.md`.

### Entity (`domain/entity/`)

Objetos tipados da aplicação, em Dart puro: o domínio não importa Flutter, Dio,
Bloc nem os models gerados (gate `architecture`).

### Service (`lib/core/services/`)

Integrações externas e transversais, sempre atrás de interface: analytics,
relatório de erros, Remote Config, push, sessão, armazenamento seguro.

### Navegação

- rotas em `lib/core/routes/app_routes.dart` e `app_router.dart` (go_router)
- argumentos tipados em `lib/core/routes/route_args/`
- screen tracking automático via `AppRouteObserver` (não logar `screen_view` manualmente)
- eventos de analytics em `lowercase_snake_case` (padrão GA4)

---

# Estrutura de Pastas

```txt
lib/
├── main_dev.dart / main_prod.dart   # entrypoints por flavor
├── bootstrap.dart                   # inicialização comum
├── app.dart                         # MaterialApp.router, tema, i18n
├── core/
│   ├── api/           # factory do client, guardApiCall, interceptors, generated/
│   ├── commons/       # widgets e helpers compartilhados
│   ├── config/        # ambientes (Environment, Flavor)
│   ├── di/            # service_locator.dart (get_it)
│   ├── errors/        # Failures e exceções
│   ├── routes/        # go_router, rotas, observer e route_args
│   ├── services/      # analytics, crash, remote config...
│   ├── themes/        # design system
│   └── utils/         # utilitários e extensões
├── domain/            # bases de use case
├── generated/         # strings.g.dart (slang) — não versionado, não editar
├── i18n/              # *.i18n.csv
│
├── home/              # feature de referência
│   ├── data/
│   │   ├── data_source/
│   │   └── repo/
│   ├── domain/
│   │   ├── entity/
│   │   ├── repo/
│   │   └── usecases/
│   └── presentation/
│       └── <tela>/
│           ├── bloc/
│           ├── widgets/
│           └── <tela>_page.dart
```

Os testes ficam em `test/`, espelhando `lib/`. Usar `mocktail` para mocks,
`bloc_test` para Blocs, `test/helpers/pump_app.dart` para widgets e
`test/helpers/fake_http_adapter.dart` para exercitar o client gerado sem rede.

---

# Ambientes e Comandos

- Rodar sempre com flavor: `flutter run --flavor dev -t lib/main_dev.dart`
  (produção: `--flavor prod -t lib/main_prod.dart`; outra URL de API:
  `--dart-define=API_BASE_URL=...`)
- Depois de `flutter pub get`: `dart run scripts/setup.dart`
- Traduções: editar `lib/i18n/*.i18n.csv` e rodar `dart run slang`
- Versão: `pubspec.yaml` (`X.Y.Z+build`); registrar mudanças no `CHANGELOG.md`
