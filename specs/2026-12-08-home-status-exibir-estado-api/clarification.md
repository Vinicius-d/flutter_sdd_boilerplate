# Clarificação — 2026-12-08-home-status-exibir-estado-api

## Contexto

- **Spec:** `spec.md`
- **Status de entrada:** `specified`
- **Constituição:** `1.0.0`
- **Iniciada em:** `2026-12-08`

## Log de decisões

### CQ-001 — Mensagem exibida em falha

- **Data:** `2026-12-08`
- **Impacto:** alto
- **Pergunta:** a tela de falha mostra a mensagem da API ou um texto do i18n?
- **Decisão:** texto do i18n, distinguindo falha de conexão de erro da API.
- **Razão:** a política de segurança proíbe expor a resposta bruta da API, e a
  mensagem técnica não é traduzida.
- **Alternativas rejeitadas:** exibir `statusMessage` da resposta (vaza detalhe
  técnico e fica sem tradução).
- **Seções atualizadas em `spec.md`:** FR-003, US-002.

### CQ-002 — Cache do último estado

- **Data:** `2026-12-08`
- **Impacto:** médio
- **Pergunta:** a Home mostra o último estado conhecido quando está offline?
- **Decisão:** não; fica fora de escopo.
- **Razão:** cache introduz dados persistidos no aparelho e compatibilidade
  entre versões, desproporcional a uma feature de referência.
- **Alternativas rejeitadas:** SharedPreferences com o último estado.
- **Seções atualizadas em `spec.md`:** Fora de escopo.

## Hipóteses remanescentes

- Nenhuma crítica. O endpoint de exemplo é substituído pelo contrato real na
  adoção do boilerplate.

## Gate 1 — Clarificação aprovada

- **Status:** aprovado
- **Aprovador:** maintainer do boilerplate (aprovação ilustrativa da spec de exemplo)
- **Data:** `2026-12-08`
- **Artefatos aprovados:** `spec.md`, `clarification.md`
- **Referência:** specs/README.md, seção Exemplo (spec didática, sem aprovação real)
- **Observações:** nenhuma
