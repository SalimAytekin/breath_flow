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
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';

/// Onboarding'den sonra gelen zorunlu hesap ekranı. Hesap oluşturmak için
/// Kullanım Koşulları ve Gizlilik Politikası onayı şarttır. Oturum açılınca
/// uygulama girişi (AppInitializer) ana ekrana geçer.
///
/// Şimdilik yalnızca e-posta; Google ve Apple ile giriş Firebase konsolunda
/// sağlayıcılar açılınca eklenecek (docs/backend/ACCOUNT_FLOW.md).
class AccountGateScreen extends StatefulWidget {
  /// Yalnızca debug derlemede: geliştirme sırasında hesapsız devam etmek için.
  final VoidCallback? onDebugSkip;
  const AccountGateScreen({super.key, this.onDebugSkip});

  @override
  State<AccountGateScreen> createState() => _AccountGateScreenState();
}

class _AccountGateScreenState extends State<AccountGateScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signup = true;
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
  }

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
      _localError = !_emailRe.hasMatch(email)
          ? 'ev.account.invalidEmail'.tr()
          : pass.length < 6
              ? 'ev.account.shortPassword'.tr()
              : (_signup && !_consent)
                  ? 'ev.account.consentNeeded'.tr()
                  : null;
    });
    if (_localError != null) return;
    FocusScope.of(context).unfocus();
    await context.read<BodyProfile>().setMetricsConsent(_metricsConsent);
    if (!mounted) return;
    final ok = _signup ? await auth.signUpWithEmail(email, pass) : await auth.signInWithEmail(email, pass);
    _logAuth('email', ok, auth.lastErrorCode);
  }

  /// Kayıt hunisi: başarılı kayıt/giriş ya da hata kodu (kişisel veri yok).
  void _logAuth(String method, bool ok, String? code) {
    final a = AnalyticsService.instance;
    if (ok) {
      _signup ? a.logSignUp(method) : a.logLogin(method);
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
    await context.read<BodyProfile>().setMetricsConsent(_metricsConsent);
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.signInWithGoogle();
    // Google'da kayıt/giriş ayrımı yok: ekranın o anki sekmesine göre sayılır.
    _logAuth('google', ok, auth.lastErrorCode);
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
    final link = EvenlyText.small.copyWith(color: EvenlyColors.move, fontWeight: FontWeight.w800, decoration: TextDecoration.underline);
    return Theme(
      data: EvenlyTheme.dark,
      child: Scaffold(
        backgroundColor: EvenlyColors.background,
        body: EvBackground(
          child: SafeArea(
            child: AutofillGroup(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 16, EvenlySpace.page, 24),
                children: [
                  SizedBox(
                    height: 170,
                    child: EvArt(EvenlyAssets.onboardingHero,
                        fallbackIcon: Icons.person_rounded, radius: BorderRadius.circular(EvenlySpace.radiusCard)),
                  ),
                  const SizedBox(height: 22),
                  Text(_signup ? 'ev.account.title'.tr() : 'ev.account.loginTitle'.tr(), style: EvenlyText.title),
                  const SizedBox(height: 8),
                  Text('ev.account.sub'.tr(), style: EvenlyText.body),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      EvChip('ev.account.signupTab'.tr(), selected: _signup, onTap: () => _mode(true)),
                      const SizedBox(width: 8),
                      EvChip('ev.account.loginTab'.tr(), selected: !_signup, onTap: () => _mode(false)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    style: EvenlyText.body.copyWith(color: EvenlyColors.text),
                    decoration: _field('ev.account.email'.tr(), Icons.mail_outline_rounded),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _password,
                    obscureText: _obscure,
                    autofillHints: [_signup ? AutofillHints.newPassword : AutofillHints.password],
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    style: EvenlyText.body.copyWith(color: EvenlyColors.text),
                    decoration: _field(
                      'ev.account.password'.tr(),
                      Icons.lock_outline_rounded,
                      hint: _signup ? 'ev.account.passwordHint'.tr() : null,
                      suffix: IconButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: EvenlyColors.textMuted),
                        tooltip: 'ev.account.showPassword'.tr(),
                      ),
                    ),
                  ),
                  if (!_signup)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: auth.isLoading ? null : _forgot,
                        child: Text('ev.account.forgot'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.move)),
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
                              activeColor: EvenlyColors.move,
                              checkColor: EvenlyColors.onMove,
                              onChanged: (v) => setState(() => _consent = v ?? false),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text.rich(
                                  TextSpan(style: EvenlyText.small.copyWith(color: EvenlyColors.textBody), children: [
                                    TextSpan(text: 'ev.account.consent1'.tr()),
                                    TextSpan(
                                        text: 'ev.account.terms'.tr(),
                                        style: link,
                                        recognizer: TapGestureRecognizer()..onTap = () => showTermsOfUseDialog(context)),
                                    TextSpan(text: 'ev.account.consent2'.tr()),
                                    TextSpan(
                                        text: 'ev.account.privacy'.tr(),
                                        style: link,
                                        recognizer: TapGestureRecognizer()..onTap = () => showPrivacyPolicyDialog(context)),
                                    TextSpan(text: 'ev.account.consent3'.tr()),
                                  ]),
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
                            activeColor: EvenlyColors.move,
                            checkColor: EvenlyColors.onMove,
                            onChanged: (v) => setState(() => _metricsConsent = v ?? false),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text('ev.account.metricsConsent'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 10),
                    Text(error, style: EvenlyText.small.copyWith(color: EvenlyColors.danger)),
                  ],
                  if (_info != null) ...[
                    const SizedBox(height: 10),
                    Text(_info!, style: EvenlyText.small.copyWith(color: EvenlyColors.move)),
                  ],
                  const SizedBox(height: 18),
                  EvButton(
                    _signup ? 'ev.account.submitSignup'.tr() : 'ev.account.submitLogin'.tr(),
                    onPressed: auth.isLoading ? null : _submit,
                  ),
                  const SizedBox(height: 16),
                  Row(children: [
                    const Expanded(child: Divider(color: EvenlyColors.line)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('ev.account.or'.tr(), style: EvenlyText.small),
                    ),
                    const Expanded(child: Divider(color: EvenlyColors.line)),
                  ]),
                  const SizedBox(height: 16),
                  _GoogleButton(onPressed: auth.isLoading ? null : _google),
                  if (auth.isLoading) ...[
                    const SizedBox(height: 14),
                    const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))),
                  ],
                  if (kDebugMode && widget.onDebugSkip != null) ...[
                    const SizedBox(height: 10),
                    EvButton('ev.account.debugSkip'.tr(), kind: EvButtonKind.ghost, onPressed: widget.onDebugSkip),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _field(String label, IconData icon, {String? hint, Widget? suffix}) => InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: EvenlyColors.textMuted),
        suffixIcon: suffix,
        filled: true,
        fillColor: EvenlyColors.surface,
        labelStyle: EvenlyText.caption,
        hintStyle: EvenlyText.small,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(EvenlySpace.radiusTile), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(EvenlySpace.radiusTile), borderSide: const BorderSide(color: EvenlyColors.line)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(EvenlySpace.radiusTile), borderSide: const BorderSide(color: EvenlyColors.move)),
      );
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
            Text('ev.account.google'.tr(), style: EvenlyText.bodyStrong.copyWith(color: const Color(0xFF1F1F1F))),
          ],
        ),
      ),
    );
  }
}
