# Constituição SDD

**Versão:** 1.0.0

**Status:** Ratificada

**Ratificada em:** 2026-12-08

**Última emenda:** 2026-12-08

**Origem:** constituição do boilerplate Flutter SDD. Ao adotar o boilerplate,
revise princípios e gates com o maintainer e registre a ratificação do projeto
como emenda (ver [Governança](#governança)).

Esta constituição governa toda spec que declare `strategy: sdd`. Termos
**DEVE**, **NÃO DEVE**, **OBRIGATÓRIO**, **DEVERIA** e **PODE** expressam força
normativa. Em caso de conflito, esta constituição prevalece sobre guias e
templates da estratégia; configurações executáveis e contratos públicos
prevalecem quando representam a realidade do sistema, mas a divergência DEVE ser
reconciliada na spec.

## I. Intenção antes da implementação

- Mudanças governadas por SDD DEVEM seguir Constituição → Especificação →
  Clarificação → Plano → Tarefas → Implementação → Validação.
- A implementação NÃO DEVE começar antes das aprovações humanas de clarificação e
  de plano/tarefas.
- `spec.md` DEVE descrever comportamento, escopo, requisitos e sucesso sem
  depender da solução técnica, salvo quando uma restrição técnica fizer parte da
  necessidade.
- Descobertas que alterem intenção ou comportamento DEVEM atualizar primeiro
  `spec.md`; artefatos downstream e código DEVEM convergir depois.

**Razão:** impedir que decisões implícitas no código substituam o acordo humano.

## II. Uma fonte vigente, histórico no Git

- `spec.md` é a única fonte comportamental vigente de uma mudança.
- `clarification.md` DEVE preservar perguntas, respostas e aprovações, mas NÃO
  DEVE formar uma especificação concorrente.
- Plano, tarefas, validação e implementação DEVEM referenciar requisitos por IDs
  estáveis.
- Specs são documentos vivos; conteúdo obsoleto DEVE ser alterado ou removido,
  pois o Git preserva o histórico.
- Specs substituídas ou abandonadas DEVEM manter estado, justificativa e
  relacionamentos explícitos.

**Razão:** oferecer consulta inequívoca sem perder auditabilidade.

## III. Rastreabilidade demonstrável

- Todo requisito funcional DEVE estar ligado a uma ou mais tarefas e a evidências
  finais de validação.
- Critérios de aceitação DEVEM ser observáveis e testáveis de forma independente
  sempre que possível.
- Planos DEVEM registrar decisões, alternativas rejeitadas, riscos, contratos
  afetados e o Constitution Check.
- Tarefas DEVEM indicar requisito, caminho esperado, dependências e critério de
  conclusão.
- `validation.md` DEVE registrar comandos, resultados, limitações, demonstração e
  veredito; uma saída de comando sem relação com requisitos não basta.

**Razão:** permitir que revisão e validação provem convergência em vez de
inferi-la.

## IV. Implementação test-first e incremental

- Cada tarefa comportamental DEVE seguir: teste falhando → implementação mínima →
  teste passando → integração → demonstração → refatoração.
- Exceções à criação ou execução de teste automatizado DEVEM ser justificadas
  antes da implementação e compensadas por uma evidência adequada ao risco.
- Mudanças DEVEM ser divididas em incrementos pequenos, revisáveis e reversíveis.
- Contratos existentes — API REST do backend, payloads de push e comandos
  remotos, deep links, chaves de dados persistidos no aparelho e eventos de
  Analytics — DEVEM ser preservados ou alterados explicitamente na spec e no
  plano de compatibilidade, considerando versões antigas do app ainda instaladas.
- Blocs, use cases, repositórios e services NÃO DEVEM acumular responsabilidades
  transversais apenas para evitar uma separação incremental; a separação de
  camadas do [`CLAUDE.md`](../../../CLAUDE.md) DEVE ser respeitada.

**Razão:** reduzir regressões e manter a arquitetura evolutiva.

## V. Qualidade, segurança e dados proporcionais ao risco

- A seleção de gates DEVE considerar contratos, autenticação, privacidade, dados
  no aparelho, integrações, plataformas (Android/iOS), publicação e
  reversibilidade.
- Regras de segurança e negócio DEVEM falhar de forma segura e permanecer
  explícitas em código e testes.
- Mudanças em dados persistidos no aparelho DEVEM declarar a compatibilidade com
  o estado gravado por versões anteriores (leitura, migração ou descarte seguro).
- Build de release, publicação nas lojas, alteração de `version`, tags e envio
  de push em produção NÃO DEVEM ser executados sem solicitação explícita do
  usuário.
- Código gerado (`lib/generated/`, `lib/core/api/generated/` e `*.g.dart`) DEVE
  ser atualizado somente pelos comandos de geração (`dart run slang`,
  `dart run scripts/openapi/generate.dart`); checks DEVEM permanecer somente
  leitura sobre arquivos versionados.
- Implementações DEVEM usar somente ambientes de desenvolvimento, fixtures e os
  quality gates oficiais de `scripts/quality/check.dart`.

**Razão:** calibrar evidência ao impacto sem expor dados ou ambientes indevidos.

## VI. Neutralidade e contexto sob demanda

- A estratégia DEVE funcionar independentemente do provedor ou agente de IA.
- Gateways e adaptadores específicos DEVEM apenas rotear para fontes canônicas,
  sem copiar a metodologia.
- Contexto técnico reutilizável DEVE permanecer em
  [`../../development-context/`](../../development-context/README.md), classificado
  por responsabilidade e fora da estratégia.
- Pessoas e agentes DEVEM carregar somente os contextos aplicáveis à mudança e
  verificar configurações reais antes de confiar em exemplos documentais.
- `.claude/worktrees/` NÃO DEVE ser tratado como catálogo ou fonte canônica desta
  estratégia.

**Razão:** evitar lock-in, duplicação e contaminação de contexto.

## VII. Clareza, preservação e operação segura

- Textos DEVEM usar UTF-8 e preservar acentuação correta em português.
- Alterações preexistentes e fora do escopo DEVEM ser preservadas.
- A spec DEVE declarar os caminhos afetados; um módulo fora do escopo aprovado
  NÃO DEVE ser alterado como efeito colateral.
- Números e políticas de negócio DEVEM receber nomes claros; validações cruzadas
  DEVEM permanecer na camada de domínio adequada.
- Operações destrutivas, produção, dados, segurança, assinatura ou publicação
  DEVEM ser explicitamente autorizadas e possuir rollback ou mitigação
  documentada (para o app, em geral: Remote Config, versão corrigida ou
  atualização obrigatória).
- A conclusão DEVE comparar o resultado real com spec, constituição, tarefas e
  gates; sucesso de processo isolado não comprova sucesso da mudança.

**Razão:** tornar execução e revisão seguras, compreensíveis e reproduzíveis.

## Gates constitucionais

### Gate 1 — Clarificação aprovada

Antes do planejamento técnico:

- requisitos, fora de escopo, riscos e critérios de sucesso estão explícitos;
- ambiguidades críticas foram resolvidas ou aceitas como hipóteses;
- a checklist de especificação foi concluída;
- uma pessoa ou função autorizada aprovou `spec.md` e `clarification.md`.

### Gate 2 — Plano e tarefas aprovados

Antes da implementação:

- pesquisa e decisões técnicas estão registradas quando necessárias;
- Constitution Check está aprovado ou exceções estão justificadas;
- tarefas cobrem requisitos e seguem ordem test-first;
- estratégia de validação e gates aplicáveis estão definidos;
- uma pessoa ou função autorizada aprovou plano, tarefas e exceções.

### Gate 3 — Convergência validada

Antes do estado `validated`:

- implementação, spec e artefatos derivados convergem;
- tarefas e evidências cobrem os requisitos;
- testes e gates aplicáveis foram executados ou limitações estão explicitamente
  aceitas;
- links, catálogo, metadata e textos alterados foram revisados;
- não permanecem violações constitucionais sem decisão registrada.

## Governança

### Autoridade e emendas

1. Uma emenda DEVE explicar motivação, impacto, migração e artefatos afetados.
2. Uma pessoa ou função maintainer DEVE aprovar a emenda.
3. Templates, guias e o checker incompatíveis DEVEM ser atualizados na mesma
   mudança.
4. Specs em andamento DEVEM registrar se adotam a nova versão imediatamente ou
   preservam temporariamente a anterior com justificativa
   (seção `## Adoção constitucional`).
5. A versão vigente é a declarada neste arquivo; não mantenha cópias
   concorrentes.

### Versionamento semântico

- **MAJOR:** remove ou redefine princípio, gate ou garantia de compatibilidade.
- **MINOR:** adiciona princípio, gate ou obrigação normativa material.
- **PATCH:** esclarece redação sem mudar obrigações.

A versão DEVE aumentar junto com a emenda e `Última emenda` DEVE receber data
ISO.

### Verificação de conformidade

- Todo `plan.md` DEVE conter um Constitution Check antes e depois do design.
- Toda exceção DEVE aparecer em uma seção de complexidade ou desvios, com
  necessidade, impacto, alternativa mais simples rejeitada e aprovação.
- Revisores DEVEM bloquear promoção de estado quando artefatos obrigatórios ou
  gates não atendem à versão constitucional declarada.
- O checker estrutural (`scripts/sdd/check_specs.dart`) apoia essa verificação,
  mas NÃO substitui revisão semântica ou aprovação humana.
