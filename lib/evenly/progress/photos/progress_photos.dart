import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../core/storage/device_only_store.dart';
import '../../../core/storage/local_owner.dart';
import '../../sync/account_sync.dart';

/// Fotoğraftaki duruş; karşılaştırma yalnız aynı duruşlar arasında yapılır.
enum PhotoPose { front, side, back }

class ProgressPhoto {
  /// Dosya adı da budur (`<id>.jpg`).
  final String id;
  final PhotoPose pose;
  final DateTime at;

  /// Çeken hesap ya da [LocalOwner.guest]; başkasına gösterilmez.
  final String owner;
  const ProgressPhoto({required this.id, required this.pose, required this.at, required this.owner});

  Map<String, dynamic> toJson() => {'id': id, 'pose': pose.name, 'at': at.toIso8601String(), 'owner': owner};

  static ProgressPhoto? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = j['id'], at = DateTime.tryParse('${j['at']}'), owner = j['owner'];
    final pose = PhotoPose.values.asNameMap()[j['pose']];
    // Ad yalnız bizim ürettiğimiz biçimdeyse dosya yolunda kullanılır.
    if (id is! String || !RegExp(r'^\d+$').hasMatch(id) || at == null || owner is! String || pose == null) return null;
    return ProgressPhoto(id: id, pose: pose, at: at, owner: owner);
  }
}

/// Gelişim fotoğrafları. Yalnız bu telefonda durur: hesaba, galeriye, telefon
/// yedeğine ve ölçüm araçlarına gitmez ([DeviceOnlyStore] klasörü). Telefon
/// değişirse ya da uygulama silinirse kaybolur; ekranda bu açıkça yazar.
///
/// Her fotoğraf onu çekene aittir. Çıkışta silinmez ama görünmez olur, aynı
/// hesap dönünce geri gelir; hesap silinince o hesabınkiler de silinir.
class ProgressPhotos extends ChangeNotifier {
  static ProgressPhotos instance = ProgressPhotos();

  static const indexFile = 'progress_photos_v1';
  static const folder = 'progress_photos';

  /// Aynı duruş için önerilen aralık: vücut haftadan haftaya gözle görülür değişmez.
  static const every = Duration(days: 28);

  List<ProgressPhoto> _all = [];
  Directory? _dir;
  Future<void>? _loading;

  /// Testler: gerçek klasör yerine.
  @visibleForTesting
  Directory? testDir;

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final base = testDir ?? await DeviceOnlyStore.dir();
      final raw = await DeviceOnlyStore.readJson(indexFile);
      final list = (raw is List ? raw : const []).map(ProgressPhoto.fromJson).whereType<ProgressPhoto>().toList();
      if (base != null) {
        final dir = _dir = Directory('${base.path}/$folder');
        if (!dir.existsSync()) dir.createSync(recursive: true);
        // Dosyası olmayan kayıt gösterilmez; kaydı olmayan dosya (vazgeçilmiş
        // ya da yarım kalmış çekim) silinir. Liste okunamadıysa hiçbir şey silinmez.
        list.removeWhere((p) => !File('${dir.path}/${p.id}.jpg').existsSync());
        final unreadable = raw is! List && await DeviceOnlyStore.hasJson(indexFile);
        // Bir anlık okuma hatası eski fotoğrafları düşürmesin: sonraki istekte yeniden okunur.
        if (unreadable) _loading = null;
        if (!unreadable) {
          final known = {for (final p in list) '${p.id}.jpg'};
          for (final f in dir.listSync().whereType<File>()) {
            if (!known.contains(f.uri.pathSegments.last)) f.deleteSync();
          }
        }
      }
      _all = list;
    } catch (e) {
      if (kDebugMode) debugPrint('ProgressPhotos load: $e');
    }
    notifyListeners();
  }

  /// Bu kişinin fotoğrafları, en yeni önce.
  List<ProgressPhoto> get mine => _all.where((p) => p.owner == LocalOwner.id).toList()..sort((a, b) => b.at.compareTo(a.at));

  List<ProgressPhoto> of(PhotoPose pose) => mine.where((p) => p.pose == pose).toList();

  File? fileOf(ProgressPhoto p) => _dir == null ? null : File('${_dir!.path}/${p.id}.jpg');

  /// Yeni çekimin yazılacağı yer; [keep] denmezse kayda girmez.
  Future<File?> draft() async {
    await load();
    return _dir == null ? null : File('${_dir!.path}/${DateTime.now().millisecondsSinceEpoch}.jpg');
  }

  /// Çekilen fotoğrafı ([draft]) saklar. Kayıt yazılamazsa false.
  Future<bool> keep(File file, PhotoPose pose, {DateTime? at}) async {
    final id = file.uri.pathSegments.last.replaceFirst('.jpg', '');
    final next = [..._all, ProgressPhoto(id: id, pose: pose, at: at ?? DateTime.now(), owner: LocalOwner.id)];
    return _save(next);
  }

  void discard(File draft) => _erase(draft);

  static void _erase(File f) {
    try {
      if (f.existsSync()) f.deleteSync();
    } catch (e) {
      if (kDebugMode) debugPrint('ProgressPhotos delete: $e');
    }
  }

  Future<void> remove(ProgressPhoto p) => _removeWhere((e) => e.id == p.id);

  /// Bu kişinin bütün fotoğraflarını siler.
  Future<void> removeMine() {
    final owner = LocalOwner.id;
    return _removeWhere((e) => e.owner == owner);
  }

  /// Hesaba girildi: misafirken çekilenler artık bu kişinindir.
  Future<void> adoptGuest() async {
    await load();
    final id = LocalOwner.id;
    if (id != LocalOwner.guest && _all.any((p) => p.owner == LocalOwner.guest)) {
      await _save([for (final p in _all) p.owner == LocalOwner.guest ? ProgressPhoto(id: p.id, pose: p.pose, at: p.at, owner: id) : p]);
    }
  }

  /// Telefondaki veri kaldırılıyor: misafirinki silinir ("bana ait değil"),
  /// hesabınki sahibi dönene kadar gizli kalır.
  Future<void> leave() async {
    await load();
    if (LocalOwner.id == LocalOwner.guest) await removeMine();
  }

  /// Hesap giriş ve çıkışlarındaki yeri: hesaba hiçbir şey gitmez, yalnız
  /// fotoğrafların kime ait olduğu izlenir.
  AccountScope get accountScope => AccountScope(sync: adoptGuest, clear: leave, erase: removeMine, hasData: () => mine.isNotEmpty, ready: load);

  /// Telefondaki kişi değişti ([LocalOwner.id]): liste yeniden çizilir.
  void ownerChanged() => notifyListeners();

  Future<void> _removeWhere(bool Function(ProgressPhoto) test) async {
    await load();
    final gone = _all.where(test).toList();
    if (gone.isEmpty) return;
    // Önce dosya: kayıt yazılamasa bile fotoğraf telefonda kalmaz.
    for (final p in gone) {
      if (fileOf(p) case final f?) _erase(f);
    }
    await _save(_all.where((p) => !gone.contains(p)).toList());
  }

  Future<bool> _save(List<ProgressPhoto> next) async {
    final ok = await DeviceOnlyStore.writeJson(indexFile, next.isEmpty ? null : [for (final p in next) p.toJson()]);
    if (ok || next.length <= _all.length) _all = next;
    notifyListeners();
    return ok;
  }
}
