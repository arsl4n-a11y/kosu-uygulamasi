import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/data/store.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../badges/badges_screen.dart';

/// Drops the first and last 200 m so the shared line does not show home.
List<List<double>> trimRoute(List<List<double>> route) {
  const distance = Distance();
  double length(List<double> s) => distance.as(LengthUnit.Meter, LatLng(s[0], s[1]), LatLng(s[2], s[3]));
  final total = route.fold(0.0, (a, s) => a + length(s));
  var done = 0.0;
  final kept = <List<double>>[];
  for (final s in route) {
    final end = done + length(s);
    if (done >= 200 && end <= total - 200) kept.add(s);
    done = end;
  }
  return kept;
}

class StudioScreen extends StatefulWidget {
  const StudioScreen(this.store, {super.key, this.run});
  final Store store;
  final Run? run; // null = this week's summary
  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> {
  final _key = GlobalKey();
  bool _anonymous = false;
  AppPalette _color = AppPalette.emerald;

  String? _photo;
  final _stickers = <String>{};
  Color _text = Colors.white;

  Future<void> _pick(ImageSource source) async {
    final x = await ImagePicker().pickImage(source: source, maxWidth: 1600);
    if (x != null && mounted) setState(() => _photo = x.path);
  }

  Future<void> _share() async {
    final box = _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 1080 / box.size.width);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(png!.buffer.asUint8List(), mimeType: 'image/png')],
      fileNameOverrides: ['story.png'],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final now = DateTime.now();
    final run = widget.run;
    final week = store.runs.where((r) => !r.date.isBefore(daysAgo(now, now.weekday - 1)));
    final runs = run == null ? week.toList() : [run];
    final km = runs.fold(0.0, (a, r) => a + r.meters) / 1000;
    final time = Duration(seconds: runs.fold(0, (a, r) => a + r.seconds));
    final joy = store.joy(now);
    final shown = run ?? (runs.isEmpty ? null : runs.reduce((a, b) => a.date.isAfter(b.date) ? a : b));
    final earned = [for (final e in kindness.entries) if ((store.badges[e.key] ?? 0) > 0) e];
    final big = TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: _text);
    final small = TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _text);
    return Scaffold(
      appBar: AppBar(title: Text(context.t('share'))),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 9 / 16,
                child: FittedBox(
                  child: RepaintBoundary(
                    key: _key,
                    child: Container(
                      width: 360,
                      height: 640,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        image: _photo == null ? null : DecorationImage(image: FileImage(File(_photo!)), fit: BoxFit.cover),
                        gradient: _photo != null ? null : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [navy, Color.alphaBlend(_color.primary.withOpacity(0.55), navy)],
                        ),
                      ),
                      child: Column(children: [
                        Text(context.t('app'), style: small),
                        Expanded(
                          child: shown != null && !_anonymous
                              ? CustomPaint(size: Size.infinite, painter: RoutePainter(trimRoute(shown.route), _color.primary))
                              : const SizedBox.expand(),
                        ),
                        FittedBox(child: Text('${km.toStringAsFixed(2)} km', style: big)),
                        Text(time.toString().split('.').first, style: small),
                        const SizedBox(height: 12),
                        Text('${context.t('joy')}: $joy %', style: small),
                        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                          for (final e in earned)
                            if (_stickers.contains(e.key))
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                                child: Text('${e.value} ${store.badges[e.key]}', style: const TextStyle(fontSize: 18, color: Colors.black)),
                              ),
                        ]),
                        const SizedBox(height: 12),
                        Text(context.t('cheer${min(2, joy ~/ 34)}'), textAlign: TextAlign.center, style: small),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(context.t('myPhoto')),
            IconButton(icon: const Icon(Icons.photo), onPressed: () => _pick(ImageSource.gallery)),
            IconButton(icon: const Icon(Icons.camera_alt), onPressed: () => _pick(ImageSource.camera)),
            for (final c in [Colors.white, Colors.black, _color.primary])
              IconButton(icon: Icon(Icons.format_color_text, color: c), onPressed: () => setState(() => _text = c)),
          ]),
          Wrap(spacing: 6, children: [
            for (final e in earned)
              FilterChip(
                label: Text(e.value),
                selected: _stickers.contains(e.key),
                onSelected: (on) => setState(() => on ? _stickers.add(e.key) : _stickers.remove(e.key)),
              ),
          ]),
          SwitchListTile(
            title: Text(context.t('anon')),
            value: _anonymous,
            onChanged: (v) => setState(() => _anonymous = v),
          ),
          Wrap(children: [
            for (final p in AppPalette.values)
              IconButton(
                icon: Icon(p == _color ? Icons.check_circle : Icons.circle, color: p.primary),
                onPressed: () => setState(() => _color = p),
              ),
          ]),
          FilledButton.icon(onPressed: _share, icon: const Icon(Icons.share), label: Text(context.t('share'))),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}

class RoutePainter extends CustomPainter {
  RoutePainter(this.route, this.color);
  final List<List<double>> route;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (route.isEmpty) return;
    final lats = [for (final s in route) ...[s[0], s[2]]];
    final lngs = [for (final s in route) ...[s[1], s[3]]];
    final south = lats.reduce(min), west = lngs.reduce(min);
    final shrink = cos(south * pi / 180);
    final w = (lngs.reduce(max) - west) * shrink, h = lats.reduce(max) - south;
    final scale = min((size.width - 20) / max(w, 1e-6), (size.height - 20) / max(h, 1e-6));
    Offset point(double lat, double lng) => Offset(
          (size.width - w * scale) / 2 + (lng - west) * shrink * scale,
          (size.height + h * scale) / 2 - (lat - south) * scale,
        );
    final paint = Paint()
      ..color = color
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (final s in route) {
      canvas.drawLine(point(s[0], s[1]), point(s[2], s[3]), paint);
    }
  }

  @override
  bool shouldRepaint(RoutePainter old) => old.color != color || old.route.length != route.length;
}
