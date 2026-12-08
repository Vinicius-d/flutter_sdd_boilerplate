import 'package:material_ui/material_ui.dart';

/// Altura da [Tab] do Material com apenas texto (`_kTabHeight`).
const double _kTextOnlyTabHeight = 46;

/// Medidas de texto com a escala de fonte do sistema, para layouts que
/// precisam de uma altura numérica (grids com `mainAxisExtent`, listas
/// horizontais, abas, carrosséis). Mede com o estilo efetivo (mesclado ao
/// DefaultTextStyle, como o widget Text faz), então respeita a fonte, o
/// `height` do estilo e o escalonamento não linear do Android 14+ — sem
/// estimativas de altura de linha.
extension TextMetricsExtension on BuildContext {
  /// Altura ocupada por [lines] linhas de texto em [style].
  double textLinesHeight(TextStyle style, {int lines = 1}) =>
      _measureLines(style, lines, MediaQuery.textScalerOf(this));

  /// Quanto [lines] linhas de [style] crescem com a fonte do sistema em
  /// relação à escala padrão (0 em 1.0). Para somar a uma medida de design
  /// (`46 + context.textHeightGrowth(style)`), mantendo o layout idêntico em
  /// 1.0.
  double textHeightGrowth(TextStyle style, {int lines = 1}) {
    final double growth =
        textLinesHeight(style, lines: lines) -
        _measureLines(style, lines, TextScaler.noScaling);
    return growth > 0 ? growth : 0;
  }

  /// Altura de uma [Tab] só com texto: os 46 do Material mais o crescimento
  /// do rótulo. Sem [labelStyle], usa o rótulo do [TabBarTheme] (ou o
  /// `titleSmall`, padrão do Material 3).
  double tabHeight([TextStyle? labelStyle]) =>
      _kTextOnlyTabHeight +
      textHeightGrowth(
        labelStyle ??
            TabBarTheme.of(this).labelStyle ??
            Theme.of(this).textTheme.titleSmall ??
            const TextStyle(fontSize: 14),
      );

  /// Quanto a largura de [text] em [style] cresce com a fonte do sistema em
  /// relação à escala padrão (0 em 1.0).
  double textWidthGrowth(String text, TextStyle style) {
    final double growth =
        _measure(text, style, MediaQuery.textScalerOf(this)).width -
        _measure(text, style, TextScaler.noScaling).width;
    return growth > 0 ? growth : 0;
  }

  /// Largura de [text] em uma linha, em [style], com a fonte do sistema. Para
  /// decidir se um rótulo cabe em um espaço antes de escolher o layout.
  double textWidth(String text, TextStyle style) =>
      _measure(text, style, MediaQuery.textScalerOf(this)).width;

  double _measureLines(TextStyle style, int lines, TextScaler textScaler) =>
      _measure(
        List<String>.filled(lines, ' ').join('\n'),
        style,
        textScaler,
      ).height;

  Size _measure(String text, TextStyle style, TextScaler textScaler) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(this).style.merge(style),
      ),
      textDirection: Directionality.of(this),
      textScaler: textScaler,
    )..layout();
    final Size size = painter.size;
    painter.dispose();
    return size;
  }
}
