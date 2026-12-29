/// Evdeki ağırlıklar: kiloları baştan ayarlayabilmek için bir kez sorulur.
library;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import 'home_weights_form.dart';

/// Antrenmanlarda daha önce kullanılan dambıllar: soruda seçili gelir.
List<double> usedDumbbells(BuildContext context) {
  final library = context.read<BodyContent>().exercises;
  return context.read<BodyProgress>().recentLoads(where: (id) => library[id]?.equipment.contains(Equipment.dumbbell) ?? false)..sort();
}

/// Kişinin bütün dambıl kiloları; kaydetmeden kapatılırsa null. Tek, çift ya da ayarlanabilir
/// oluşu profile burada yazılır, kiloları çağıran yazar.
Future<List<double>?> showDumbbellSheet(BuildContext context, {required String lang, List<double> selected = const []}) async {
  final profile = context.read<BodyProfile>();
  final kind = HomeDumbbells(owned: selected, range: profile.dumbbellRange, count: profile.dumbbellCount);
  final v = await showEvSheet<List<double>>(
    context,
    title: 'ev.home.title'.tr(),
    subtitle: 'ev.load.ownSub'.tr(),
    builder:
        (_) => StatefulBuilder(
          builder:
              (context, set) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(child: SingleChildScrollView(child: HomeDumbbellForm(value: kind, lang: lang, asksCount: true, onChanged: () => set(() {})))),
                  const SizedBox(height: 14),
                  EvButton('ev.common.save'.tr(), onPressed: kind.valid ? () => Navigator.of(context).pop(kind.loads) : null),
                ],
              ),
        ),
  );
  if (v != null) await profile.setDumbbellKind(count: kind.count, range: kind.range);
  return v;
}

/// Boş barın kilosu; kapatılırsa null, bilmiyorsa 0.
Future<double?> showBarSheet(BuildContext context, {required String lang}) => showEvSheet<double>(
  context,
  title: 'ev.home.bar'.tr(),
  subtitle: 'ev.home.barSub'.tr(),
  builder: (c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: BarChips(value: null, lang: lang, onChanged: (kg) => Navigator.of(c).pop(kg))),
);
