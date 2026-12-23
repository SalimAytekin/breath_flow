import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';

import '../../core/analytics/analytics_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/legal_dialogs.dart';
import '../assets/evenly_assets.dart';
import '../glass/evenly_glass.dart';
import '../premium/intro_paywall.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Hesap ekranının misafire neden açıldığı; başlık ve olaydaki kaynak buna göre.
enum AccountPrompt {
  /// İlk antrenmanın sonucunda öneri; ertelenebilir.
  firstResult('first_result'),

  /// Sonraki antrenmanı başlatırken; ertelenirse antrenman başlamaz.
  nextWorkout('next_workout'),
  paywall('paywall'),
  profile('profile');

  final String id;
  const AccountPrompt(this.id);
}

/// Hesap oluşturma ve giriş. Hesap oluşturmak için Kullanım Koşulları ve
/// Gizlilik Politikası onayı şarttır. Oturum açılınca uygulama girişi
/// (AppInitializer) cihazdaki kaydı hesaba bağlar (AccountSync).
/// Akış: docs/backend/ACCOUNT_FLOW.md.
class AccountGateScreen extends StatefulWidget {
  /// Yalnızca debug derlemede: geliştirme sırasında hesapsız devam etmek için.
  final VoidCallback? onDebugSkip;

  /// "Giriş yap" sekmesiyle açılır ("Hesabım var", çıkıştan sonra).
  final bool login;

  /// Kök ekranken geri ok: çıkıştan sonra baştan başlamak.
  final VoidCallback? onBack;

  /// Misafire öneri: nedenine göre başlık ve "Şimdi değil".
  final AccountPrompt? prompt;
  const AccountGateScreen({super.key, this.prompt, this.onDebugSkip, this.login = false, this.onBack});

  @override
  State<AccountGateScreen> createState() => _AccountGateScreenState();
}

