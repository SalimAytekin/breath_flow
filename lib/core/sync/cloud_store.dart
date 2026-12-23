/// Kullanıcının hesabındaki (Firestore `users/{uid}/…`) belgelerine erişim.
/// Gerçek uygulama [UserDataSyncService] ile, testler bellekte sahte bir depoyla çalışır.
abstract class CloudStore {
  bool get isUserLoggedIn;
  String? get userId;

  /// `users/{uid}/{collection}` altındaki tüm belgeler (kimlik → veri).
  /// Okuma başarısızsa null (boş hesapla karıştırılmasın diye).
  Future<Map<String, Map<String, dynamic>>?> loadCollection(String collection);

  /// Son [loadCollection] cevabı sunucudan mı geldi? İnternet yokken Firestore
  /// telefondaki önbelleği (gönderilmeyi bekleyen yazmalar dahil) döndürür; o
  /// cevap, kaydın hesaba ulaştığını kanıtlamaz.
  bool loadedFromServer(String collection);

  /// Belgeleri birleştirerek (merge) yazar. Başarılıysa true.
  Future<bool> writeDocs(String collection, Map<String, Map<String, dynamic>> docs);

  /// Tek belge. Yoksa `(true, null)`, okuma başarısızsa `(false, null)`.
  Future<(bool, Map<String, dynamic>?)> loadDoc(String collection, String id);

  /// Tek belgeyi tamamen yazar (merge değil). Başarılıysa true.
  Future<bool> writeDoc(String collection, String id, Map<String, dynamic> data);
}
