# Fase: Especificação

## Propósito

Transformar uma intenção em um contrato comportamental completo, pesquisável e
testável, sem antecipar decisões de implementação.

## Entradas

- pedido e objetivos das pessoas interessadas (card do board, issue ou conversa);
- [`constitution.md`](constitution.md) vigente;
- [catálogo de specs](../../../specs/README.md);
- regras do [`CLAUDE.md`](../../../CLAUDE.md) e contexto necessário para
  compreender domínio e restrições;
- specs relacionadas e contratos existentes (API REST, payloads de push, deep
  links, chaves persistidas, eventos de Analytics).

## Saídas

- diretório `specs/YYYY-MM-DD-<domínio>-<capacidade>-<objetivo>/`;
- `spec.md` baseado em [`templates/spec.md`](templates/spec.md);
- `checklists/specification.md` baseado em
  [`templates/specification-checklist.md`](templates/specification-checklist.md).

## Procedimento

1. Confirme que SDD é a estratégia adequada pelo [roteador](../README.md).
2. Consulte a constituição e registre sua versão no frontmatter.
3. Pesquise `specs/*/spec.md` por termos, aliases, domínio e caminhos para evitar
   duplicação.
4. Defina a data real de criação e um slug objetivo em kebab-case. Use
   `id: YYYY-MM-DD-<domínio>-<capacidade>-<objetivo>` igual ao nome do
   diretório; mantenha `slug` sem a data e `created_at` igual ao prefixo.
5. Defina problema, objetivos, fora de escopo, atores, dependências, plataformas
   (Android, iOS ou ambas) e caminhos afetados.
6. Escreva histórias priorizadas que possam ser demonstradas de modo
   independente.
7. Expresse critérios em termos observáveis, preferencialmente Dado/Quando/Então
   (o que o usuário vê, o que é gravado, o que é enviado à API).
8. Numere requisitos funcionais (`FR-001`), não funcionais (`NFR-001`) e
   critérios de sucesso (`SC-001`). IDs não mudam depois de referenciados; itens
   removidos são marcados como removidos ou substituídos.
9. Registre edge cases (offline, sessão expirada, permissão negada, fonte
   ampliada, idioma diferente do pt-BR, versão antiga do app), hipóteses e riscos
   sem escolher prematuramente ferramentas.
10. Execute a checklist. Corrija a spec até todos os itens estarem atendidos ou
    justificados.
11. Atualize o status para `specified` no frontmatter.

## Regras de qualidade

- Todos os escalares obrigatórios do frontmatter possuem valor; `branch` pode
  ser texto ou `null`.
- `code_paths` lista caminhos a partir da raiz, como `lib/home/` ou
  `lib/core/services/`.
- `superseded` exige ao menos uma entrada em `related_specs` e uma seção
  `## Substituição` com justificativa substantiva; `abandoned` exige
  `## Abandono`.
- Explique **o quê** e **por quê**; deixe o **como** para pesquisa e plano.
- Use linguagem verificável. Evite "adequado", "rápido", "seguro" ou "intuitivo"
  sem medida.
- Cada história P1 constitui um incremento útil e demonstrável.
- Requisitos declaram sujeito, obrigação e resultado observável.
- Restrições técnicas só pertencem à spec quando forem necessidade externa,
  compatibilidade ou política constitucional (por exemplo, acessibilidade de
  fonte dinâmica e i18n, que são obrigatórias no app).
- Decisões desconhecidas relevantes aparecem como questão de clarificação; não
  use placeholders silenciosos.
- `spec.md` continua compreensível sem ler código ou conversa de chat.

## Gate de saída

A fase termina em `specified` quando:

- metadata e nome do diretório convergem;
- a checklist de especificação está concluída, sem itens pendentes, e registra
  revisor, data ISO, status aprovado e pendências/justificativas;
- não há placeholders nem requisitos duplicados;
- histórias, requisitos e sucesso são testáveis;
- itens críticos de clarificação estão identificados.

A aprovação humana ocorre após a fase de Clarificação, não neste ponto.
