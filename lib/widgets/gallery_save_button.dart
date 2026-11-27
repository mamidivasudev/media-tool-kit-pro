import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/services/storage_service.dart';

class GallerySaveButton extends StatefulWidget {
  final String label;
  final String successMessage;
  final String failureMessage;
  final Future<bool> Function()? save;
  final Future<bool> Function(void Function(double progress) onProgress)?
  saveWithProgress;
  final Object? resetKey;
  final bool enabled;
  final ValueChanged<bool>? onBusyChanged;

  const GallerySaveButton({
    super.key,
    this.save,
    this.saveWithProgress,
    this.resetKey,
    this.label = 'Save to Gallery',
    this.successMessage = 'Saved to gallery!',
    this.failureMessage = 'Could not save the file.',
    this.enabled = true,
    this.onBusyChanged,
  }) : assert(save != null || saveWithProgress != null);

  @override
  State<GallerySaveButton> createState() => _GallerySaveButtonState();
}

class _GallerySaveButtonState extends State<GallerySaveButton>
    with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(vsync: this);
  bool _saving = false;
  bool _saved = false;

  @override
  void didUpdateWidget(covariant GallerySaveButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.resetKey != oldWidget.resetKey) {
      _saved = false;
    }
  }

  Future<void> _save() async {
    if (_saving || _saved || !widget.enabled) return;
    setState(() => _saving = true);
    widget.onBusyChanged?.call(true);
    _progress.value = 0;

    var saved = false;
    if (widget.saveWithProgress != null) {
      try {
        saved = await widget.saveWithProgress!((progress) {
          if (!mounted) return;
          _progress.animateTo(
            progress.clamp(0.0, 1.0),
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
          );
        });
      } catch (_) {
        saved = false;
      }
      if (!mounted) return;
      if (saved) {
        try {
          if (_progress.value < 1) {
            await _progress
                .animateTo(1, duration: const Duration(milliseconds: 140))
                .orCancel;
          }
          await Future<void>.delayed(const Duration(milliseconds: 120));
        } on TickerCanceled {
          return;
        }
      } else {
        _progress.stop();
      }
    } else {
      // The gallery API reports completion only. Reserve 100% for confirmed saves.
      final intro = _progress.animateTo(
        .9,
        duration: const Duration(milliseconds: 620),
        curve: Curves.easeOut,
      );
      try {
        saved = await widget.save!();
      } catch (_) {
        saved = false;
      }
      if (!mounted) return;
      if (saved) {
        try {
          if (_progress.value < 0.9) {
            await intro.orCancel;
          }
          if (!mounted) return;
          await _progress
              .animateTo(1, duration: const Duration(milliseconds: 140))
              .orCancel;
          await Future<void>.delayed(const Duration(milliseconds: 120));
        } on TickerCanceled {
          return;
        }
      } else {
        _progress.stop();
      }
    }

    if (!mounted) return;
    if (saved) {
      HapticFeedback.lightImpact();
    }
    final failureReason = saved
        ? null
        : StorageService.instance.consumeLastGalleryError();
    setState(() {
      _saving = false;
      if (saved) _saved = true;
    });
    widget.onBusyChanged?.call(false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? widget.successMessage
              : (failureReason ?? widget.failureMessage),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
    onPressed: widget.enabled && !_saving && !_saved ? _save : null,
    child: _saving
        ? AnimatedBuilder(
            animation: _progress,
            builder: (context, _) {
              final percent = (_progress.value * 100).floor();
              return SizedBox(
                width: 128,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Saving $percent%'),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: _progress.value,
                      minHeight: 3,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              );
            },
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_saved ? Icons.check_rounded : Icons.save_alt_rounded),
              const SizedBox(width: 8),
              Text(_saved ? 'Saved to Gallery' : widget.label),
            ],
          ),
  );
}
