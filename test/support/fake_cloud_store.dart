import 'package:breathe_flow/core/sync/cloud_store.dart';

/// Bellekteki sahte hesap deposu. Birden çok "cihaz" aynı örneği paylaşarak
/// cihazlar arası senkron denenir. [online] false iken her işlem başarısız olur.
class FakeCloudStore implements CloudStore {
  final Map<String, Map<String, Map<String, dynamic>>> data = {};
  String? uid = 'u1';
  bool online = true;
  int writes = 0;

  /// false: okuma telefondaki önbellekten geliyor (internetsiz Firestore).
  bool server = true;

  @override
  bool loadedFromServer(String collection) => server;

  @override
  bool get isUserLoggedIn => uid != null;
  @override
  String? get userId => uid;

  Map<String, Map<String, dynamic>> _col(String c) => data.putIfAbsent('$uid/$c', () => {});

  @override
  Future<Map<String, Map<String, dynamic>>?> loadCollection(String collection) async {
    if (!online || uid == null) return null;
    return {for (final e in _col(collection).entries) e.key: Map.of(e.value)};
  }

  @override
  Future<bool> writeDocs(String collection, Map<String, Map<String, dynamic>> docs) async {
    if (!online || uid == null) return false;
    final c = _col(collection);
    docs.forEach((id, d) => c[id] = {...?c[id], ...d}); // merge
    writes += docs.length;
    return true;
  }

  @override
  Future<(bool, Map<String, dynamic>?)> loadDoc(String collection, String id) async {
    if (!online || uid == null) return (false, null);
    final d = _col(collection)[id];
    return (true, d == null ? null : Map.of(d));
  }

  @override
  Future<bool> writeDoc(String collection, String id, Map<String, dynamic> d) async {
    if (!online || uid == null) return false;
    _col(collection)[id] = Map.of(d);
    writes++;
    return true;
  }
}
