import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/body_regions.dart';
import 'package:breathe_flow/features/body/domain/library_search.dart';
import 'package:breathe_flow/features/coach/application/coach_support.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:flutter_test/flutter_test.dart';

/// UX V2 §5: arama sırası ve filtrelerin korunması.
void main() {
  late BodyContent content;
  setUpAll(() {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    content = BodyContent.fromData(p.$1, p.$2);
  });
  setUp(() => CoachLauncher.debugPlatform = 'android');
  tearDown(() => CoachLauncher.debugPlatform = null);

  test('"Squat" araması temel Squat ile başlar (TR, EN, DE, ES)', () {
    for (final lang in ['tr', 'en', 'de', 'es']) {
      final r = searchLibrary(content.exerciseList, const LibraryFilter(), 'Squat', lang);
      expect(r, isNotEmpty, reason: lang);
      expect(r.first.id, 'squat', reason: '$lang: ${r.take(3).map((e) => e.id)}');
    }
  });

  test('tam yerel ad küçük/büyük harf ve Türkçe karakterden bağımsız ilk sırada', () {
    final squat = content.exercise('squat')!;
    final r = searchLibrary(content.exerciseList, const LibraryFilter(), squat.name.of('tr').toUpperCase(), 'tr');
    expect(r.first.id, 'squat');
  });

  test('filtreler aramada sessizce aşılmaz ve gizlenen sonuç sayılır', () {
    const f = LibraryFilter(gear: Equipment.dumbbell);
    final r = searchLibrary(content.exerciseList, f, 'squat', 'en');
    expect(r.every((e) => e.equipment.contains(Equipment.dumbbell)), isTrue);
    expect(r.any((e) => e.id == 'squat'), isFalse);
    expect(hiddenByFilters(content.exerciseList, f, 'squat', 'en'), greaterThan(0));
    expect(hiddenByFilters(content.exerciseList, const LibraryFilter(), 'squat', 'en'), 0);
  });

  test('seviye filtresi ve kamera filtresi tek kaynağa uyar', () {
    final lvl = searchLibrary(content.exerciseList, const LibraryFilter(level: 1), '', 'tr');
    expect(lvl, isNotEmpty);
    expect(lvl.every((e) => e.level == 1), isTrue);
    final cam = searchLibrary(content.exerciseList, const LibraryFilter(cameraOnly: true), '', 'tr');
    expect(cam.every((e) => coachSupportOf(e) == CoachSupport.available), isTrue);
    expect(cam.any((e) => e.id == 'chin_tuck'), isFalse);
  });

  test('nefes egzersizleri Body kütüphanesinde listelenmez', () {
    final all = searchLibrary(content.exerciseList, const LibraryFilter(), '', 'tr');
    expect(all.any((e) => e.isBreathing), isFalse);
  });

  test('bölge adıyla arama: arka omuz Omuz ve Sırt\'ta, bel Sırt\'ta; adı eşleşen önde', () {
    const regions = {BodyRegion.shoulders: 'Omuz', BodyRegion.back: 'Sırt', BodyRegion.biceps: 'Biceps', BodyRegion.quads: 'Ön bacak'};
    List<Exercise> find(String q) => searchLibrary(content.exerciseList, const LibraryFilter(), q, 'tr', regions: regions);
    final rear = content.exerciseList.where(rearDeltsOnly), low = content.exerciseList.where((e) => e.primaryMuscles.contains('lower_back'));
    expect(find('omuz'), containsAll(rear));
    expect(find('sırt'), containsAll([...rear, ...low]));
    expect(find('bacak'), containsAll(content.exerciseList.where((e) => regionsOf(e).contains(BodyRegion.quads))));
    final named = find('omuz').map((e) => nameMatchRank(e, 'tr', 'omuz') == null).toList();
    expect(named.skipWhile((tagged) => !tagged).every((tagged) => tagged), isTrue);
    expect(find('zzzz'), isEmpty);
  });

  test('favoriler süzgeçtir: sayı gerçek listeden, diğer süzgeçlerle birlikte', () {
    const f = LibraryFilter(only: {'squat', 'plank', 'breath_box'});
    expect(f.any, isTrue);
    expect(searchLibrary(content.exerciseList, f, '', 'tr').map((e) => e.id).toSet(), {'squat', 'plank'});
    expect(searchLibrary(content.exerciseList, const LibraryFilter(only: {}), '', 'tr'), isEmpty);
  });
}
