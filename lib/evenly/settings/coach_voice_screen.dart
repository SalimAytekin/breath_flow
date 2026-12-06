import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../features/body/application/evenly_voice.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';

/// "Koç sesi": telefondaki seslerden birini dinleyip seçme. Seçim dil başına saklanır.
class CoachVoiceScreen extends StatefulWidget {
  const CoachVoiceScreen({super.key});

  @override
  State<CoachVoiceScreen> createState() => _CoachVoiceScreenState();
}

class _CoachVoiceScreenState extends State<CoachVoiceScreen> {
  final _voice = EvenlyVoice();
  List<VoiceOption>? _options;
  String? _selected; // null: telefon varsayılanı
  late String _lang;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _lang = context.locale.languageCode;
    _load();
  }

  Future<void> _load() async {
    await _voice.init(_lang);
    final opts = await _voice.voices();
    final saved = await EvenlyVoice.savedChoice(_lang);
    if (!mounted) return;
    setState(() {
      _options = opts;
      _selected = resolveVoice(opts, saved, _lang)?.name;
    });
  }

  bool _isRecommended(VoiceOption o) {
    final id = EvenlyVoice.defaultVoiceIds[_lang];
    return id != null && o.name.startsWith(id);
  }

  Future<void> _choose(VoiceOption? v) async {
    setState(() => _selected = v?.name);
    await EvenlyVoice.saveChoice(_lang, v);
    await _voice.useVoice(v);
    await _voice.say('ev.voice.sample'.tr());
  }

  @override
  void dispose() {
    _voice.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final opts = _options;
    return EvPage(
      title: 'ev.voice.title'.tr(),
      glow: EvenlyColors.coach,
      child: opts == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text('ev.voice.intro'.tr(), style: EvenlyText.body),
                const SizedBox(height: 16),
                _VoiceTile(
                  label: 'ev.voice.default'.tr(),
                  detail: 'ev.voice.defaultDetail'.tr(),
                  selected: _selected == null,
                  onTap: () => _choose(null),
                ),
                for (var i = 0; i < opts.length; i++) ...[
                  const SizedBox(height: 10),
                  _VoiceTile(
                    label: 'ev.voice.n'.tr(args: ['${i + 1}']),
                    // Google seslerinin insan adı yok (yalnız "tr-tr-x-cfs" gibi kodlar);
                    // ürün sahibi teknik "internetsiz" notunu istemedi, yalnız uyarı gerekeni gösterilir.
                    detail: [
                      if (_isRecommended(opts[i])) 'ev.voice.recommended'.tr(),
                      if (opts[i].online) 'ev.voice.online'.tr(),
                    ].join(' · '),
                    selected: _selected == opts[i].name,
                    onTap: () => _choose(opts[i]),
                  ),
                ],
                if (opts.isEmpty) ...[
                  const SizedBox(height: 16),
                  Text('ev.voice.none'.tr(), style: EvenlyText.caption),
                ],
                const SizedBox(height: 20),
                Text('ev.voice.hint'.tr(), style: EvenlyText.caption),
              ],
            ),
    );
  }
}

class _VoiceTile extends StatelessWidget {
  final String label;
  final String detail;
  final bool selected;
  final VoidCallback onTap;
  const _VoiceTile({required this.label, required this.detail, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: EvCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        borderColor: selected ? EvenlyColors.coach : null,
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: selected ? EvenlyColors.coach : EvenlyColors.textMuted),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: EvenlyText.subheading),
                  if (detail.isNotEmpty) const SizedBox(height: 2),
                  if (detail.isNotEmpty) Text(detail, style: EvenlyText.caption),
                ],
              ),
            ),
            const Icon(Icons.play_circle_outline_rounded, color: EvenlyColors.textMuted),
          ],
        ),
      ),
    );
  }
}
