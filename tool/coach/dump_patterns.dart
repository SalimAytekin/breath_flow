// Koç tanımlarının desen türlerini (tekrar, sırayla sağ/sol, tutuş...) görsel
// listesi üreticisi için dışa aktarır.
// Çalıştır: dart run tool/coach/dump_patterns.dart  →  tool/content/coach_patterns.json
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/coach/engine/specs/specs.dart';

void main() {
  final out = {for (final e in CoachSpecs.all.entries) e.key: e.value.pattern.runtimeType.toString()};
  final sorted = Map.fromEntries(out.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
  File('tool/content/coach_patterns.json').writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(sorted)}\n');
  stdout.writeln('${sorted.length} patterns');
}
