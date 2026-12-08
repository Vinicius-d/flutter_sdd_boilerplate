# Checklist de especificação — <ID e título>

Salvar como `checklists/specification.md` dentro do diretório da spec.

- **Spec:** `../spec.md`
- **Revisor:** <pessoa ou função>
- **Data:** `AAAA-MM-DD`

## Metadata e descoberta

- [ ] Nome segue `YYYY-MM-DD-<domínio>-<capacidade>-<objetivo>`.
- [ ] ID, slug, domínio, capacidade e objetivo convergem com o diretório.
- [ ] O prefixo é a data real de criação, igual a `created_at` e imutável.
- [ ] Título, aliases, resumo e status constam no frontmatter de `spec.md`.
- [ ] Owners, versão constitucional e datas estão definidos.
- [ ] Specs relacionadas, substituições, branch, plataformas e caminhos de código foram considerados.

## Qualidade da intenção

- [ ] Problema, objetivos e fora de escopo são explícitos.
- [ ] Atores e histórias P1 são identificáveis.
- [ ] Cada história possui teste independente e critérios observáveis.
- [ ] A spec evita detalhes de implementação não obrigatórios.
- [ ] Não há placeholders, linguagem vaga ou requisitos duplicados.

## Requisitos e sucesso

- [ ] Requisitos funcionais possuem IDs únicos e obrigação verificável.
- [ ] Requisitos não funcionais são mensuráveis ou justificam sua forma de evidência.
- [ ] Acessibilidade de fonte dinâmica e i18n foram consideradas quando houver UI.
- [ ] Compatibilidade com versões instaladas, backend e dados no aparelho foi considerada.
- [ ] Edge cases, hipóteses, dependências e riscos relevantes estão registrados.
- [ ] Critérios de sucesso são independentes da solução técnica.
- [ ] Questões críticas para clarificação estão identificadas.

## Resultado

- **Status:** pendente | aprovado | rejeitado
- **Pendências/justificativas:** <nenhuma ou lista objetiva>
