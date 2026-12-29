import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/l10n/strings.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';

class Settings extends ChangeNotifier {
  Settings(this._prefs);
  final SharedPreferences _prefs;

  AppPalette get palette => AppPalette.values.byName(_prefs.getString('palette') ?? 'emerald');
  bool get sun => _prefs.getBool('sun') ?? false;
  String get language => _prefs.getString('language') ?? ''; // '' = follow phone

  Future<void> setPalette(AppPalette v) => _save(_prefs.setString('palette', v.name));
  Future<void> setSun(bool v) => _save(_prefs.setBool('sun', v));
  Future<void> setLanguage(String v) => _save(_prefs.setString('language', v));

  Future<void> _save(Future<bool> write) async {
    await write;
    notifyListeners();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = Settings(await SharedPreferences.getInstance());
  runApp(ListenableBuilder(
    listenable: settings,
    builder: (_, __) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(settings.palette, sun: settings.sun),
      locale: settings.language.isEmpty ? null : Locale(settings.language),
      supportedLocales: supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HomeScreen(settings: settings),
    ),
  ));
}
