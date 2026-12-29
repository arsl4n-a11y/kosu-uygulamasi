import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/l10n/strings.dart';
import 'badges_screen.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});
  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  Future<List<File>> _photos() async {
    final dir = await getApplicationDocumentsDirectory();
    final files = dir.listSync().whereType<File>().where((f) => f.uri.pathSegments.last.startsWith('kind_')).toList();
    files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return files;
  }

  String _caption(BuildContext context, File f) {
    final parts = f.uri.pathSegments.last.split(RegExp(r'[_.]'));
    final id = parts[1];
    final when = f.lastModifiedSync();
    final date = MaterialLocalizations.of(context).formatShortDate(when);
    final time = TimeOfDay.fromDateTime(when).format(context);
    final badge = kindness.containsKey(id) ? '${kindness[id]} ${context.t('n_$id')}\n' : '';
    return '$badge$date $time';
  }

  void _open(BuildContext context, File f) => showDialog<void>(
        context: context,
        builder: (c) => Dialog(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Flexible(child: InteractiveViewer(child: Image.file(f))),
            Text(_caption(context, f), textAlign: TextAlign.center),
            TextButton.icon(
              icon: const Icon(Icons.delete, color: Colors.red),
              label: Text(MaterialLocalizations.of(context).deleteButtonTooltip),
              onPressed: () async {
                await f.delete();
                if (c.mounted) Navigator.pop(c);
                if (mounted) setState(() {});
              },
            ),
            TextButton.icon(
              icon: const Icon(Icons.download),
              label: Text(context.t('saveGallery')),
              onPressed: () async {
                try {
                  await Gal.putImage(f.path);
                  if (c.mounted) Navigator.pop(c);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('saved'))));
                  }
                } catch (e) {
                  debugPrint('$e');
                }
              },
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.t('memories'))),
        body: FutureBuilder<List<File>>(
          future: _photos(),
          builder: (context, snap) => GridView.count(
            padding: const EdgeInsets.all(10),
            crossAxisCount: 2,
            childAspectRatio: 0.72,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              for (final f in snap.data ?? <File>[])
                GestureDetector(
                  onTap: () => _open(context, f),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Column(children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(f, width: double.infinity, fit: BoxFit.cover, cacheWidth: 500),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(_caption(context, f), maxLines: 3, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, color: Colors.black87)),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      );
}
