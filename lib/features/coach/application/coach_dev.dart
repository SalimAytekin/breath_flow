import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/device_only_store.dart';
import '../engine/coach_trial.dart';
import '../engine/movement_analyzer.dart';
import '../engine/pose_recording.dart';
import '../platform/pose_stream.dart';
import 'live_coach_controller.dart';

/// Kamera koçunun geliştirici ayarları (deneysel model seçimi, debug paneli,
/// landmark kaydı).
///
/// Her derlemede vardır ama gizlidir: Profil → Uygulama hakkında → sürüme 7
/// dokunuş açar (release dahil; Salim'in kararı, 2026-12-25). Debug derlemede
/// ve `--dart-define=EVENLY_DEV_TOOLS=true` ile kurulan test derlemesinde
/// doğrudan açıktır. Açılınca yeri: Profil → Kamera koçu · geliştirici.
///
/// Analytics'e hiçbir şey gönderilmez; ayarlar ve kayıtlar yalnız cihazdadır.
class CoachDevSettings extends ChangeNotifier {
  CoachDevSettings._();
  static final instance = CoachDevSettings._();

  static const _key = 'evenly_coach_dev_v1';

  bool unlocked = testBuild;
  bool debugPanel = false;

  /// Her kamera seansında landmark kaydı başlatılsın mı? (Açıkça açılmalı.)
  bool record = false;
  PoseModel model = PoseModel.mlkitBase;
  bool _loaded = false;

  /// Test derlemesi bayrağı: `--dart-define=EVENLY_DEV_TOOLS=true`.
  static const testBuild = CoachTrial.testBuild;

  /// Geliştirici araçları şu an açık mı?
  bool get enabled => unlocked || kDebugMode;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      unlocked = j['unlocked'] as bool? ?? testBuild;
      debugPanel = j['debug'] == true;
      record = j['record'] == true;
      model = PoseModel.byId(j['model'] as String?);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> update({bool? unlocked, bool? debugPanel, bool? record, PoseModel? model}) async {
    this.unlocked = unlocked ?? this.unlocked;
    this.debugPanel = debugPanel ?? this.debugPanel;
    this.record = record ?? this.record;
    this.model = model ?? this.model;
    if (!enabled) {
      // kilit kapanınca araçlar da kapanır; varsayılan model geri gelir
      this.debugPanel = false;
      this.record = false;
      this.model = PoseModel.mlkitBase;
    }
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode({'unlocked': this.unlocked, 'debug': this.debugPanel, 'record': this.record, 'model': this.model.id}));
  }

  /// Seansta kullanılacak model: geliştirici araçları kapalıysa her zaman Base.
  PoseModel get effectiveModel => enabled ? model : PoseModel.mlkitBase;
  bool get effectiveDebug => enabled && debugPanel;
  bool get effectiveRecord => enabled && record;

  /// Kamera ekranında çalışan model ve hız yazsın mı (varsayılan dışı model
  /// denenirken ya da hata ayıklama paneli açıkken).
  bool get showModelBadge => effectiveDebug || effectiveModel != PoseModel.mlkitBase;
}

/// Cihazdaki landmark kayıtları: `<Belgeler>/coach_recordings/*.jsonl`.
class CoachRecordingStore {
  static const folder = 'coach_recordings';

  /// Cihaz-içi (yedeğe girmeyen) klasörde: bkz. DeviceOnlyStore.
  static Future<Directory> dir() async {
    final base = await DeviceOnlyStore.dir();
    if (base == null) throw const FileSystemException('cihaz-içi depo kullanılamıyor');
    final d = Directory('${base.path}/$folder');
    if (!d.existsSync()) d.createSync(recursive: true);
    return d;
  }

  static Future<List<File>> list() async {
    final d = await dir();
    final files = d.listSync().whereType<File>().where((f) => f.path.endsWith('.jsonl')).toList()
      ..sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  /// Yeni kayıt açar. Dosya adı yalnız zaman ve hareket kimliğinden oluşur.
  static Future<FileRecording> open(PoseRecordingHeader header) async {
    final d = await dir();
    final t = header.startedAt;
    String two(int n) => n.toString().padLeft(2, '0');
    final name = '${t.year}${two(t.month)}${two(t.day)}_${two(t.hour)}${two(t.minute)}${two(t.second)}_${header.exerciseId}_${header.model}.jsonl';
    final file = File('${d.path}/$name');
    return FileRecording(file, file.openWrite(), header);
  }
}

/// Açık bir kayıt dosyası.
class FileRecording {
  final File file;
  final IOSink _out;
  late final PoseRecordingWriter writer;
  late final WriterRecordingSink sink;
  bool _closed = false;

  FileRecording(this.file, this._out, PoseRecordingHeader header) {
    writer = PoseRecordingWriter((line) => _out.writeln(line), header);
    sink = WriterRecordingSink(writer);
  }

  Future<void> close(MovementSummary? summary, {int? truthReps}) async {
    if (_closed) return;
    _closed = true;
    if (summary != null) writer.footer(summary, truthReps: truthReps);
    await _out.flush();
    await _out.close();
  }
}
