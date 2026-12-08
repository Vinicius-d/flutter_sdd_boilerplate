import 'package:flutter_sdd_boilerplate/core/commons/widgets/primary_button.dart';
import 'package:flutter_sdd_boilerplate/generated/strings.g.dart';
import 'package:material_ui/material_ui.dart';

/// Mensagem de erro com ação de nova tentativa. Rola quando a fonte
/// ampliada não cabe na tela.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: context.t.common.retry,
                  onPressed: onRetry,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
