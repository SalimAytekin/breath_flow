import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../glass/evenly_glass.dart';
import 'mixer_sheet.dart';
import 'saved_mixes.dart';

/// Karışımın işlemleri üç noktanın ardında: silme her satırda göz önünde
/// durmaz ve yanlışlıkla dokunulmaz.
class MixMenu extends StatelessWidget {
  final SavedMix mix;
  const MixMenu({super.key, required this.mix});

  @override
  Widget build(BuildContext context) => PopupMenuButton<VoidCallback>(
    icon: const Icon(Icons.more_vert_rounded, size: 22, color: GlassColors.textSoft),
    color: const Color(0xFF24322A),
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0x2EEDF7F0))),
    onSelected: (run) => run(),
    itemBuilder:
        (_) => [
          _item(Icons.play_arrow_rounded, 'ev.sound.play'.tr(), () => openSavedMixWithFeedback(context, mix)),
          _item(Icons.delete_outline_rounded, 'ev.sound.deleteMix'.tr(), () => SavedMixStore.instance.remove(mix.id)),
        ],
  );

  static PopupMenuItem<VoidCallback> _item(IconData icon, String text, VoidCallback run) => PopupMenuItem(
    value: run,
    child: Row(
      children: [
        Icon(icon, size: 20, color: GlassColors.textSoft),
        const SizedBox(width: 12),
        Flexible(child: Text(text, style: GlassType.strong(14))),
      ],
    ),
  );
}

/// Silinen karışımın yerinde bir süre "Geri al" satırı durur. Bildirim çubuğu
/// yerine listenin içinde: yüzen menünün ya da açık sayfanın altında kalmaz.
List<Widget> withMixUndo(SavedMixStore store, List<Widget> rows) {
  final r = store.removed;
  if (r == null) return rows;
  return [...rows]..insert(r.$2.clamp(0, rows.length), _UndoRow(key: ValueKey(r.$1.id), store: store, name: r.$1.name));
}

class _UndoRow extends StatefulWidget {
  final SavedMixStore store;
  final String name;
  const _UndoRow({super.key, required this.store, required this.name});

  /// Okuyup karar vermeye yetecek kadar uzun.
  static const stay = Duration(seconds: 10);

  @override
  State<_UndoRow> createState() => _UndoRowState();
}

class _UndoRowState extends State<_UndoRow> {
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ekran okuyucu açıkken süre işlemez: satır kendiliğinden kaybolmaz.
    if (MediaQuery.accessibleNavigationOf(context)) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer(_UndoRow.stay, widget.store.forgetRemoved);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
    child: Row(
      children: [
        Expanded(child: Semantics(liveRegion: true, child: Text('ev.sound.mixDeleted'.tr(args: [widget.name]), style: GlassType.soft))),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: widget.store.undoRemove,
          style: TextButton.styleFrom(foregroundColor: GlassColors.amber, minimumSize: const Size(44, 48)),
          icon: const Icon(Icons.undo_rounded, size: 18),
          label: Text('ev.common.undo'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.amber)),
        ),
      ],
    ),
  );
}
