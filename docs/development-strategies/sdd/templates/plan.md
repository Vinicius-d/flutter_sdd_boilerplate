# Plano — <ID e título>

## Resumo técnico

<Abordagem e resultado em um parágrafo.>

## Contexto técnico

- **Flutter/Dart:** <versões reais de `flutter --version` e restrição do `pubspec.yaml`>
- **Plataformas:** <Android, iOS ou ambas; flavors `dev`/`prod` afetados>
- **Dependências:** <existentes ou novas com versão e justificativa>
- **Camadas:** <página/widgets, Bloc, use cases, repositório, data source, services, rotas, DI>
- **Persistência no aparelho:** <chaves de SharedPreferences/Secure Storage/arquivos ou não aplicável>
- **Contratos:** <API REST, push, deep links, Remote Config, eventos de Analytics ou não aplicável>
- **Testes:** <unitários, `bloc_test`, widget, escala de fonte; comandos>
- **Restrições:** <segurança, privacidade, compatibilidade, acessibilidade, i18n>

## Constitution Check — pré-design

| Princípio/gate                     | Resultado | Evidência ou exceção |
| ---------------------------------- | --------- | -------------------- |
| I. Intenção antes da implementação | PASS/FAIL | <evidência>          |

A seção deve conter ao menos um `PASS` e nenhum `FAIL`; exceções aprovadas são descritas na coluna de evidência.

## Pesquisa e decisões

- `research.md` — <resumo ou "não necessária">.

## Estrutura afetada

```text
<caminhos existentes e novos a partir da raiz>
```

## Design

### Componentes e responsabilidades

<Componente, entrada, saída, falhas (`Failure`) e limites, respeitando as camadas do CLAUDE.md.>

### Contratos e dados

<Payloads, entidades, chaves persistidas, compatibilidade com versões instaladas e com o backend.>

### Fluxo

<Sequência principal (evento → Bloc → use case → repositório) e caminhos de erro.>

## Mapeamento de requisitos

| Requisito | Abordagem | Evidência planejada  |
| --------- | --------- | -------------------- |
| FR-001    | <decisão> | <teste/demonstração> |

## Estratégia test-first

1. <teste falhando e razão esperada>;
2. <implementação mínima>;
3. <teste passando>;
4. <integração>;
5. <demonstração>;
6. <refatoração>.

## Gates

- <comandos de `scripts/quality/check.dart` aplicáveis e justificativa para os não aplicáveis>.

## Riscos, rollout e rollback

| Risco   | Mitigação   | Rollback/contingência                                   |
| ------- | ----------- | ------------------------------------------------------- |
| <risco> | <mitigação> | <Remote Config, versão corrigida, atualização obrigatória> |

## Constitution Check — pós-design

| Princípio/gate                     | Resultado | Evidência ou exceção |
| ---------------------------------- | --------- | -------------------- |
| I. Intenção antes da implementação | PASS/FAIL | <evidência>          |

A seção deve conter ao menos um `PASS` e nenhum `FAIL`; exceções aprovadas são descritas na coluna de evidência.

## Complexidade e desvios

| Necessidade   | Impacto | Alternativa mais simples rejeitada | Aprovação |
| ------------- | ------- | ---------------------------------- | --------- |
| Nenhum desvio | —       | —                                  | —         |
