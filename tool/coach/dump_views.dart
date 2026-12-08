// Koç tanımlarının kamera açılarını içerik üreticisi için dışa aktarır.
// Çalıştır: dart run tool/coach/dump_views.dart  →  tool/content/coach_views.json
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/coach/engine/specs/families.dart';

void main() {
  final views = {for (final e in CoachFamilies.byExercise.entries) e.key: e.value.view.name};
  final sorted = Map.fromEntries(views.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
  File('tool/content/coach_views.json').writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(sorted)}\n');
  stdout.writeln('${sorted.length} views');
}
