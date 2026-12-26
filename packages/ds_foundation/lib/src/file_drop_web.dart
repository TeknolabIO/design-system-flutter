import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import 'file_model.dart';

/// Browser implementation of the OS drag-and-drop region, built on
/// `package:web` and `dart:js_interop` so it compiles for both JavaScript
/// and WebAssembly.
Widget wrapOsDropRegion({
  required Widget child,
  required ValueChanged<List<DsPickedFile>>? onDrop,
  required ValueChanged<bool>? onHover,
}) {
  return _WebDropRegion(onDrop: onDrop, onHover: onHover, child: child);
}

class _WebDropRegion extends StatefulWidget {
  const _WebDropRegion({
    required this.child,
    this.onDrop,
    this.onHover,
  });

  final Widget child;
  final ValueChanged<List<DsPickedFile>>? onDrop;
  final ValueChanged<bool>? onHover;

  @override
  State<_WebDropRegion> createState() => _WebDropRegionState();
}

class _WebDropRegionState extends State<_WebDropRegion> {
  final GlobalKey _key = GlobalKey();
  late final web.EventListener _over;
  late final web.EventListener _leave;
  late final web.EventListener _drop;

  @override
  void initState() {
    super.initState();
    _over = ((web.Event event) {
      if (!_inside(event)) return;
      event.preventDefault();
      widget.onHover?.call(true);
    }).toJS;
    _leave = ((web.Event event) {
      widget.onHover?.call(false);
    }).toJS;
    _drop = ((web.Event event) {
      if (!_inside(event)) return;
      event.preventDefault();
      widget.onHover?.call(false);
      final onDrop = widget.onDrop;
      if (onDrop == null || !event.isA<web.DragEvent>()) return;
      final files = (event as web.DragEvent).dataTransfer?.files;
      if (files == null) return;
      final picked = <DsPickedFile>[];
      for (var i = 0; i < files.length; i++) {
        final file = files.item(i);
        if (file == null) continue;
        picked.add(DsPickedFile(name: file.name, sizeBytes: file.size, mimeType: file.type));
      }
      onDrop(picked);
    }).toJS;
    web.window.addEventListener('dragover', _over);
    web.window.addEventListener('dragleave', _leave);
    web.window.addEventListener('drop', _drop);
  }

  bool _inside(web.Event event) {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return false;
    if (!event.isA<web.MouseEvent>()) return false;
    final mouse = event as web.MouseEvent;
    final origin = box.localToGlobal(Offset.zero);
    final rect = origin & box.size;
    return rect.contains(Offset(mouse.clientX.toDouble(), mouse.clientY.toDouble()));
  }

  @override
  void dispose() {
    web.window.removeEventListener('dragover', _over);
    web.window.removeEventListener('dragleave', _leave);
    web.window.removeEventListener('drop', _drop);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _key, child: widget.child);
  }
}
