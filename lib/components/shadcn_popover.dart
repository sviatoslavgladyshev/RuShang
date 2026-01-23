import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'dart:math' as math;

class ShadPopoverController {
  VoidCallback? _open;
  VoidCallback? _close;
  VoidCallback? _toggle;

  void open() => _open?.call();
  void close() => _close?.call();
  void toggle() {
    if (_toggle != null) {
      _toggle!();
    } else if (_open != null) {
      _open!();
    }
  }

  void _attach(VoidCallback? open, VoidCallback? close, VoidCallback? toggle) {
    _open = open;
    _close = close;
    _toggle = toggle;
  }

  void dispose() {
    _open = null;
    _close = null;
    _toggle = null;
  }
}

class ShadPopover extends StatefulWidget {
  final ShadPopoverController controller;
  final Widget Function(BuildContext) popover;
  final Widget child;
  final double? width;

  const ShadPopover({
    Key? key,
    required this.controller,
    required this.popover,
    required this.child,
    this.width,
  }) : super(key: key);

  @override
  State<ShadPopover> createState() => _ShadPopoverState();
}

class _ShadPopoverState extends State<ShadPopover> {
  final GlobalKey _key = GlobalKey();
  OverlayEntry? _entry;

  @override
  void initState() {
    super.initState();
    widget.controller._attach(_show, _hide, _toggle);
  }

  @override
  void dispose() {
    _hide();
    widget.controller._attach(null, null, null);
    super.dispose();
  }

  bool _isOpen = false;

  void _toggle() {
    if (_isOpen) {
      _hide();
    } else {
      _show();
    }
  }

  void _show() {
    if (_entry != null) return;
    final renderBox = _key.currentContext?.findRenderObject() as RenderBox?;
    final overlay = Overlay.of(context);
    if (renderBox == null || overlay == null) return;

    final size = renderBox.size;
    final topLeft = renderBox.localToGlobal(Offset.zero);

    _entry = OverlayEntry(builder: (ctx) {
      return GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _hide,
        child: Stack(
          children: [
            Positioned(
              top: topLeft.dy + size.height + 8,
              // align popover to the left edge of the anchor, but clamp to screen
              left: (() {
                final double defaultWidth = widget.width ?? math.min((size.width * 0.7), 240);
                final screenWidth = MediaQuery.of(context).size.width;
                double desiredLeft = topLeft.dx; // align left
                desiredLeft = desiredLeft.clamp(8.0, screenWidth - defaultWidth - 8.0);
                return desiredLeft;
              })(),
              width: widget.width ?? math.min((size.width * 0.7), 240),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: greyColor.withOpacity(0.5)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  // ensure the child content is constrained; align content to top-left so separators
                  // with symmetric horizontal margins appear centered within the popover.
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: 0, maxWidth: widget.width ?? math.min((size.width * 0.7), 240)),
                    child: Align(alignment: Alignment.topLeft, child: widget.popover(ctx)),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });

    overlay.insert(_entry!);
    _isOpen = true;
  }

  void _hide() {
    _entry?.remove();
    _entry = null;
    _isOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: _key,
      child: widget.child,
    );
  }
}
