import 'package:easy_localization/easy_localization.dart';

import '../../../data/sounds_loader.dart';
import '../../../models/sound_item.dart';
import 'saved_mixes.dart';

/// Hazır karışım: birbirine yakışan iki üç ses ve seviyeleri. Kapak, ilk sesin
/// görselidir. İçinde Premium ses varsa karışım da Premium'dur.
class ReadyMix {
  final String id;

  /// ses id → seviye (0–1); ilk ses öne çıkandır.
  final Map<String, double> volumes;
  const ReadyMix(this.id, this.volumes);

  String get name => 'ev.readyMix.$id'.tr();

  List<SoundItem> get sounds => [for (final s in volumes.keys) SoundsLoader.findById(s)].whereType<SoundItem>().toList();
  String get imagePath => sounds.isEmpty ? '' : sounds.first.imagePath;
  bool get isPremium => sounds.any((s) => s.isPremium);

  /// "Hafif yağmur + Kafe"
  String get parts => sounds.map((s) => s.name).join(' + ');

  SavedMix toMix() => SavedMix(id: 'ready_$id', name: name, volumes: volumes, savedAt: DateTime(2026));

  /// Ücretsizler önce: ilk dokunuş kilide çarpmaz.
  static const all = [
    ReadyMix('rainyCafe', {'light_rain': 0.75, 'cafe': 0.35}),
    ReadyMix('campNight', {'campfire': 0.75, 'night_crickets': 0.4, 'river': 0.2}),
    ReadyMix('forestStream', {'forest': 0.6, 'river': 0.5}),
    ReadyMix('stormTent', {'rain_on_tent': 0.8, 'thunder': 0.35}),
    ReadyMix('seaPiano', {'ocean': 0.55, 'piano': 0.6}),
    ReadyMix('nightTrain', {'train': 0.6, 'heavy_rain': 0.4}),
    ReadyMix('deepCalm', {'tibetan_bowls': 0.55, 'ocean': 0.35}),
  ];
}
