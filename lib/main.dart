import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/brand.dart';
import 'core/localization/enterprise_localizations.dart';
import 'core/store_scope.dart';
import 'features/auth/login_page.dart';
import 'features/shell/app_shell.dart';
import 'features/shared/command_palette.dart';
import 'store/demo_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const InfoHireApp());
}

class InfoHireApp extends StatefulWidget {
  const InfoHireApp({super.key});

  @override
  State<InfoHireApp> createState() => _InfoHireAppState();
}

class _InfoHireAppState extends State<InfoHireApp> {
  final DemoStore store = DemoStore.seeded();

  // Tracks shell-level preferences so MaterialApp rebuilds only when needed.
  bool _signedIn = false;
  bool _isArabic = false;
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _signedIn = store.signedIn;
    _isArabic = store.isArabic;
    _themeMode = store.themeMode;
    store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    store
      ..removeListener(_onStoreChanged)
      ..dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    final needsAppRebuild = _signedIn != store.signedIn ||
        _isArabic != store.isArabic ||
        _themeMode != store.themeMode;
    if (needsAppRebuild) {
      setState(() {
        _signedIn = store.signedIn;
        _isArabic = store.isArabic;
        _themeMode = store.themeMode;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: store,
      child: MaterialApp(
        onGenerateTitle: (context) => context.l10n.text(AppString.appTitle),
        debugShowCheckedModeBanner: false,
        locale: store.locale,
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: buildBrandTheme(Brightness.light, arabic: _isArabic),
        darkTheme: buildBrandTheme(Brightness.dark, arabic: _isArabic),
        themeMode: _themeMode,
        home: CommandPalette(
          child: _signedIn ? AppShell(store: store) : LoginPage(store: store),
        ),
      ),
    );
  }
}
