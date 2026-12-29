import 'package:flutter/material.dart';
import '../../core/audio/sound_synth.dart';
import '../../core/audio/voice_coach.dart';
import '../../core/data/store.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../main.dart';

class SettingsScreen extends StatelessWidget {
  SettingsScreen(this.settings, this.store, {super.key});
  final Settings settings;
  final Store store;
  final _synth = SoundSynth();
  final _voice = VoiceCoach();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.t('settings'))),
        body: ListenableBuilder(
          listenable: Listenable.merge([settings, store]),
          builder: (context, _) {
            final gold = (store.badges['coffee'] ?? 0) > 0;
            return ListView(padding: const EdgeInsets.all(16), children: [
              // TEST MODE: replace with in_app_purchase before release
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(colors: [Color(0xFFFFC94D), Color(0xFFE07B12)]),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const Text('☕', style: TextStyle(fontSize: 36)),
                    title: Text('${context.t('coffee')} (TEST)', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
                    trailing: Icon(gold ? Icons.favorite : Icons.chevron_right, color: Colors.black),
                    onTap: () async {
                      if (!gold) await store.addBadge('coffee');
                      await settings.setPalette(AppPalette.gold);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(alignment: WrapAlignment.center, children: [
                for (final p in AppPalette.values)
                  IconButton(
                    iconSize: 34,
                    icon: Icon(settings.palette == p ? Icons.check_circle : Icons.circle, color: p.primary),
                    onPressed: () => settings.setPalette(p),
                  ),
              ]),
              SwitchListTile(title: Text('☀️ ${context.t('sun')}'), value: settings.sun, onChanged: settings.setSun),
              SwitchListTile(title: Text('⏱ ${context.t('countdown')}'), value: settings.countdown, onChanged: settings.setCountdown),
              Text(context.t('style')),
              Wrap(spacing: 8, children: [
                for (final e in const ['🌌 Glass', '☁️ Pastel', '👾 Arcade'].asMap().entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: settings.style == e.key,
                    onSelected: (_) => settings.setStyle(e.key),
                  ),
              ]),
              Text('🌍 ${context.t('language')}'),
              Wrap(spacing: 8, children: [
                for (final e in {'': context.t('system'), ...languageNames}.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: settings.language == e.key,
                    onSelected: (_) => settings.setLanguage(e.key),
                  ),
              ]),
              Text('🎯 💧 ${(store.waterGoal / 1000).toStringAsFixed(1)} L'),
              Slider(
                min: 1500, max: 5000, divisions: 35,
                value: store.waterGoal.toDouble(),
                onChanged: (v) => store.setGoals(v.round(), store.weekGoalKm),
              ),
              Text('🎯 🏃 ${store.weekGoalKm} km'),
              Slider(
                min: 5, max: 100, divisions: 95,
                value: store.weekGoalKm.toDouble(),
                onChanged: (v) => store.setGoals(store.waterGoal, v.round()),
              ),
              const Divider(height: 32),
              Wrap(spacing: 8, children: [
                for (final e in {'drop': _synth.waterDrop, 'badge': _synth.badge, 'shutter': _synth.shutter}.entries)
                  FilledButton.tonal(onPressed: e.value, child: Text(context.t(e.key))),
                FilledButton.tonal(
                  onPressed: () async {
                    final lang = Localizations.localeOf(context).languageCode;
                    if (!await _voice.say(lang, 'water') && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('noVoice'))));
                    }
                  },
                  child: const Icon(Icons.record_voice_over),
                ),
              ]),
            ]);
          },
        ),
      );
}
