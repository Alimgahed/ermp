import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/brand.dart';
import 'core/localization/enterprise_localizations.dart';
import 'features/auth/login_page.dart';
import 'features/shell/app_shell.dart';
import 'features/shared/command_palette.dart';
import 'store/demo_store.dart';

void main() => runApp(const InfoHireApp());

class InfoHireApp extends StatefulWidget {
  const InfoHireApp({super.key});

  @override
  State<InfoHireApp> createState() => _InfoHireAppState();
}

class _InfoHireAppState extends State<InfoHireApp> {
  final DemoStore store = DemoStore.seeded();

  @override
  void initState() {
    super.initState();
    store.addListener(_refresh);
  }

  @override
  void dispose() {
    store
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.text(AppString.appTitle),
      debugShowCheckedModeBanner: false,
      locale: store.locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildBrandTheme(Brightness.light, arabic: store.isArabic),
      darkTheme: buildBrandTheme(Brightness.dark, arabic: store.isArabic),
      themeMode: store.themeMode,
      home: CommandPalette(
        child: store.signedIn ? AppShell(store: store) : LoginPage(store: store),
      ),
    );
  }
}
