import 'package:flutter_test/flutter_test.dart';
import 'package:ring30/app.dart';
import 'package:ring30/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Ring30App launches on Home, switches tabs and changes language',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final state = AppState();
      // Platform channels (path_provider) need real async inside testWidgets.
      await tester.runAsync(() async {
        await state.load();
      });

      await tester.pumpWidget(Ring30App(appState: state));
      await tester.pumpAndSettle();

      // Home: brand title, headline and both import cards.
      expect(find.text('Ring30'), findsOneWidget);
      expect(find.text('Import Music'), findsOneWidget);
      expect(find.text('Extract from Video'), findsOneWidget);

      // Scroll down to the Recently created section (below the fold on test screens).
      await tester.drag(find.text('Import Music'), const Offset(0, -420));
      await tester.pumpAndSettle();
      expect(find.text('Recently created'), findsOneWidget);
      expect(find.text('No ringtones yet'), findsOneWidget);

      // Library tab: empty state.
      await tester.tap(find.text('Library').last);
      await tester.pumpAndSettle();
      expect(find.text('Nothing here yet'), findsOneWidget);

      // Settings tab: language section is visible at the top.
      await tester.tap(find.text('Settings').last);
      await tester.pumpAndSettle();
      expect(find.text('Language'), findsWidgets);
      expect(find.text('System default'), findsOneWidget);

      // Switch language to Korean: the whole UI swaps immediately.
      await tester.tap(find.text('한국어').first);
      await tester.pumpAndSettle();
      expect(find.text('설정'), findsWidgets);
      expect(find.text('언어'), findsOneWidget);
      expect(state.settings.localeCode, 'ko');

      // Scroll down to the Privacy and About sections (Korean).
      await tester.drag(find.text('언어'), const Offset(0, -700));
      await tester.pumpAndSettle();
      expect(find.text('개인정보'), findsOneWidget);
      await tester.drag(find.text('개인정보'), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('버전 1.0.0'), findsOneWidget);
      expect(find.text('tyu262@naver.com'), findsOneWidget);

      // Back to Home in Korean.
      await tester.tap(find.text('홈').last);
      await tester.pumpAndSettle();
      expect(find.text('음악 가져오기'), findsOneWidget);
      expect(find.text('영상에서 추출'), findsOneWidget);
    },
  );

  testWidgets('Switching the default mode in Settings updates AppState', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final state = AppState();
    // Platform channels (path_provider) need real async inside testWidgets.
    await tester.runAsync(() async {
      await state.load();
    });

    await tester.pumpWidget(Ring30App(appState: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();

    // Tap the "Notification" segment of the default cut length selector.
    await tester.tap(find.text('Notification').first);
    await tester.pumpAndSettle();
    expect(state.settings.defaultMode.apiName, 'notification');
  });
}
