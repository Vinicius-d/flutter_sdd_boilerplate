## Problema e resultado

<!-- Descreva o problema concreto e o comportamento após a alteração. -->

## Vínculo, spec e pendências

<!-- Card/issue (ex.: PROJ-123). Spec SDD, quando houver: specs/<id>/.
Se o merge desta PR for a aprovação do Gate 3, declare aqui o veredito e os
riscos aceitos (docs/development-strategies/sdd/validate.md). Entrega parcial:
liste critérios pendentes, responsável e evidência necessária. -->

## Validação

<!-- Registre os comandos executados e o resultado real; limitações materiais
separadas das falhas de baseline. -->

- [ ] `dart run scripts/quality/check.dart all` (o `pr-gate` executa o mesmo)
- [ ] Testes novos ou atualizados para o comportamento alterado
- [ ] Telas/componentes: teste `_text_scale_test.dart` e textos via slang
- [ ] Contrato da API: snapshot atualizado só por `scripts/openapi/sync.dart`
- [ ] Gradle, flavors ou plugins nativos: `check.dart build` local; Xcode/iOS: build iOS local
- [ ] `CHANGELOG.md` atualizado

<!-- Remova instruções antes de publicar. Criar ou atribuir uma PR não
autoriza merge; o merge não substitui os gates da spec. -->
