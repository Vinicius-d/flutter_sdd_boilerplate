---
id: YYYY-MM-DD-<domínio>-<capacidade>-<objetivo>
title: <título objetivo>
slug: <domínio>-<capacidade>-<objetivo>
strategy: sdd
domain: <domínio>
capability: <capacidade>
objective: <objetivo>
status: draft
summary: <resultado e valor em uma frase>
owners:
  - <pessoa-ou-função>
reviewers: []
aliases:
  - <termo de descoberta, card ou branch>
code_paths:
  - lib/<módulo>/
related_specs: []
supersedes: []
branch: null
constitution_version: 1.0.0
created_at: YYYY-MM-DD
updated_at: YYYY-MM-DD
---

# <Título objetivo>

## Resumo

<Resultado e valor em um parágrafo.>

## Problema

<Situação atual, impacto e razão para agir.>

## Objetivos

- <Objetivo observável.>

## Fora de escopo

- <Limite explícito.>

## Plataformas e caminhos afetados

- <Android, iOS ou ambos; módulos de `lib/`, `android/`, `ios/` ou tooling.>

## Atores

- **<Ator>:** <responsabilidade ou necessidade>.

## Histórias de usuário

### US-001 — <História> (P1)

Como <ator>, quero <capacidade> para <benefício>.

**Teste independente:** <como demonstrar valor sem depender das demais histórias>.

**Critérios de aceitação:**

1. **Dado** <contexto>, **quando** <ação>, **então** <resultado observável>.

## Requisitos funcionais

- **FR-001:** O app DEVE <obrigação e resultado observável>.

## Requisitos não funcionais

- **NFR-001:** A mudança DEVE <restrição mensurável, por exemplo: sem overflow nas escalas 1.0 a 3.0; textos via slang>.

## Edge cases

- <Condição de limite e comportamento esperado: offline, sessão expirada, permissão negada, fonte ampliada, versão antiga instalada.>

## Hipóteses e dependências

- <Hipótese, dependência (backend, Firebase, outro serviço) ou risco conhecido.>

## Critérios mensuráveis de sucesso

- **SC-001:** <métrica ou evidência independente de implementação>.
