import 'package:flutter/foundation.dart';

/// Relatório de erros atrás de interface (Crashlytics, Sentry...). Nunca
/// envie tokens ou dados pessoais nas chaves e mensagens.
abstract class CrashReporter {
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  });
}

class DebugCrashReporter implements CrashReporter {
  const DebugCrashReporter();

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) async {
    final String kind = fatal ? 'crash:fatal' : 'crash';
    debugPrint('[$kind] $error\n$stack');
  }
}
