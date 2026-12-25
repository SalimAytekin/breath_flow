import 'dart:io';

import 'package:flutter/material.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../application/coach_dev.dart';
import '../engine/pose_recording.dart';
import '../platform/pose_model_store.dart';
import '../platform/pose_stream.dart';

/// Kamera koçu geliştirici ekranı: model seçimi (ML Kit, MediaPipe),
/// hata ayıklama paneli, landmark kaydı ve kayıtların dışa aktarımı.
/// Kullanıcıya görünmez; metinler bilerek çevrilmemiştir.
class CoachDevScreen extends StatefulWidget {
  const CoachDevScreen({super.key});

  @override
  State<CoachDevScreen> createState() => _CoachDevScreenState();
}

class _CoachDevScreenState extends State<CoachDevScreen> {
  final dev = CoachDevSettings.instance;
  List<File> files = const [];

  /// Telefona indirilmiş MediaPipe modelleri.
  Set<PoseModel> _ready = const {};
  PoseModel? _downloading;
  double _progress = 0;

  static const _about = {
    PoseModel.mlkitBase: 'Varsayılan, hızlı',
    PoseModel.mlkitAccurate: 'Daha hassas, daha yavaş',
    PoseModel.mediapipeFull: 'Google MediaPipe, orta boy',
    PoseModel.mediapipeHeavy: 'Google MediaPipe, en hassas, en yavaş',
  };

  @override
  void initState() {
    super.initState();
    dev.load().then((_) => _reload());
    _checkModels();
  }

  Future<void> _checkModels() async {
    final ready = {
      for (final m in PoseModel.values)
        if (!m.isMediaPipe || await PoseModelStore.instance.path(m) != null) m,
    };
    if (mounted) setState(() => _ready = ready);
  }

  /// Modeli seçer; MediaPipe dosyası telefonda yoksa önce indirir.
  Future<void> _pick(PoseModel m) async {
    if (_downloading != null) return;
    if (m.isMediaPipe && await PoseModelStore.instance.path(m) == null) {
      if (!mounted) return;
      setState(() {
        _downloading = m;
        _progress = 0;
      });
      try {
        await PoseModelStore.instance.download(m, onProgress: (p) {
          // Yüzde değişmedikçe ekran yenilenmez.
          if (mounted && (p * 100).floor() != (_progress * 100).floor()) setState(() => _progress = p);
        });
      } on PoseModelDownloadException catch (e) {
        if (!mounted) return;
        setState(() => _downloading = null);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${m.label} indirilemedi. $e')));
        return;
      }
      if (mounted) setState(() => _downloading = null);
      await _checkModels();
    }
    await dev.update(model: m);
  }

  String _modelNote(PoseModel m) {
    if (_downloading == m) return 'İndiriliyor: %${(_progress * 100).floor()}';
    final size = PoseModelStore.instance.files[m]?.bytes;
    return [_about[m]!, if (size != null && !_ready.contains(m)) 'dokununca ${(size / 1e6).round()} MB indirilir'].join(' · ');
  }

  Future<void> _reload() async {
    final l = await CoachRecordingStore.list();
    if (mounted) setState(() => files = l);
  }

  Future<void> _share(File f) async {
    final ok = await MethodChannelPoseSource.shareFile(f.path);
    if (!mounted || ok) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Paylaşım desteklenmiyor. Dosya: ${f.path}')));
  }

  Future<void> _delete(File f) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Kayıt silinsin mi?'),
        content: Text(f.uri.pathSegments.last),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok != true) return;
    await f.delete();
    await _reload();
  }

  String _info(File f) {
    try {
      final rec = PoseRecording.parse(f.readAsStringSync());
      final truth = rec.truthReps == null ? '' : ' · gerçek ${rec.truthReps}';
      return '${rec.header.model} · ${rec.frames.length} kare · motor ${rec.recordedReps} tekrar$truth · ${(f.lengthSync() / 1024).round()} KB';
    } catch (e) {
      return 'okunamadı: $e';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EvenlyTheme.dark,
      child: Scaffold(
        appBar: AppBar(title: const Text('Kamera koçu · geliştirici')),
        body: ListenableBuilder(
          listenable: dev,
          builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
            const Text('Yalnız test içindir. Kayıtlar cihazda kalır, sunucuya ya da Analytics\'e gitmez; kamera görüntüsü kaydedilmez, yalnız landmark koordinatları.'),
            const SizedBox(height: 12),
            const Text('Poz modeli', style: TextStyle(fontWeight: FontWeight.bold)),
            const Text('Seçilen model, kameralı bütün hareketlerde ve antrenmanlarda kullanılır.'),
            for (final m in PoseModel.values)
              // RadioListTile.groupValue yeni Flutter sürümlerinde kullanımdan kalkıyor.
              ListTile(
                leading: Icon(dev.model == m ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                title: Text(m.label),
                subtitle: Text(_modelNote(m)),
                trailing: _downloading == m ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, value: _progress)) : null,
                onTap: _downloading == null ? () => _pick(m) : null,
              ),
            SwitchListTile(value: dev.debugPanel, title: const Text('Hata ayıklama paneli'), onChanged: (v) => dev.update(debugPanel: v)),
            SwitchListTile(
              value: dev.record,
              title: const Text('Landmark kaydı'),
              subtitle: const Text('Her kamera seansı JSONL dosyasına yazılır'),
              onChanged: (v) => dev.update(record: v),
            ),
            SwitchListTile(value: dev.unlocked, title: const Text('Geliştirici araçları açık'), onChanged: (v) => dev.update(unlocked: v)),
            const Divider(),
            Row(children: [
              Expanded(child: Text('Kayıtlar (${files.length})', style: const TextStyle(fontWeight: FontWeight.bold))),
              IconButton(onPressed: _reload, icon: const Icon(Icons.refresh)),
            ]),
            for (final f in files)
              ListTile(
                dense: true,
                title: Text(f.uri.pathSegments.last, style: const TextStyle(fontSize: 12)),
                subtitle: Text(_info(f), style: const TextStyle(fontSize: 11)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(onPressed: () => _share(f), icon: const Icon(Icons.ios_share)),
                  IconButton(onPressed: () => _delete(f), icon: const Icon(Icons.delete_outline)),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}
