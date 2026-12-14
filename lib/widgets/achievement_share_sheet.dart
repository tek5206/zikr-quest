import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'achievement_share_card.dart';

/// Shows [card] as a scaled-to-fit preview in a bottom sheet, with a Share
/// button that captures it as a high-res PNG and opens the native share
/// sheet (WhatsApp, Instagram, Messages, "Save Image", ...).
Future<void> showAchievementShareSheet(
  BuildContext context, {
  required AchievementShareCard card,
  required String shareLabel,
  required String closeLabel,
  String? shareText,
}) {
  final boundaryKey = GlobalKey();

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.6,
                ),
                child: AspectRatio(
                  aspectRatio:
                      AchievementShareCard.size.width / AchievementShareCard.size.height,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    // FittedBox only scales the *painted* output for this
                    // on-screen preview — RepaintBoundary.toImage() below
                    // still captures the card at its own full logical size
                    // (times pixelRatio), unaffected by this scale-down.
                    child: FittedBox(
                      child: RepaintBoundary(key: boundaryKey, child: card),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text(closeLabel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.ios_share),
                      label: Text(shareLabel),
                      onPressed: () async {
                        final navigator = Navigator.of(ctx);
                        await _captureAndShare(boundaryKey, shareText: shareText);
                        if (navigator.mounted) navigator.pop();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _captureAndShare(GlobalKey key, {String? shareText}) async {
  final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) return;
  // 3x the logical 360x640 layout size -> a crisp ~1080x1920 PNG.
  final image = await boundary.toImage(pixelRatio: 3.0);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  if (byteData == null) return;
  final bytes = byteData.buffer.asUint8List();
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/zikr_quest_${DateTime.now().millisecondsSinceEpoch}.png');
  await file.writeAsBytes(bytes);
  await Share.shareXFiles([XFile(file.path)], text: shareText);
}
