import 'package:flutter/foundation.dart';

/// File chosen or dropped by the user. Bytes stay optional so callers can
/// pass metadata before reading content.
@immutable
class DsPickedFile {
  const DsPickedFile({
    required this.name,
    this.sizeBytes = 0,
    this.mimeType,
    this.bytes,
  });

  final String name;
  final int sizeBytes;
  final String? mimeType;
  final List<int>? bytes;
}

/// Opens a platform picker supplied by the consuming app.
typedef DsFileChooser = Future<List<DsPickedFile>> Function();