class _AccountGateScreenState extends State<AccountGateScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  late bool _signup = !widget.login;
  bool _consent = false;

  /// Vücut bilgilerinin hesapta saklanmasına açık rıza: isteğe bağlı, boş başlar.
  bool _metricsConsent = false;
  bool _obscure = true;
  String? _localError;
  String? _info;

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreenView('account_gate');
    IntroPaywall.accountStepSeen = true;
    if (widget.prompt case final p?) AnalyticsService.instance.logEvent('account_prompt_shown', {'source': p.id});
  }

  bool _signedIn = false;

  /// "Şimdi değil", geri oku ya da sistem geri: hesap ertelendi.
  void _postponed() {
    if (_signedIn) return;
    if (widget.prompt case final p?) AnalyticsService.instance.logEvent('account_prompt_postponed', {'source': p.id});
  }

  (String, String) get _texts => switch (widget.prompt) {
    AccountPrompt.firstResult when _signup => ('ev.account.saveTitle', 'ev.account.saveSub'),
    AccountPrompt.nextWorkout when _signup => ('ev.account.nextTitle', 'ev.account.nextSub'),
    _ => (_signup ? 'ev.account.title' : 'ev.account.loginTitle', 'ev.account.sub'),
  };

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    final email = _email.text.trim();
    final pass = _password.text;
    setState(() {
      _info = null;
      _localError =
          !_emailRe.hasMatch(email)
              ? 'ev.account.invalidEmail'.tr()
              : pass.length < 6
              ? 'ev.account.shortPassword'.tr()
              : (_signup && !_consent)
              ? 'ev.account.consentNeeded'.tr()
              : null;
    });
    if (_localError != null) return;
    FocusScope.of(context).unfocus();
    _passConsent();
    final ok = _signup ? await auth.signUpWithEmail(email, pass) : await auth.signInWithEmail(email, pass);
    _done('email', ok, auth.lastErrorCode, created: _signup);
  }

  /// Kayıt hunisi: başarılı kayıt/giriş ya da hata kodu (kişisel veri yok).
  void _logAuth(String method, bool ok, String? code, {required bool created}) {
    final a = AnalyticsService.instance;
    if (ok) {
      if (created) {
        a.logSignUp(method);
        a.logEvent('account_created', {'method': method, 'source': widget.prompt?.id ?? 'direct'});
      } else {
        a.logLogin(method);
      }
    } else {
      a.logEvent('auth_failed', {'method': method, 'mode': _signup ? 'signup' : 'login', 'code': code ?? 'unknown'});
    }
  }

  Future<void> _google() async {
    if (_signup && !_consent) {
      setState(() => _localError = 'ev.account.consentNeeded'.tr());
      return;
    }
    setState(() {
      _localError = null;
      _info = null;
    });
    _passConsent();
    final auth = context.read<AuthProvider>();
    final ok = await auth.signInWithGoogle();
    // Google'da kayıt/giriş ayrımı ekranda yok: hesabın şimdi açılıp açılmadığına bakılır.
    _done('google', ok, auth.lastErrorCode, created: ok && auth.isNewAccount);
  }

  /// İşaretlenen rıza, hesap belli olunca uygulanır. İşaretlenmemesi geri alma
  /// değildir: hesapta daha önce verilmiş rıza ve ölçüler olduğu gibi kalır.
  void _passConsent() => context.read<BodyProfile>().pendingMetricsConsent = _metricsConsent;

  void _done(String method, bool ok, String? code, {required bool created}) {
    if (ok) _signedIn = true;
    _logAuth(method, ok, code, created: created);
    // Başka bir ekranın üstünde açıldıysa kapanır; açılış ekranı devam ettirir.
    if (ok && mounted && Navigator.of(context).canPop()) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    if (!_emailRe.hasMatch(email)) {
      setState(() => _localError = 'ev.account.invalidEmail'.tr());
      return;
    }
    final ok = await context.read<AuthProvider>().sendPasswordResetEmail(email);
    if (mounted && ok) setState(() => _info = 'ev.account.resetSent'.tr());
  }

  void _mode(bool signup) => setState(() {
    _signup = signup;
    _localError = null;
    _info = null;
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final error = _localError ?? auth.errorMessage;
    final link = GlassType.strong(14).copyWith(color: GlassColors.mintText, decoration: TextDecoration.underline);
    return PopScope(
      canPop: widget.onBack == null,
      onPopInvokedWithResult: (popped, _) {
        popped ? _postponed() : widget.onBack?.call();
      },
      child: EvPage(
        title: '',
        showBack: widget.onBack != null || Navigator.of(context).canPop(),
        behindBar: true,
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 28),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              EvSceneHeader(
                EvenlyAssets.onboardingHero.path,
                height: EvSceneHeader.fit(context, share: 0.36, max: 330),
                alignment: const Alignment(0, -0.8),
                textFrom: 0.68,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WordText(_texts.$1.tr(), style: GlassType.hero),
                    const SizedBox(height: 6),
                    Text(_texts.$2.tr(), style: GlassType.body.copyWith(fontSize: 16)),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        EvChip('ev.account.signupTab'.tr(), selected: _signup, onTap: () => _mode(true)),
                        EvChip('ev.account.loginTab'.tr(), selected: !_signup, onTap: () => _mode(false)),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      style: GlassType.body.copyWith(fontSize: 16, color: EvenlyColors.text),
                      decoration: _field('ev.account.email'.tr(), Icons.mail_outline_rounded),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      obscureText: _obscure,
                      autofillHints: [_signup ? AutofillHints.newPassword : AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      style: GlassType.body.copyWith(fontSize: 16, color: EvenlyColors.text),
                      decoration: _field(
                        'ev.account.password'.tr(),
                        Icons.lock_outline_rounded,
                        hint: _signup ? 'ev.account.passwordHint'.tr() : null,
                        suffix: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: GlassColors.textSoft),
                          tooltip: 'ev.account.showPassword'.tr(),
                        ),
                      ),
                    ),
                    if (!_signup)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: auth.isLoading ? null : _forgot,
                          child: Text('ev.account.forgot'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
                        ),
                      ),
                    if (_signup) ...[
                      const SizedBox(height: 14),
                      Semantics(
                        checked: _consent,
                        child: InkWell(
                          onTap: () => setState(() => _consent = !_consent),
                          borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: _consent,
                                activeColor: GlassColors.mint,
                                checkColor: GlassColors.onMint,
                                onChanged: (v) => setState(() => _consent = v ?? false),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 13),
                                  child: WordText.rich(
                                    TextSpan(
                                      style: GlassType.body.copyWith(fontSize: 14),
                                      children: [
                                        TextSpan(text: 'ev.account.consent1'.tr()),
                                        TextSpan(
                                          text: 'ev.account.terms'.tr(),
                                          style: link,
                                          recognizer: TapGestureRecognizer()..onTap = () => showTermsOfUseDialog(context),
                                        ),
                                        TextSpan(text: 'ev.account.consent2'.tr()),
                                        TextSpan(
                                          text: 'ev.account.privacy'.tr(),
                                          style: link,
                                          recognizer: TapGestureRecognizer()..onTap = () => showPrivacyPolicyDialog(context),
                                        ),
                                        TextSpan(text: 'ev.account.consent3'.tr()),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Semantics(
                      checked: _metricsConsent,
                      child: InkWell(
                        onTap: () => setState(() => _metricsConsent = !_metricsConsent),
                        borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: _metricsConsent,
                              activeColor: GlassColors.mint,
                              checkColor: GlassColors.onMint,
                              onChanged: (v) => setState(() => _metricsConsent = v ?? false),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 13),
                                child: Text('ev.account.metricsConsent'.tr(), style: GlassType.body.copyWith(fontSize: 14)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (error != null) ...[const SizedBox(height: 10), Text(error, style: GlassType.strong(14).copyWith(color: EvenlyColors.danger))],
                    if (_info != null) ...[
                      const SizedBox(height: 10),
                      Text(_info!, style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
                    ],
                    const SizedBox(height: 18),
                    EvButton(_signup ? 'ev.account.submitSignup'.tr() : 'ev.account.submitLogin'.tr(), onPressed: auth.isLoading ? null : _submit),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(child: Divider(color: Color(0x33EDF5EF))),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('ev.account.or'.tr(), style: GlassType.soft)),
                        const Expanded(child: Divider(color: Color(0x33EDF5EF))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _GoogleButton(onPressed: auth.isLoading ? null : _google),
                    if (auth.isLoading) ...[
                      const SizedBox(height: 14),
                      const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))),
                    ],
                    if (widget.prompt != null) ...[
                      const SizedBox(height: 8),
                      EvTextButton('ev.account.later'.tr(), onPressed: () => Navigator.of(context).maybePop()),
                    ],
                    if (kDebugMode && widget.onDebugSkip != null) ...[
                      const SizedBox(height: 10),
                      EvButton('ev.account.debugSkip'.tr(), kind: EvButtonKind.ghost, onPressed: widget.onDebugSkip),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _field(String label, IconData icon, {String? hint, Widget? suffix}) =>
      evFieldDecoration(label: label, icon: icon, hint: hint, suffix: suffix);
}

/// "Google ile devam et": Google marka yönergelerine yakın açık düğme.
class _GoogleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const _GoogleButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: EvenlySpace.buttonHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1F1F1F),
          side: const BorderSide(color: Color(0xFF747775)),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/evenly/brand/google_g.png', width: 20, height: 20),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                'ev.account.google'.tr(),
                style: GlassType.strong(16).copyWith(color: const Color(0xFF1F1F1F), height: 1.2),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
