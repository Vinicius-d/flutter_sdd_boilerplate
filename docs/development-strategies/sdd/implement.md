# Fase: Implementação

## Propósito

Executar tarefas aprovadas em incrementos test-first, preservando
rastreabilidade e reconciliando descobertas sem substituir silenciosamente a
intenção.

## Entradas

- `spec.md` no estado `planned`;
- Gate 2 aprovado em `tasks.md`;
- constituição, clarificação, pesquisa e plano vigentes;
- regras do [`CLAUDE.md`](../../../CLAUDE.md) e configurações reais revisadas;
- alterações preexistentes identificadas e preservadas.

## Saídas

- código, testes, i18n, documentação e contratos previstos;
- tarefas atualizadas com estado real;
- artefatos reconciliados quando houver descoberta;
- demonstrações incrementais;
- status `validating` somente após todas as tarefas de implementação
  concluídas.

## Início

1. Confirme que o Gate 2 continua válido e que não houve mudança de escopo.
2. Verifique Git e arquivos afetados sem descartar trabalho preexistente.
3. Selecione a próxima tarefa desbloqueada, respeitando dependências e
   conflitos.
4. Promova a spec para `implementing` quando a primeira tarefa começar.

## Ciclo obrigatório por incremento

1. **Teste falhando:** escreva o teste do comportamento e execute-o
   (`flutter test <arquivo>`); confirme que falha pela razão esperada.
2. **Implementação mínima:** faça a menor alteração que atende ao teste e à
   spec.
3. **Teste passando:** execute primeiro o teste direcionado e corrija regressões
   relacionadas.
4. **Integração:** conecte rotas, Blocs, DI, i18n ou configuração necessários.
5. **Demonstração:** prove o critério de aceitação em um caminho observável.
6. **Refatoração:** melhore nomes, limites e duplicações mantendo testes verdes.
7. **Registro:** marque a tarefa concluída apenas quando seu resultado e
   dependências estiverem completos.

Não agrupe várias tarefas pendentes como concluídas por conveniência. `[P]`
autoriza paralelismo apenas quando arquivos, recursos e precondições não
conflitam.

## Protocolo de descoberta

Classifique cada descoberta antes de agir:

- **Técnica e compatível:** atualize pesquisa/plano/tarefas, implemente e
  registre a razão.
- **Comportamental ou de escopo:** pare o incremento, atualize primeiro
  `spec.md`, reconcilie clarificação e invalide gates afetados.
- **Violação constitucional:** bloqueie, simplifique a abordagem ou registre
  exceção com aprovação.
- **Risco operacional, segurança, dados ou publicação:** interrompa a ação de
  risco e obtenha autorização explícita com mitigação/rollback.
- **Fora de escopo:** registre como follow-up sem expandir silenciosamente a
  mudança.

Depois de qualquer atualização upstream, percorra spec → clarificação →
pesquisa → plano → tarefas e reconcilie tudo que depende dela.

## Regras de execução

- Leia arquivos antes de editá-los e use os padrões do módulo tocado.
- Não altere contrato com a API, dados persistidos, segurança, assinatura ou
  publicação sem cobertura explícita na spec e no plano.
- Não altere módulo fora do escopo aprovado.
- Não gere build de release, não publique e não altere `version` sem pedido
  explícito.
- Atualize código gerado somente pelos comandos de geração (`dart run slang`,
  `dart run scripts/openapi/generate.dart`).
- Use os gates de `scripts/quality/check.dart`; valide incrementalmente — teste
  direcionado antes da suíte e dos gates amplos.
- Preserve UTF-8, acentuação e alterações fora do escopo.
- Registre limitações reais; não transforme comando não executado em evidência
  de sucesso.

## Gate de saída

Promova para `validating` somente quando:

- todas as tarefas de implementação e integração estão `[x]`;
- testes direcionados previstos passaram;
- demonstrações incrementais foram realizadas;
- spec, plano, tarefas, código e docs convergem;
- não há descoberta ou violação bloqueadora;
- `validation.md` está pronto para receber evidências finais.
