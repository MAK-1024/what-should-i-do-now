import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

Future<void> shareJournalPngBytes(
  Uint8List pngBytes, {
  required String fileName,
  required String shareText,
}) async {
  await SharePlus.instance.share(
    ShareParams(
      files: <XFile>[
        XFile.fromData(pngBytes, mimeType: 'image/png', name: fileName),
      ],
      text: shareText,
    ),
  );
}
