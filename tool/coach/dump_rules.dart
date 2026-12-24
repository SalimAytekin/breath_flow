// Aile tabanlı koç kurallarını fizyo incelemesi için tablo olarak yazar.
// Çalıştır: dart run tool/coach/dump_rules.dart  →  docs/coach/FAMILY_RULES.md
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/coach/engine/movement_spec.dart';
import 'package:breathe_flow/features/coach/engine/specs/families.dart';

String n(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

String pattern(RepPattern p) => switch (p) {
      CyclicPattern() => 'Tekrar · `${p.metric}` ${n(p.rest)} → ${n(p.target)}${p.good != null ? ' (iyi: ${n(p.good!)})' : ''}${p.targetIsLower ? ' (hedef küçük)' : ''}',
      AlternatingHoldPattern() => 'Sağ/sol tutuş · `${p.metric}` giriş ${n(p.enter)}, çıkış ${n(p.exit)}, ${p.holdMs} ms',
      HoldPattern() => 'Tutuş · `${p.metric}` ${n(p.min)}–${n(p.max)} (tolerans ${p.graceMs} ms)',
      AlternatingCyclicPattern() => 'Sırayla sağ/sol · `${p.metric}` dinlenme ${n(p.rest)}, hedef ${n(p.target)}',
      ActivityPattern() => 'Hareket izleme · `${p.metric}` genlik ≥ ${n(p.minRange)} gövde, ${p.idleMs} ms durunca uyarı',
      _ => p.runtimeType.toString(),
    };

String faults(MovementSpec s) => s.faults.isEmpty
    ? '—'
    : s.faults.map((f) => '`${f.id}`: `${f.metric}` ${f.above ? '>' : '<'} ${n(f.threshold)}${f.relative ? ' (kalibrasyona göre)' : ''}').join('<br>');

void main() {
  final names = {
    for (final e in (jsonDecode(File('assets/content/body/exercises.json').readAsStringSync()) as List).cast<Map<String, dynamic>>())
      e['id'] as String: (e['name'] as Map)['tr'] as String
  };
  final byTier = <CoachTier, List<MovementSpec>>{};
  for (final s in CoachFamilies.byExercise.values) {
    byTier.putIfAbsent(tierOf(s), () => []).add(s);
  }
  const tierTitle = {
    CoachTier.form: 'Form ipuçlu sayım',
    CoachTier.count: 'Yalnız sayım',
    CoachTier.hold: 'Tutuş süresi',
    CoachTier.presence: 'Hareket/varlık izleme',
  };
  final b = StringBuffer()
    ..writeln('# Aile Tabanlı Koç Kuralları (otomatik)')
    ..writeln()
    ..writeln('> `dart run tool/coach/dump_rules.dart` ile `lib/features/coach/engine/specs/families.dart` dosyasından üretilir; elle düzenleme.')
    ..writeln('> Eşikler ÖN DEĞERDİR: gerçek kişilerle doğrulanana kadar tüm hareketler **beta**. Açılar derece; mesafeler boy oranı.')
    ..writeln()
    ..writeln('Toplam ${CoachFamilies.byExercise.length} hareket. Eski elle yazılmış tanımlar (squat, boyun yana eğme, sandalyeden kalkma) için `MOVEMENT_RULES.md`.')
    ..writeln();
  for (final t in CoachTier.values) {
    final list = (byTier[t] ?? [])..sort((a, b) => a.id.compareTo(b.id));
    if (list.isEmpty) continue;
    b
      ..writeln('## ${tierTitle[t]} (${list.length})')
      ..writeln()
      ..writeln('| Hareket | Açı | Desen | Form kuralları | Fizyo notu |')
      ..writeln('|---|---|---|---|---|');
    for (final s in list) {
      final view = s.view == CameraView.side ? 'yandan' : 'önden';
      b.writeln('| ${names[s.id] ?? s.id} (`${s.id}`)${s.lying ? ' · yerde' : ''} | $view | ${pattern(s.pattern)} | ${faults(s)} | |');
    }
    b.writeln();
  }
  File('docs/coach/FAMILY_RULES.md').writeAsStringSync(b.toString());
  stdout.writeln('${CoachFamilies.byExercise.length} kural yazıldı');
}
