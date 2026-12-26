import 'package:flutter/widgets.dart';

import 'file_model.dart';

/// Non-web platforms do not receive browser file drops. The browse callback
/// remains the picker contract on mobile and desktop.
Widget wrapOsDropRegion({
  required Widget child,
  required ValueChanged<List<DsPickedFile>>? onDrop,
  required ValueChanged<bool>? onHover,
}) {
  return child;
}
