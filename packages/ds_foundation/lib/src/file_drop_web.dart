// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

import 'package:flutter/widgets.dart';

import 'file_model.dart';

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
  late final html.EventListener _over;
  late final html.EventListener _leave;
  late final html.EventListener _drop;

  @override
  void initState() {
    super.initState();
    _over = (html.Event event) {
      if (!_inside(event)) return;
      event.preventDefault();
      widget.onHover?.call(true);
    };
    _leave = (html.Event event) {
      widget.onHover?.call(false);
    };
    _drop = (html.Event event) {
      if (!_inside(event)) return;
      event.preventDefault();
      widget.onHover?.call(false);
      final drag = event as html.MouseEvent;
      final files = drag.dataTransfer.files;
      if (files == null || widget.onDrop == null) return;
      final picked = <DsPickedFile>[];
      for (final file in files) {
        picked.add(DsPickedFile(name: file.name, sizeBytes: file.size, mimeType: file.type));
      }
      widget.onDrop!(picked);
    };
    html.window.addEventListener('dragover', _over);
    html.window.addEventListener('dragleave', _leave);
    html.window.addEventListener('drop', _drop);
  }

  bool _inside(html.Event event) {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return false;
    final mouse = event as html.MouseEvent;
    final origin = box.localToGlobal(Offset.zero);
    final rect = origin & box.size;
    return rect.contains(Offset(mouse.client.x.toDouble(), mouse.client.y.toDouble()));
  }

  @override
  void dispose() {
    html.window.removeEventListener('dragover', _over);
    html.window.removeEventListener('dragleave', _leave);
    html.window.removeEventListener('drop', _drop);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _key, child: widget.child);
  }
}
