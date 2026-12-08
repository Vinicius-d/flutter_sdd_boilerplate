---
description: Criar uma feature nova no padrão do projeto (scaffold + registro)
argument-hint: <nome_em_snake_case>
---

Crie a feature `$ARGUMENTS` no padrão do projeto.

1. Classifique o risco no roteador (`docs/development-strategies/README.md`).
   Se exigir SDD e não houver spec aprovada (Gate 2), pare e sugira
   `/sdd-specify`.
2. Rode `dart run scripts/scaffold/feature.dart $ARGUMENTS`.
3. Siga os próximos passos impressos pelo scaffold: data source com o client
   gerado, registros no `service_locator.dart`, rota no `app_router.dart` e
   textos no CSV do i18n.
4. Escreva os testes do comportamento real antes de implementá-lo, mantendo o
   teste de escala de fonte da página.
5. Rode `flutter test test/$ARGUMENTS` e `dart run scripts/quality/check.dart all`.
