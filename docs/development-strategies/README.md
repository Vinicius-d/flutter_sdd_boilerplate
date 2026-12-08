# Estratégias de desenvolvimento

Este diretório centraliza as estratégias de desenvolvimento do app, consumidas
por pessoas e agentes de IA. Estratégias descrevem como transformar uma intenção
em uma mudança validada; padrões técnicos e políticas reutilizáveis ficam em
[`../development-context/`](../development-context/README.md) e as regras de
código do app no [`CLAUDE.md`](../../CLAUDE.md).

## Estratégias disponíveis

| Estratégia                                     | Estado | Uso                                                      |
| ---------------------------------------------- | ------ | -------------------------------------------------------- |
| [Spec-Driven Development (SDD)](sdd/README.md) | Ativa  | Mudanças relevantes, ambíguas, transversais ou críticas. |

Outras estratégias poderão ser adicionadas sem alterar o contrato do SDD. Não
antecipe um fluxo ainda não documentado.

## Seleção por risco

Use o SDD obrigatoriamente quando a mudança afetar qualquer um destes itens:

- contrato com a API REST do backend (endpoints, payloads, códigos de erro) ou
  com outro serviço externo;
- autenticação, sessão, refresh token, biometria, login social, segurança ou
  privacidade (inclusive dados pessoais ou sensíveis em Analytics e relatórios
  de erro);
- dados persistidos no aparelho (SharedPreferences, Secure Storage, arquivos
  próprios) ou sua migração entre versões;
- push, notificações locais agendadas, deep links ou Remote Config;
- taxonomia de eventos do Analytics consumida por painéis;
- permissões do sistema, manifests, entitlements, flavors, assinatura, Gradle,
  Xcode, CI/CD, versão ou publicação nas lojas;
- mais de um módulo de `lib/` com responsabilidade transversal, ou mudança em
  `lib/core/` que altere o comportamento de vários módulos;
- comportamento crítico ou difícil de reverter depois de publicado (o app
  instalado não volta atrás com um rollback de servidor).

<!-- TODO(bootstrap): acrescente os riscos próprios do domínio do app (por
exemplo, dados de saúde, pagamentos ou conteúdo gerado por usuários) e remova o
que não se aplica. -->

Use o SDD preferencialmente quando houver ambiguidade relevante, múltiplos
stakeholders, alternativas arquiteturais ou impacto em mais de um componente.

O SDD é opcional para alteração pequena, local, reversível, restrita a um módulo
e com comportamento evidente — por exemplo, ajuste visual com teste de escala de
fonte, texto novo no i18n ou bugfix coberto por teste. Mesmo sem SDD, valem as
regras do [`CLAUDE.md`](../../CLAUDE.md), teste antes da correção quando viável e
os [gates](../development-context/quality/quality-gates.md). Quando nenhuma
estratégia documentada atender à mudança, confirme a abordagem com o usuário ou
use SDD como fallback seguro.

## Roteamento

1. Classifique tipo, risco, módulos de `lib/` e áreas afetadas.
2. Selecione uma estratégia documentada.
3. Leia a constituição e o guia da estratégia.
4. Carregue no [índice de contexto](../development-context/README.md) somente as
   referências aplicáveis.
5. Localize ou crie a spec no [catálogo central](../../specs/README.md), quando a
   estratégia exigir.
6. Valide com `scripts/quality/check.dart`, como descrito em
   [checks de qualidade](../development-context/quality/quality-gates.md).
