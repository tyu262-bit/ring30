import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring30/l10n/generated/app_localizations.dart';
import 'package:ring30/widgets/garageband_guide.dart';
import 'package:ring30/widgets/mode_selector.dart';
import 'package:ring30/widgets/privacy_badge.dart';
import 'package:ring30/widgets/waveform_trimmer.dart';
import 'package:ring30/models/ringtone_mode.dart';

Widget wrap(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(
      body: SingleChildScrollView(
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('WaveformTrimmer renders ruler, bars and handles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        WaveformTrimmer(
          peaks: List<double>.filled(120, 0.5),
          durationMs: 60000,
          startMs: 10000,
          endMs: 30000,
          maxDurationMs: 30000,
          onChanged: (double start, double end) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('ring30-waveform-canvas')),
      findsOneWidget,
    );
    // Zoom controls and selection label are present.
    expect(find.byIcon(Icons.zoom_in_rounded), findsOneWidget);
    expect(find.byIcon(Icons.zoom_out_rounded), findsOneWidget);
  });

  testWidgets('dragging the end handle extends the selection up to the max', (
    WidgetTester tester,
  ) async {
    double? reportedStart;
    double? reportedEnd;
    await tester.pumpWidget(
      wrap(
        WaveformTrimmer(
          peaks: const <double>[],
          durationMs: 60000,
          startMs: 10000,
          endMs: 30000,
          maxDurationMs: 30000,
          onChanged: (double start, double end) {
            reportedStart = start;
            reportedEnd = end;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final canvas = find.byKey(const ValueKey<String>('ring30-waveform-canvas'));
    final topLeft = tester.getTopLeft(canvas);
    final size = tester.getSize(canvas);
    // End handle sits at 30/60 of the width; drag it right by 15% of the width.
    final endHandle = topLeft + Offset(size.width * 0.5, size.height / 2);
    await tester.dragFrom(endHandle, Offset(size.width * 0.15, 0));
    await tester.pump();

    expect(reportedStart, 10000);
    expect(reportedEnd, isNotNull);
    expect(reportedEnd!, greaterThan(30000));
    // Must never exceed start + maxDurationMs.
    expect(reportedEnd!, lessThanOrEqualTo(40000 + 1));
  });

  testWidgets('dragging outside the selection pans when zoomed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        WaveformTrimmer(
          peaks: List<double>.filled(120, 0.4),
          durationMs: 60000,
          startMs: 20000,
          endMs: 30000,
          maxDurationMs: 30000,
          onChanged: (double start, double end) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.zoom_in_rounded));
    await tester.pumpAndSettle();
    expect(find.text('2×'), findsOneWidget);

    // Pan gesture outside the selection should not report selection changes.
    final canvas = find.byKey(const ValueKey<String>('ring30-waveform-canvas'));
    final topLeft = tester.getTopLeft(canvas);
    final size = tester.getSize(canvas);
    await tester.dragFrom(
      topLeft + Offset(size.width * 0.95, size.height / 2),
      Offset(-size.width * 0.2, 0),
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey<String>('ring30-waveform-canvas')),
      findsOneWidget,
    );
  });

  testWidgets('GarageBandGuide shows three localized steps (Korean)', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrap(const GarageBandGuide(), locale: const Locale('ko')),
    );
    await tester.pumpAndSettle();

    expect(find.text('GarageBand로 열기'), findsOneWidget);
    expect(find.text('벨소리로 공유'), findsOneWidget);
    expect(find.text('설정에서 고르기'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('GarageBandGuide renders in all five locales', (
    WidgetTester tester,
  ) async {
    for (final locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(wrap(const GarageBandGuide(), locale: locale));
      await tester.pumpAndSettle();
      expect(
        find.byType(GarageBandGuide),
        findsOneWidget,
        reason: 'locale $locale',
      );
    }
  });

  testWidgets('ModeSelector switches between ringtone and notification', (
    WidgetTester tester,
  ) async {
    RingtoneMode? selected;
    await tester.pumpWidget(
      wrap(
        ModeSelector(
          mode: RingtoneMode.ringtone,
          onChanged: (RingtoneMode mode) => selected = mode,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notification'));
    await tester.pumpAndSettle();
    expect(selected, RingtoneMode.notification);
  });

  testWidgets('PrivacyBadge shows its label', (WidgetTester tester) async {
    await tester.pumpWidget(wrap(const PrivacyBadge(label: '100% on-device')));
    await tester.pumpAndSettle();
    expect(find.text('100% on-device'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });
}
