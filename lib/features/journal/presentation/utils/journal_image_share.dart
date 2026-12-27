import 'dart:typed_data';

import 'journal_image_share_web.dart'
    if (dart.library.io) 'journal_image_share_io.dart' as impl;

Future<void> shareJournalPngBytes(
  Uint8List pngBytes, {
  required String fileName,
  required String shareText,
}) =>
    impl.shareJournalPngBytes(
      pngBytes,
      fileName: fileName,
      shareText: shareText,
    );
