import 'package:flutter_sdd_boilerplate/generated/strings.g.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';
import 'package:material_ui/material_ui.dart';

class AppStatusCard extends StatelessWidget {
  const AppStatusCard({super.key, required this.appStatus});

  final AppStatus appStatus;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Translations t = context.t;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(t.home.statusTitle, style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(t.home.statusValue(status: appStatus.status)),
            Text(t.home.versionValue(version: appStatus.version)),
          ],
        ),
      ),
    );
  }
}
