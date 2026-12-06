/// Gün anahtarlı kayıtların (uyku, rüya günlüğü) cihaz ↔ hesap birleştirmesi.
///
/// Kural: her anahtar için **en yeni durum kazanır**. Durum ya bir kayıt ya da
/// silme işaretidir ("tombstone"). Zamanı olmayan (eski sürümün yazdığı) kayıt
/// en eski sayılır. Eşitlikte cihazdaki durum kalır.
///
/// Silme hesapta belge silinerek değil `deleted: true` işaretiyle tutulur; böylece
/// başka bir cihaz da silindiğini öğrenir ve kayıt geri gelmez.
library;

/// Bir anahtarın bir taraftaki durumu.
class SyncState<T> {
  final T? value; // null → silinmiş
  final DateTime? updatedAt;
  const SyncState.value(T this.value, this.updatedAt);
  const SyncState.deleted(this.updatedAt) : value = null;

  bool get isDeleted => value == null;
  int get _t => updatedAt?.millisecondsSinceEpoch ?? 0;
}

class MergeResult<T> {
  /// Cihazda kalacak kayıtlar (silinmişler hariç).
  final Map<String, T> local;

  /// Hesaba yazılması gereken durumlar (cihaz daha yeni ya da hesapta yok).
  final Map<String, SyncState<T>> upload;

  /// Cihazda tutulmaya devam edecek silme işaretleri (hesaba henüz yazılmadı).
  final Map<String, DateTime?> tombstones;

  const MergeResult(this.local, this.upload, this.tombstones);
}

/// [local]: cihazdaki kayıtlar, [localDeleted]: cihazdaki silme işaretleri,
/// [remote]: hesaptaki durumlar (silinmişler dahil).
MergeResult<T> mergeDated<T>({
  required Map<String, T> local,
  required DateTime? Function(T) updatedOf,
  required Map<String, DateTime?> localDeleted,
  required Map<String, SyncState<T>> remote,
}) {
  final keys = {...local.keys, ...localDeleted.keys, ...remote.keys};
  final outLocal = <String, T>{};
  final upload = <String, SyncState<T>>{};
  final tombs = <String, DateTime?>{};

  for (final k in keys) {
    SyncState<T>? mine;
    final lv = local[k];
    if (lv != null) {
      mine = SyncState.value(lv, updatedOf(lv));
    }
    if (localDeleted.containsKey(k)) {
      final d = SyncState<T>.deleted(localDeleted[k]);
      if (mine == null || d._t > mine._t) mine = d;
    }
    final theirs = remote[k];

    final SyncState<T> winner;
    if (mine == null) {
      winner = theirs!;
    } else if (theirs == null) {
      winner = mine;
      upload[k] = mine;
    } else if (theirs._t > mine._t) {
      winner = theirs;
    } else {
      winner = mine;
      // Hesaptaki aynı durumdaysa yeniden yazmaya gerek yok.
      final same = theirs._t == mine._t && theirs.isDeleted == mine.isDeleted;
      if (!same) upload[k] = mine;
    }

    if (!winner.isDeleted) {
      outLocal[k] = winner.value as T;
    } else if (upload.containsKey(k)) {
      tombs[k] = winner.updatedAt; // hesaba yazılana kadar sakla
    }
  }
  return MergeResult(outLocal, upload, tombs);
}

/// Yerel gün anahtarı: YYYY-MM-DD (hesaptaki belge kimliğiyle aynı).
String dayKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
