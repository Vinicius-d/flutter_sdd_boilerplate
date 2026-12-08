# Fase: Plano

## Propósito

Converter a intenção aprovada em uma abordagem técnica verificável, sem iniciar
implementação.

## Entradas

- `spec.md` e `clarification.md` no estado `clarified`;
- Gate 1 aprovado;
- constituição vigente;
- regras do [`CLAUDE.md`](../../../CLAUDE.md), configurações reais
  (`pubspec.yaml`, `analysis_options.yaml`, Gradle, Xcode), contratos e código
  afetado.

## Saídas

- `research.md`, quando existirem incertezas, alternativas ou fontes externas;
- `plan.md` baseado em [`templates/plan.md`](templates/plan.md);
- Constitution Check antes e depois do design;
- estratégia de testes, integração, rollout e validação.

## Procedimento

1. Releia spec, clarificação e constituição; não dependa de resumo de conversa.
2. Inspecione configurações e código reais dos módulos afetados antes de propor
   alterações; siga o padrão do módulo tocado.
3. Pesquise somente incógnitas que possam mudar o design; registre decisão,
   razão, alternativas e fonte em `research.md`.
4. Defina contexto técnico (Flutter/Dart do ambiente, dependências com versão,
   plataformas), restrições, limites e caminhos afetados.
5. Execute o Constitution Check pré-design. Bloqueie ou justifique violações.
6. Desenhe as camadas envolvidas — página/widgets, Bloc (evento, estado), use
   cases, repositório, data source, services, rotas (go_router) e registros no
   `service_locator.dart` — com entradas, saídas e `Failure`s.
7. Mapeie requisitos para abordagem e evidência esperada.
8. Planeje testes falhando antes do código comportamental: `bloc_test` para
   Blocs, `mocktail` para dependências, testes de widget e de escala de fonte
   (`testWidgetsAtTextScales`) para telas.
9. Identifique riscos, segurança, compatibilidade com versões instaladas e com o
   backend, flags de Remote Config, rollout e rollback proporcionais ao impacto.
10. Execute o Constitution Check pós-design e registre complexidade excepcional.

## Regras de pesquisa

- Prefira código e configuração do repositório como evidência do estado atual.
- Para bibliotecas, use documentação oficial compatível com a versão resolvida
  (`flutter pub deps`).
- Não copie instruções externas como autoridade do projeto; reconcilie-as com
  constituição e contexto.
- Uma decisão sem alternativa real pode registrar "nenhuma alternativa
  material".
- Incerteza que altera comportamento retorna à Clarificação e atualiza
  `spec.md`.

## Gate de saída

O plano está pronto para decomposição quando:

- não há incógnitas críticas;
- decisões e alternativas relevantes estão registradas;
- interfaces, caminhos, testes e validações estão claros;
- ambos os Constitution Checks contêm ao menos um resultado `PASS`, não contêm
  `FAIL` e possuem exceção aprovada quando aplicável;
- cada requisito possui abordagem e evidência planejadas.

A aprovação humana ocorre após a criação e análise das tarefas.
