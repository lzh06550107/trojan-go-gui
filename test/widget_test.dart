import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trojan_go_gui/app.dart';
import 'package:trojan_go_gui/data/repositories/server_repository.dart';
import 'package:trojan_go_gui/data/repositories/settings_repository.dart';
import 'package:trojan_go_gui/presentation/providers/repository_providers.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final mockPrefs = await SharedPreferences.getInstance();
    final serverRepo = ServerRepository(mockPrefs);
    final settingsRepo = SettingsRepository(mockPrefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serverRepositoryProvider.overrideWithValue(serverRepo),
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
        ],
        child: const App(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Trojan-go GUI'), findsOneWidget);
    expect(find.text('No servers configured'), findsOneWidget);
  });
}
