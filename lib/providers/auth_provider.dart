import 'package:breathe_flow/constants/app_strings.dart';
import 'package:breathe_flow/models/user.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:breathe_flow/services/auth_service.dart';
import 'package:breathe_flow/services/user_service.dart';
import 'dart:async';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  
  AppUser? _currentUser;
  StreamSubscription<AppUser?>? _userSubscription;
  bool _isLoading = false;
  String? _errorMessage;

  /// Firebase Auth ilk durumu bildirdi mi (açılışta hesap ekranının bir anlık
  /// yanıp sönmemesi için) ve Firebase'de oturum açık mı.
  bool _authResolved = false;
  User? _firebaseUser;

  AuthProvider() {
    _initializeAuthState();
  }

  // Getters
  AppUser? get user => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get authResolved => _authResolved;
  bool get isSignedIn => _firebaseUser != null;

  /// Firebase'deki oturumun kimliği (Firestore kaydı beklenmeden bilinir).
  String? get uid => _firebaseUser?.uid;

  /// Oturumdaki hesap bu girişte mi oluşturuldu.
  bool get isNewAccount => isJustCreated(_firebaseUser?.metadata.creationTime, _firebaseUser?.metadata.lastSignInTime);

  /// İlk girişte oluşturma ve son giriş anı aynıdır; sonraki girişlerde ayrılır.
  @visibleForTesting
  static bool isJustCreated(DateTime? created, DateTime? lastSignIn) =>
      created != null && lastSignIn != null && lastSignIn.difference(created).abs() < const Duration(seconds: 10);

  /// Oturumun kapanma nedeni hesap silme mi (çıkıştan farklı temizlenir).
  bool get deletingAccount => _deleting;
  bool _deleting = false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Son giriş/kayıt hatasının kısa kodu (ör. `email-already-in-use`,
  /// `network`, `cancelled`). Ölçüm içindir; kişisel veri taşımaz.
  String? lastErrorCode;

  static String _codeOf(Object e) {
    if (e is FirebaseException) return e.code;
    if (e is PlatformException) return e.code;
    final s = e.toString().toLowerCase();
    for (final k in const ['email-already-in-use', 'weak-password', 'invalid-email', 'invalid-credential', 'wrong-password',
      'user-not-found', 'too-many-requests', 'user-disabled', 'network', 'cancel']) {
      if (s.contains(k)) return k == 'cancel' ? 'cancelled' : k;
    }
    return 'unknown';
  }
  bool get isPremium => _currentUser?.isActivePremium ?? false;

  // Sync callback'leri
  Function(String userId)? _onUserLoggedIn;
  Function()? _onUserLoggedOut;
  String? _missedLogin;
  
  /// Kullanıcı giriş yaptığında çağrılacak callback'i ayarla
  /// Callback'e userId parametresi geçilir
  void setOnUserLoggedIn(Function(String userId) callback) {
    _onUserLoggedIn = callback;
    // Oturum, dinleyici kurulmadan önce geldiyse kaçmasın.
    final missed = _missedLogin;
    _missedLogin = null;
    if (missed != null && missed == uid) callback(missed);
  }
  
  /// Kullanıcı çıkış yaptığında çağrılacak callback'i ayarla
  void setOnUserLoggedOut(Function() callback) {
    _onUserLoggedOut = callback;
    // Oturumun bittiği dinleyici kurulmadan önce öğrenildiyse kaçmasın (süresi dolan oturum).
    if (_authResolved && _firebaseUser == null) callback();
  }

  // Auth durumunu dinle
  void _initializeAuthState() {
    _authService.user.listen((User? firebaseUser) async {
      _firebaseUser = firebaseUser;
      if (!_authResolved) {
        _authResolved = true;
        notifyListeners();
      }
      if (firebaseUser == null) {
        // Kullanıcı çıkış yaptı
        _currentUser = null;
        _userSubscription?.cancel();
        _userSubscription = null;
        
        // Çıkış callback'ini çağır
        _missedLogin = null;
        _onUserLoggedOut?.call();
        _deleting = false;
      } else {
        // Kullanıcı giriş yaptı, Firestore'dan dinle
        await _listenToUserData(firebaseUser.uid);
        
        // Giriş callback'ini çağır - userId'yi parametre olarak geç
        final cb = _onUserLoggedIn;
        cb == null ? _missedLogin = firebaseUser.uid : cb(firebaseUser.uid);
      }
      notifyListeners();
    });
  }

  // Firestore'dan kullanıcı verilerini gerçek zamanlı dinle
  Future<void> _listenToUserData(String uid) async {
    try {
      // Önceki subscription'ı iptal et
      _userSubscription?.cancel();
      
      // Firestore'da kullanıcı var mı kontrol et
      bool userExists = await _authService.userExistsInFirestore(uid);
      if (!userExists) {
        // Eksik kullanıcı kaydı oluştur
        await _authService.createMissingUserRecord();
      }
      
      // Gerçek zamanlı dinlemeyi başlat
      _userSubscription = _userService.getUserStream(uid).listen(
        (AppUser? user) {
          _currentUser = user;
          notifyListeners();
        },
        onError: (error) {
          _errorMessage = 'Kullanıcı verisi alınırken hata: $error';
          notifyListeners();
        },
      );
    } catch (e) {
      _errorMessage = 'Kullanıcı verisi dinlenirken hata: $e';
      notifyListeners();
    }
  }

  // E-posta ve şifre ile kayıt ol
  Future<bool> signUpWithEmail(String email, String password) async {
    try {
      _setLoading(true);
      _clearError();
      
      lastErrorCode = null;
      UserCredential? result = await _authService.signUpWithEmail(email, password);
      return result != null;
    } on FirebaseAuthException catch (e) {
      lastErrorCode = _codeOf(e);
      _setError(_getAuthErrorMessage(e));
      return false;
    } on FirebaseException catch (e) {
      lastErrorCode = _codeOf(e);
      _setError(_getFirebaseErrorMessage(e));
      return false;
    } catch (e) {
      lastErrorCode = _codeOf(e);
      // Firebase bazen farklı exception türleri fırlatıyor
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('email-already-in-use') || errorString.contains('already in use')) {
        _setError(AppStrings.authEmailAlreadyInUse);
      } else if (errorString.contains('weak-password') || errorString.contains('weak password')) {
        _setError(AppStrings.authWeakPassword);
      } else if (errorString.contains('invalid-email') || errorString.contains('invalid email')) {
        _setError(AppStrings.authInvalidEmail);
      } else if (errorString.contains('network')) {
        _setError(AppStrings.authNetworkError);
      } else {
        _setError(AppStrings.authSignupGenericError);
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // E-posta ve şifre ile giriş yap
  Future<bool> signInWithEmail(String email, String password) async {
    try {
      _setLoading(true);
      _clearError();
      
      lastErrorCode = null;
      UserCredential? result = await _authService.signInWithEmail(email, password);
      return result != null;
    } catch (e) {
      lastErrorCode = _codeOf(e);
      // Tüm hataları yakala ve uygun mesajı göster
      final errorString = e.toString().toLowerCase();
      
      if (errorString.contains('invalid') || 
          errorString.contains('credential') || 
          errorString.contains('incorrect') ||
          errorString.contains('wrong-password') ||
          errorString.contains('malformed')) {
        _setError(AppStrings.authInvalidCredentials);
      } else if (errorString.contains('user-not-found') || errorString.contains('no user')) {
        _setError(AppStrings.authUserNotFound);
      } else if (errorString.contains('too-many-requests')) {
        _setError(AppStrings.authTooManyRequests);
      } else if (errorString.contains('network')) {
        _setError(AppStrings.authNetworkError);
      } else if (errorString.contains('user-disabled')) {
        _setError(AppStrings.authUserDisabled);
      } else {
        _setError(AppStrings.authGenericLoginError);
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Google ile devam et. Vazgeçilirse hata göstermeden false döner.
  Future<bool> signInWithGoogle() async {
    try {
      _setLoading(true);
      _clearError();
      lastErrorCode = null;
      final result = await _authService.signInWithGoogle();
      if (result == null) lastErrorCode = 'cancelled';
      return result != null;
    } on FirebaseAuthException catch (e) {
      lastErrorCode = _codeOf(e);
      _setError(_getAuthErrorMessage(e));
      return false;
    } catch (e) {
      lastErrorCode = _codeOf(e);
      final s = e.toString().toLowerCase();
      if (s.contains('network')) {
        _setError(AppStrings.authNetworkError);
      } else if (s.contains('canceled') || s.contains('cancelled')) {
        // kullanıcı vazgeçti
      } else {
        if (kDebugMode) debugPrint('Google sign-in: $e');
        _setError(AppStrings.authGenericLoginError);
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Çıkış yap
  Future<void> signOut() async {
    try {
      _setLoading(true);
      await _authService.signOut();
    } catch (e) {
      _setError('Çıkış yapılırken hata: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Şifre sıfırlama e-postası gönder
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      _setLoading(true);
      _clearError();
      
      await _authService.sendPasswordResetEmail(email);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e));
      return false;
    } catch (e) {
      _setError('Beklenmeyen bir hata oluştu: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // E-posta doğrulama gönder
  Future<bool> sendEmailVerification() async {
    try {
      await _authService.sendEmailVerification();
      return true;
    } catch (e) {
      _setError('E-posta doğrulama gönderilirken hata: $e');
      return false;
    }
  }

  // Profil güncelle
  Future<bool> updateProfile({String? displayName, String? photoURL}) async {
    try {
      _setLoading(true);
      await _authService.updateProfile(
        displayName: displayName,
        photoURL: photoURL,
      );
      return true;
    } catch (e) {
      _setError('Profil güncellenirken hata: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Şifre değiştir
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      _setLoading(true);
      await _authService.changePassword(currentPassword, newPassword);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e));
      return false;
    } catch (e) {
      _setError('Şifre değiştirilirken hata: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Hesabı sil
  bool get isGoogleOnly => _authService.isGoogleOnly;

  /// Google hesabını yeniden doğrulayıp siler; vazgeçilirse false, hata mesajı yok.
  Future<bool> deleteAccountWithGoogle() async {
    try {
      _setLoading(true);
      _deleting = true;
      final ok = await _authService.deleteAccountWithGoogle();
      if (!ok) _deleting = false;
      return ok;
    } on FirebaseAuthException catch (e) {
      _deleting = false;
      _setError(_getAuthErrorMessage(e));
      return false;
    } catch (e) {
      _deleting = false;
      _setError('Hesap silinirken hata: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteAccount(String password) async {
    try {
      _setLoading(true);
      _deleting = true;
      await _authService.deleteAccount(password);
      return true;
    } on FirebaseAuthException catch (e) {
      _deleting = false;
      _setError(_getAuthErrorMessage(e));
      return false;
    } catch (e) {
      _deleting = false;
      _setError('Hesap silinirken hata: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Kullanıcı tercihlerini güncelle
  Future<bool> updateUserPreferences(Map<String, dynamic> preferences) async {
    if (_currentUser == null) return false;
    
    try {
      await _userService.updateUserPreferences(_currentUser!.uid, preferences);
      return true;
    } catch (e) {
      _setError('Kullanıcı tercihleri güncellenirken hata: $e');
      return false;
    }
  }

  // Bildirim ayarını güncelle
  Future<bool> updateNotificationSettings(bool enabled) async {
    if (_currentUser == null) return false;
    
    try {
      await _userService.updateNotificationSettings(_currentUser!.uid, enabled);
      return true;
    } catch (e) {
      _setError('Bildirim ayarları güncellenirken hata: $e');
      return false;
    }
  }

  // Tema ayarını güncelle
  Future<bool> updateThemePreference(String theme) async {
    if (_currentUser == null) return false;
    
    try {
      await _userService.updateThemePreference(_currentUser!.uid, theme);
      return true;
    } catch (e) {
      _setError('Tema ayarı güncellenirken hata: $e');
      return false;
    }
  }

  // Meditasyon dakikalarını ekle
  Future<bool> addMeditationMinutes(int minutes) async {
    if (_currentUser == null) return false;
    
    try {
      await _userService.addMeditationMinutes(_currentUser!.uid, minutes);
      await _userService.updateStreakDays(_currentUser!.uid);
      return true;
    } catch (e) {
      _setError('Meditasyon istatistikleri güncellenirken hata: $e');
      return false;
    }
  }

  // Favori nefes egzersizi ekle/çıkar
  Future<bool> toggleFavoriteBreathingExercise(String exerciseId) async {
    if (_currentUser == null) return false;
    
    try {
      bool isFavorite = _currentUser!.favoriteBreathingExercises.contains(exerciseId);
      
      if (isFavorite) {
        await _userService.removeFavoriteBreathingExercise(_currentUser!.uid, exerciseId);
      } else {
        await _userService.addFavoriteBreathingExercise(_currentUser!.uid, exerciseId);
      }
      return true;
    } catch (e) {
      _setError('Favori nefes egzersizi güncellenirken hata: $e');
      return false;
    }
  }

  // Favori ses ekle/çıkar
  Future<bool> toggleFavoriteSound(String soundId) async {
    if (_currentUser == null) return false;
    
    try {
      bool isFavorite = _currentUser!.favoriteSounds.contains(soundId);
      
      if (isFavorite) {
        await _userService.removeFavoriteSound(_currentUser!.uid, soundId);
      } else {
        await _userService.addFavoriteSound(_currentUser!.uid, soundId);
      }
      return true;
    } catch (e) {
      _setError('Favori ses güncellenirken hata: $e');
      return false;
    }
  }

  // Tamamlanan journey ekle
  Future<bool> addCompletedJourney(String journeyId) async {
    if (_currentUser == null) return false;
    
    try {
      await _userService.addCompletedJourney(_currentUser!.uid, journeyId);
      return true;
    } catch (e) {
      _setError('Tamamlanan journey eklenirken hata: $e');
      return false;
    }
  }

  // Premium durumunu güncelle
  Future<bool> updatePremiumStatus(bool isPremium, [DateTime? expiryDate]) async {
    if (_currentUser == null) return false;
    
    try {
      await _userService.updatePremiumStatus(_currentUser!.uid, isPremium, expiryDate);
      return true;
    } catch (e) {
      _setError('Premium durumu güncellenirken hata: $e');
      return false;
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  // Firebase Auth hata mesajlarını Türkçe'ye çevir
  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return AppStrings.authUserNotFound;
      case 'wrong-password':
        return AppStrings.authInvalidCredentials;
      case 'email-already-in-use':
        return AppStrings.authEmailAlreadyInUse;
      case 'weak-password':
        return AppStrings.authWeakPassword;
      case 'invalid-email':
        return AppStrings.authInvalidEmail;
      case 'user-disabled':
        return AppStrings.authUserDisabled;
      case 'too-many-requests':
        return AppStrings.authTooManyRequests;
      case 'operation-not-allowed':
        return AppStrings.authGenericLoginError;
      case 'requires-recent-login':
        return AppStrings.authGenericLoginError;
      case 'invalid-credential':
        return AppStrings.authInvalidCredentials;
      case 'INVALID_LOGIN_CREDENTIALS':
        return AppStrings.authInvalidCredentials;
      default:
        return AppStrings.authGenericLoginError;
    }
  }

  // Firebase genel hata mesajlarını Türkçe'ye çevir
  String _getFirebaseErrorMessage(FirebaseException e) {
    switch (e.code) {
      case 'user-not-found':
        return AppStrings.authUserNotFound;
      case 'wrong-password':
        return AppStrings.authInvalidCredentials;
      case 'invalid-credential':
        return AppStrings.authInvalidCredentials;
      case 'INVALID_LOGIN_CREDENTIALS':
        return AppStrings.authInvalidCredentials;
      case 'email-already-in-use':
        return AppStrings.authEmailAlreadyInUse;
      case 'weak-password':
        return AppStrings.authWeakPassword;
      case 'invalid-email':
        return AppStrings.authInvalidEmail;
      case 'too-many-requests':
        return AppStrings.authTooManyRequests;
      default:
        return AppStrings.authGenericLoginError;
    }
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}