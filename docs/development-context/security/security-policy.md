# Segredos, dados sensíveis e dependências

Política de segurança do app. A matriz de gates está em
[checks de qualidade](../quality/quality-gates.md).

## Segredos e credenciais

- Não leia para copiar, não versione e não exponha em respostas, logs, fixtures
  ou documentação: `.env`, `android/key.properties`, keystores (`*.jks`,
  `*.keystore`), certificados e perfis de assinatura iOS, chaves de API privadas
  e dumps. `.env.example` é o único arquivo de ambiente versionado.
- O `.claude/settings.json` nega a leitura desses arquivos pelo Claude Code. A
  regra vale para qualquer agente, com ou sem essa configuração.
- **O `.env` é empacotado no app** (asset declarado no `pubspec.yaml` e lido
  pelo `flutter_dotenv`). Tudo o que estiver nele pode ser extraído do APK/IPA.
  Ele só pode conter valores públicos (como `APP_VERSION`); nunca coloque
  segredo de servidor, token de integração ou credencial nele. O mesmo vale para
  `--dart-define`.
- Os arquivos de configuração do Firebase (`google-services.json`,
  `GoogleService-Info.plist`, `firebase_options*.dart`) são configuração de
  cliente e não substituem regras de segurança no Firebase/backend. Não os
  altere sem spec ou pedido explícito, porque mudam o projeto Firebase de cada
  flavor.
- Exemplos e testes usam valores inequivocamente falsos (`token-falso`). Não
  copie o formato completo de um token real.
- Um segredo real encontrado no repositório deve ser revogado ou rotacionado,
  removido do estado atual e tratado no histórico Git separadamente.

## Dados sensíveis

<!-- TODO(bootstrap): liste as categorias de dados sensíveis do app (por
exemplo: saúde, financeiro, localização). -->

- Não envie dados sensíveis nem identificadores pessoais (e-mail, nome,
  telefone) como parâmetros de eventos do Analytics, chaves do relatório de
  erros ou mensagens de log. Eventos seguem `lowercase_snake_case` (GA4) e
  carregam categorias, não conteúdo.
- Tokens de acesso e refresh ficam no Secure Storage, nunca no
  SharedPreferences, em logs ou em relatórios de erro.
- Mensagens de erro exibidas ao usuário vêm do i18n e não vazam a resposta bruta
  da API (`Failure.localized`, em `lib/core/commons/failure_message.dart`).

## Dependências

- Avalie a necessidade antes de adicionar um pacote: manutenção, licença,
  plataformas suportadas, código nativo e permissões que ele exige.
- Registre no `pubspec.yaml` a razão de restrições incomuns e remova-as quando
  a causa deixar de existir.
- O `pubspec.lock` é versionado: o CI usa as mesmas versões da máquina de
  desenvolvimento e uma auditoria de dependências é reproduzível.
- `flutter pub outdated` é informativo. Atualizações de dependências com código
  nativo exigem o gate de build local.
