// lib/features/corrigir/widgets/capture_button.dart
import 'package:flutter/cupertino.dart';

/// Botão circular customizado para capturar fotos
class CaptureButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool enabled;
  final Color primaryColor;
  final double size;

  const CaptureButton({
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.primaryColor = CupertinoColors.systemRed,
    this.size = 72.0,
  });

  @override
  State<CaptureButton> createState() => _CaptureButtonState();
}

class _CaptureButtonState extends State<CaptureButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.enabled) {
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.enabled) {
      _animationController.reverse();
      widget.onPressed();
    }
  }

  void _handleTapCancel() {
    if (widget.enabled) {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final outerSize = widget.size;
    final innerSize = widget.size * 0.75;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: outerSize,
          height: outerSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: CupertinoColors.white.withValues(
              alpha: widget.enabled ? 0.3 : 0.1,
            ),
            border: Border.all(
              color: CupertinoColors.white,
              width: 3,
            ),
          ),
          child: Center(
            child: Container(
              width: innerSize,
              height: innerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.enabled
                    ? widget.primaryColor
                    : CupertinoColors.systemGrey,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão de toggle para flash
class FlashToggleButton extends StatelessWidget {
  final bool isFlashOn;
  final VoidCallback onToggle;
  final Color activeColor;

  const FlashToggleButton({
    super.key,
    required this.isFlashOn,
    required this.onToggle,
    this.activeColor = CupertinoColors.systemYellow,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: CupertinoColors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isFlashOn
              ? CupertinoIcons.bolt_fill
              : CupertinoIcons.bolt_slash_fill,
          color: isFlashOn ? activeColor : CupertinoColors.white,
          size: 24,
        ),
      ),
    );
  }
}
