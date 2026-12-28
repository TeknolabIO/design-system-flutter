import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

import 'file_drop_stub.dart' if (dart.library.js_interop) 'file_drop_web.dart';
import 'atoms.dart';
import 'file_model.dart';
import 'look.dart';

export 'file_model.dart';

/// Drop and browse surface. Native picking is injected through [onBrowse],
/// so web builds do not depend on a platform file plugin.
class DsFileDrop extends StatefulWidget {
  const DsFileDrop({
    super.key,
    this.files = const [],
    this.onBrowse,
    this.onFilesChanged,
    this.label = 'Drop files here',
    this.browseLabel = 'Browse files',
    this.enabled = true,
  });

  final List<DsPickedFile> files;
  final DsFileChooser? onBrowse;
  final ValueChanged<List<DsPickedFile>>? onFilesChanged;
  final String label;
  final String browseLabel;

  /// When false, the drop zone is muted and ignores browsing and drops.
  final bool enabled;

  @override
  State<DsFileDrop> createState() => _DsFileDropState();
}

class _DsFileDropState extends State<DsFileDrop> {
  bool _hover = false;

  Future<void> _browse() async {
    final chooser = widget.onBrowse;
    if (chooser == null || !widget.enabled) return;
    final picked = await chooser();
    widget.onFilesChanged?.call([...widget.files, ...picked]);
  }

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final body = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: double.infinity,
      padding: EdgeInsets.all(paint.brand.spacing.lg),
      decoration: BoxDecoration(
        color: _hover ? paint.soft(DsTone.primary) : paint.colors.surface,
        borderRadius: paint.shape,
        border: Border.all(
          color: _hover ? paint.colors.primary : paint.colors.border,
          width: paint.borderWidth,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.upload_file_outlined, color: paint.colors.primary, size: 28),
          SizedBox(height: paint.brand.spacing.sm),
          Text(widget.label, style: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w600)),
          SizedBox(height: paint.brand.spacing.sm),
          DsCatalogButton(
            label: widget.browseLabel,
            variant: DsCatalogButtonVariant.outline,
            icon: Icons.folder_open_outlined,
            onPressed: !widget.enabled || widget.onBrowse == null ? null : _browse,
          ),
          if (widget.files.isNotEmpty) ...[
            SizedBox(height: paint.brand.spacing.md),
            for (final file in widget.files)
              Padding(
                padding: EdgeInsets.only(top: paint.brand.spacing.xs),
                child: Row(
                  children: [
                    Icon(Icons.insert_drive_file_outlined, size: 16, color: paint.colors.muted),
                    SizedBox(width: paint.brand.spacing.sm),
                    Expanded(child: Text(file.name, style: TextStyle(color: paint.colors.ink))),
                    Text(
                      file.sizeBytes <= 0 ? '' : '${file.sizeBytes} B',
                      style: TextStyle(color: paint.colors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );

    final region = wrapOsDropRegion(
      onHover: (hover) => setState(() => _hover = widget.enabled && hover),
      onDrop: !widget.enabled || widget.onFilesChanged == null
          ? null
          : (files) => widget.onFilesChanged!([...widget.files, ...files]),
      child: body,
    );
    if (widget.enabled) return region;
    return IgnorePointer(child: Opacity(opacity: 0.55, child: region));
  }
}
