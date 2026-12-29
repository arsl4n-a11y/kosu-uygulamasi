import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/audio/sound_synth.dart';
import '../../core/audio/voice_coach.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.settings});
  final Settings settings;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _synth = SoundSynth();
  final _voice = VoiceCoach();
  final _watch = Stopwatch();
  Timer? _ticker, _delay;
  bool _active = false;

  Future<void> _start() async {
    setState(() => _active = true);
    await _synth.countdown();
    _delay = Timer(const Duration(seconds: 3), () {
      _watch.start();
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    });
  }

  void _toggle() => setState(() => _watch.isRunning ? _watch.stop() : _watch.start());

  void _finish() {
    _delay?.cancel();
    _ticker?.cancel();
    _watch..stop()..reset();
    setState(() => _active = false);
  }

  @override
  void dispose() {
    _delay?.cancel();
    _ticker?.cancel();
    super.dispose();
  }

  Widget _big(String key, VoidCallback onTap) => SizedBox(
        width: double.infinity,
        height: 88,
        child: FilledButton(
          onPressed: onTap,
          child: Text(context.t(key), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final lang = Localizations.localeOf(context).languageCode;
    final time = _watch.elapsed.toString().split('.').first;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('app'))),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Text(time, textAlign: TextAlign.center, textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          if (!_active) _big('start', _start) else ...[
            _big(_watch.isRunning ? 'pause' : 'resume', _toggle),
            const SizedBox(height: 12),
            _big('finish', _finish),
          ],
          const Divider(height: 40),
          Text(context.t('theme')),
          Wrap(spacing: 12, children: [
            // gold stays hidden until the purchase module unlocks it
            for (final p in AppPalette.values.where((p) => p != AppPalette.gold))
              IconButton(
                iconSize: 44,
                tooltip: p.name,
                icon: Icon(s.palette == p ? Icons.check_circle : Icons.circle, color: p.primary),
                onPressed: () => s.setPalette(p),
              ),
          ]),
          SwitchListTile(title: Text(context.t('sun')), value: s.sun, onChanged: s.setSun),
          ListTile(
            title: Text(context.t('language')),
            trailing: DropdownButton<String>(
              value: s.language,
              items: [
                DropdownMenuItem(value: '', child: Text(context.t('system'))),
                for (final e in languageNames.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => s.setLanguage(v!),
            ),
          ),
          Text(context.t('sounds')),
          Wrap(spacing: 8, children: [
            for (final e in {
              'countdown': _synth.countdown,
              'drop': _synth.waterDrop,
              'badge': _synth.badge,
              'shutter': _synth.shutter,
            }.entries)
              OutlinedButton(onPressed: e.value, child: Text(context.t(e.key))),
            OutlinedButton(
              onPressed: () => _voice.say(lang, 'water'),
              child: const Icon(Icons.record_voice_over),
            ),
          ]),
        ]),
      ),
    );
  }
}
