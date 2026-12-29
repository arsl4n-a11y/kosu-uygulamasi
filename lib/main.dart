import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/data/store.dart';
import 'core/l10n/strings.dart';
import 'core/theme/app_theme.dart';
import 'features/shell.dart';
import 'features/splash.dart';
import 'core/theme/stat_card.dart';

class Settings extends ChangeNotifier {
  Settings(this._prefs);
  final SharedPreferences _prefs;

  AppPalette get palette => AppPalette.values.byName(_prefs.getString('palette') ?? 'emerald');
  bool get sun => _prefs.getBool('sun_v2') ?? false;
  bool get countdown => _prefs.getBool('countdown') ?? true;
  // '' = follow phone; also covers a saved language that was removed
  String get language {
    final v = _prefs.getString('language') ?? '';
    return languageNames.containsKey(v) ? v : '';
  }
  int get style => _prefs.getInt('style') ?? 0;
  Future<void> setStyle(int v) => _save(_prefs.setInt('style', v));
  int get map => _prefs.getInt('map') ?? 0;
  Future<void> setMap(int v) => _save(_prefs.setInt('map', v));
  Future<void> setCountdown(bool v) => _save(_prefs.setBool('countdown', v));

  Future<void> setPalette(AppPalette v) => _save(_prefs.setString('palette', v.name));
  Future<void> setSun(bool v) => _save(_prefs.setBool('sun_v2', v));
  Future<void> setLanguage(String v) => _save(_prefs.setString('language', v));

  Future<void> _save(Future<bool> write) async {
    await write;
    notifyListeners();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = Settings(await SharedPreferences.getInstance());
  final store = Store();
  await store.load();
  runApp(ListenableBuilder(
    listenable: settings,
    builder: (_, __) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: syncAccent(buildTheme(settings.palette, sun: settings.sun, style: StatCard.style = settings.style)),
      locale: settings.language.isEmpty ? null : Locale(settings.language),
      supportedLocales: supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Splash(child: Shell(settings, store)),
    ),
  ));
}
