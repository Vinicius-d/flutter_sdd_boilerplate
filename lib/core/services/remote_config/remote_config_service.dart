/// Flags remotas atrás de interface. Os valores padrão também são a
/// contingência quando o provedor não responde: o app instalado precisa
/// funcionar com eles.
abstract class RemoteConfigService {
  bool getBool(String key);

  String getString(String key);
}

/// Implementação local: devolve somente os padrões declarados.
class DefaultsRemoteConfigService implements RemoteConfigService {
  const DefaultsRemoteConfigService(this._defaults);

  final Map<String, Object> _defaults;

  @override
  bool getBool(String key) => _defaults[key] as bool? ?? false;

  @override
  String getString(String key) => _defaults[key] as String? ?? '';
}
