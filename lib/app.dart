import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'l10n/generated/app_localizations.dart';
import 'l10n/locale_resolver.dart';
import 'screens/root_shell.dart';
import 'theme/app_theme.dart';

/// Root widget: wires localization (system locale + in-app override), light /
/// dark themes and the [AppState] inherited scope.
class Ring30App extends StatelessWidget {
  const Ring30App({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: appState,
      child: ListenableBuilder(
        listenable: appState,
        builder: (BuildContext context, Widget? child) {
          final settings = appState.settings;
          return MaterialApp(
            title: 'Ring30',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.system,
            // null → follow the phone's locale list automatically.
            locale: localeForCode(settings.localeCode),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            localeListResolutionCallback: resolveAppLocale,
            home: const RootShell(),
          );
        },
      ),
    );
  }
}

/// Provides [AppState] to the widget tree and rebuilds dependents whenever the
/// state notifies (settings changed, library updated, …).
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState notifier, required super.child})
    : super(notifier: notifier);

  /// Registers a build dependency on [AppState].
  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope was not found above this widget');
    return scope!.notifier!;
  }

  /// Reads [AppState] without creating a dependency (for event handlers).
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope was not found above this widget');
    return scope!.notifier!;
  }
}
