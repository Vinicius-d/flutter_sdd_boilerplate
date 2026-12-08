import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Escalas representativas de fonte do sistema usadas nos testes de
/// acessibilidade. São amostras para validação, não limites impostos à usuária.
const List<double> kAccessibilityTextScales = <double>[1.0, 1.3, 1.5, 2.0, 3.0];

/// Tela de celular pequeno (dp), onde problemas de layout aparecem primeiro.
const Size kSmallPhoneSize = Size(360, 640);

/// Escalonamento não linear como o do Android 14+: fontes até 12sp crescem
/// pelo fator cheio e as maiores crescem proporcionalmente menos. O
/// `textScaleFactorTestValue` só simula escala linear, então layouts que
/// chamam `scale()` em medidas em pixel só quebram com este scaler (aplicado
/// via `MediaQuery(data: ...copyWith(textScaler: ...))`).
class NonLinearTextScaler extends TextScaler {
  const NonLinearTextScaler(this.maxFactor);

  final double maxFactor;

  static const double _fullyScaledFontSize = 12;

  @override
  double scale(double fontSize) {
    if (fontSize <= _fullyScaledFontSize) return fontSize * maxFactor;
    return fontSize + _fullyScaledFontSize * (maxFactor - 1);
  }

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => maxFactor;

  @override
  bool operator ==(Object other) =>
      other is NonLinearTextScaler && other.maxFactor == maxFactor;

  @override
  int get hashCode => maxFactor.hashCode;
}

/// Registra um [testWidgets] por escala de fonte, simulando a configuração de
/// acessibilidade do sistema via `platformDispatcher.textScaleFactorTestValue`
/// (o mesmo caminho que o MediaQuery do app usa em produção).
///
/// Qualquer overflow (`RenderFlex overflowed`) ou exceção de layout faz o teste
/// falhar automaticamente.
void testWidgetsAtTextScales(
  String description,
  Future<void> Function(WidgetTester tester, double scale) body, {
  List<double> scales = kAccessibilityTextScales,
  Size screenSize = kSmallPhoneSize,
}) {
  for (final double scale in scales) {
    testWidgets('$description @ ${scale}x', (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = screenSize;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await body(tester, scale);
    });
  }
}
