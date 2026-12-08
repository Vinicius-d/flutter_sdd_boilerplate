import 'package:material_ui/material_ui.dart';

/// Botão principal. Altura mínima em vez de fixa: com fonte ampliada o
/// rótulo quebra linha e o botão cresce (CLAUDE.md, fonte dinâmica).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 54),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}
