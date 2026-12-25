import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/core/storage/device_only_store.dart';
import 'package:breathe_flow/core/storage/local_owner.dart';
import 'package:breathe_flow/evenly/progress/photos/photo_camera.dart';
import 'package:breathe_flow/evenly/progress/photos/progress_photos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Testlerin "kullanıcı fotoğrafı": uygulamanın kendi stüdyo kareleri (gerçek
/// kişi fotoğrafı değildir). Eski ve yeni çekim ayırt edilsin diye farklı kareler.
const _old = {PhotoPose.front: 'jumping_jack_b', PhotoPose.side: 'hip_hinge_drill_b', PhotoPose.back: 'scapular_retraction_b'};
const _new = {PhotoPose.front: 'step_jack_b', PhotoPose.side: 'squat_b', PhotoPose.back: 'scapular_retraction'};

String _picture(PhotoPose p, {bool old = false}) => 'assets/evenly/exercises/${(old ? _old : _new)[p]}.webp';

/// Geçici klasörde, (duruş, kaç gün önce) listesiyle dolu bir depo kurar.
ProgressPhotos photoStore(List<(PhotoPose, int)> shots, {String owner = LocalOwner.guest}) {
  final dir = Directory.systemTemp.createTempSync('evenly_photos');
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    ProgressPhotos.instance = ProgressPhotos();
    DeviceOnlyStore.resetForTest();
  });
  final folder = Directory('${dir.path}/${ProgressPhotos.folder}')..createSync();
  final now = DateTime.now(), list = <ProgressPhoto>[];
  for (final (i, (pose, days)) in shots.indexed) {
    final p = ProgressPhoto(id: '${1000 + i}', pose: pose, at: now.subtract(Duration(days: days, minutes: i)), owner: owner);
    File(_picture(pose, old: days > 20)).copySync('${folder.path}/${p.id}.jpg');
    list.add(p);
  }
  DeviceOnlyStore.resetForTest(memoryStore: {if (list.isNotEmpty) '${ProgressPhotos.indexFile}.json': jsonEncode([for (final p in list) p.toJson()])});
  return ProgressPhotos.instance = ProgressPhotos()..testDir = dir;
}

/// Kamerasız kamera: önizleme yerine duran bir kare, çekimde dosya kopyası.
class FakePhotoCamera extends PhotoCamera {
  final bool works;
  final bool captures;
  FakePhotoCamera({this.works = true, this.captures = true});

  final calls = <String>[];

  @override
  Future<bool?> start({required bool front}) async {
    calls.add(front ? 'front' : 'back');
    return works ? front : null;
  }

  @override
  Future<bool> capture(String path) async {
    calls.add('capture');
    if (captures) File(_picture(PhotoPose.front)).copySync(path);
    return captures;
  }

  @override
  Future<void> stop() async => calls.add('stop');

  @override
  Widget preview(BuildContext context, VoidCallback onReady) => _Preview(onReady);
}

class _Preview extends StatefulWidget {
  final VoidCallback onReady;
  const _Preview(this.onReady);
  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onReady());
  }

  @override
  Widget build(BuildContext context) => Transform.flip(flipX: true, child: Image.asset(_picture(PhotoPose.front), fit: BoxFit.cover));
}
