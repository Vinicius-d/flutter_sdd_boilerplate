---
id: 2026-12-08-home-status-exibir-estado-api
title: Exibir o estado da API na Home
slug: home-status-exibir-estado-api
strategy: sdd
domain: home
capability: status
objective: exibir-estado-api
status: validated
summary: Spec de exemplo do boilerplate — a Home mostra situação e versão da API, com carregamento, erro traduzido e nova tentativa.
owners:
  - maintainer do boilerplate
reviewers:
  - maintainer do boilerplate
aliases:
  - spec de exemplo
  - feature de referência
  - status da API
code_paths:
  - lib/home/
  - lib/core/api/
  - lib/core/commons/
  - lib/core/routes/
  - lib/i18n/
  - contracts/backend-openapi.json
related_specs: []
supersedes: []
branch: null
constitution_version: 1.0.0
created_at: 2026-12-08
updated_at: 2026-12-08
---

# Exibir o estado da API na Home

> **Spec de exemplo.** Demonstra o ciclo SDD completo sobre a feature de
> referência `lib/home/`. As aprovações são ilustrativas (ver
> [catálogo](../README.md#exemplo)); apague ou abandone esta spec ao adotar o
> boilerplate.

## Resumo

A Home consulta o estado público da API e mostra a situação e a versão do
backend. Enquanto carrega, mostra um indicador; quando falha, mostra uma
mensagem traduzida e permite tentar de novo.

## Problema

Um app recém-criado não tem nenhum fluxo que exercite, de ponta a ponta, as
camadas da arquitetura (client gerado, repositório, use case, Bloc e página).
Sem esse fluxo, cada feature nova reinventa o padrão e os gates não têm um caso
real para validar.

## Objetivos

- Exibir na Home a situação e a versão retornadas pela API.
- Tratar carregamento e falhas sem expor detalhes técnicos ao usuário.
- Servir de referência para o scaffold e para novas features.

## Fora de escopo

- Autenticação e envio de token (a operação é pública).
- Cache offline do último estado.
- Atualização automática periódica.

## Plataformas e caminhos afetados

- Android e iOS (código Dart compartilhado); flavors `dev` e `prod`.
- `lib/home/`, `lib/core/api/`, `lib/core/commons/`, `lib/core/routes/`,
  `lib/i18n/` e `contracts/backend-openapi.json`.

## Atores

- **Usuário do app:** abre o app e vê se o serviço está disponível.
- **Pessoa desenvolvedora:** usa a feature como modelo de implementação.

## Histórias de usuário

### US-001 — Ver o estado da API (P1)

Como usuário, quero ver na Home a situação e a versão da API para saber se o
serviço está disponível.

**Teste independente:** com a API respondendo, abrir o app mostra situação e
versão sem depender de outras histórias.

**Critérios de aceitação:**

1. **Dado** que a API responde `200` com `status` e `version`, **quando** a Home
   abre, **então** o app mostra "Situação: <status>" e "Versão: <version>".
2. **Dado** que a resposta ainda não chegou, **quando** a Home abre, **então** o
   app mostra um indicador de progresso.

### US-002 — Recuperar de uma falha (P1)

Como usuário, quero entender que algo falhou e tentar de novo, sem ver mensagens
técnicas.

**Teste independente:** com a API indisponível, a Home mostra a mensagem de
falha e o botão "Tentar novamente" repete a consulta.

**Critérios de aceitação:**

1. **Dado** que não há conexão, **quando** a consulta falha, **então** o app
   mostra a mensagem de conexão do i18n e nenhum texto técnico.
2. **Dado** que a API responde com erro, **quando** a consulta falha, **então**
   o app mostra a mensagem genérica do i18n.
3. **Dado** a tela de falha, **quando** o usuário toca em "Tentar novamente",
   **então** o app repete a consulta.

## Requisitos funcionais

- **FR-001:** O app DEVE consultar `GET /api/status` ao abrir a Home e exibir a
  situação e a versão retornadas.
- **FR-002:** O app DEVE exibir um indicador de progresso enquanto a consulta
  não termina.
- **FR-003:** O app DEVE exibir a mensagem de conexão do i18n em falha de
  transporte e a mensagem genérica em resposta de erro da API, sem exibir a
  mensagem técnica da falha.
- **FR-004:** A tela de falha DEVE oferecer a ação "Tentar novamente", que
  repete a consulta.
- **FR-005:** A abertura da Home DEVE registrar o `screen_view` `home` pelo
  screen tracking automático, sem log manual na tela.

## Requisitos não funcionais

- **NFR-001:** A Home NÃO DEVE apresentar overflow nas escalas de fonte 1.0,
  1.3, 1.5, 2.0 e 3.0 em tela de 360x640, nos estados de sucesso e falha.
- **NFR-002:** Todos os textos DEVEM vir do Slang, em pt-BR, en-US e es-ES.
- **NFR-003:** A implementação DEVE passar no gate `architecture` (sem `sl()`
  fora dos composition roots e sem a página importar `data/` ou `core/api/`).

## Edge cases

- Sem conexão ou timeout: mensagem de conexão e nova tentativa.
- Resposta `5xx` ou `4xx`: mensagem genérica e nova tentativa.
- Fonte ampliada até 3.0: conteúdo rola em vez de estourar.
- Idioma do aparelho fora dos suportados: textos em pt-BR (idioma base).

## Hipóteses e dependências

- O backend expõe `GET /api/status` público, descrito no snapshot
  `contracts/backend-openapi.json`.
- O snapshot do boilerplate é um exemplo; o contrato real o substitui na adoção.

## Critérios mensuráveis de sucesso

- **SC-001:** Todos os FRs têm teste automatizado passando em
  `flutter test test/home test/core`.
- **SC-002:** `dart run scripts/quality/check.dart all` termina sem falhas.
