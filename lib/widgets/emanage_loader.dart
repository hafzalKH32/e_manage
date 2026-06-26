import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';

class EManageLoader extends StatefulWidget {
  final double fontSize;

  final Duration cycleDuration;

  const EManageLoader({
    super.key,
    this.fontSize = 36,
    this.cycleDuration = const Duration(milliseconds: 1300),
  });

  @override
  State<EManageLoader> createState() => _EManageLoaderState();
}

class _EManageLoaderState extends State<EManageLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fill;

  // Colors
  static const _filledColor = Color(0xFF1C1917);       // textPrimary (dark)
  static const _midColor = Color(0xFF7A736B);           // warm midtone transition
  static const _unfilledColor = Color(0xFFC4BDB5);     // warm light gray

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.cycleDuration,
      vsync: this,
    )..repeat(reverse: true);

    _fill = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  LinearGradient _buildGradient(double t) {
    // Edge: all unfilled
    if (t <= 0.005) {
      return const LinearGradient(
        colors: [_unfilledColor, _unfilledColor],
      );
    }
    // Edge: all filled
    if (t >= 0.995) {
      return const LinearGradient(
        colors: [_filledColor, _filledColor],
      );
    }

    // Soft ink-front: a small gradient band at the fill boundary
    final softStart = (t - 0.07).clamp(0.0, 1.0);
    final softEnd = t.clamp(softStart, 1.0);

    return LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: const [
        _filledColor,    // fully filled
        _filledColor,    // fully filled
        _midColor,       // soft transition edge (ink front)
        _unfilledColor,  // unfilled
      ],
      stops: [0.0, softStart, softEnd, 1.0],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fill,
      builder: (context, _) {
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) =>
              _buildGradient(_fill.value).createShader(bounds),
          child: Text(
            'eManage',
            style: GoogleFonts.outfit(
              // Color is replaced entirely by ShaderMask; any opaque color works
              color: Colors.white,
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.5,
              height: 1.0,
            ),
          ),
        );
      },
    );
  }
}


class EManagePageLoader extends StatelessWidget {
  final String message;

  const EManagePageLoader({
    super.key,
    this.message = '',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const EManageLoader(fontSize: 38),
          if (message.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              message,
              style: GoogleFonts.outfit(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ],
      ),
    );
  }
}


class EManageMiniLoader extends StatefulWidget {
  final double fontSize;

  const EManageMiniLoader({super.key, this.fontSize = 18});

  @override
  State<EManageMiniLoader> createState() => _EManageMiniLoaderState();
}

class _EManageMiniLoaderState extends State<EManageMiniLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fill;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _fill = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fill,
      builder: (context, _) {
        final t = _fill.value;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            if (t <= 0.005) {
              return const LinearGradient(
                      colors: [Color(0xFFC4BDB5), Color(0xFFC4BDB5)])
                  .createShader(bounds);
            }
            if (t >= 0.995) {
              return const LinearGradient(
                      colors: [Color(0xFF1C1917), Color(0xFF1C1917)])
                  .createShader(bounds);
            }
            final s = (t - 0.08).clamp(0.0, 1.0);
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: const [
                Color(0xFF1C1917),
                Color(0xFF1C1917),
                Color(0xFF7A736B),
                Color(0xFFC4BDB5),
              ],
              stops: [0.0, s, t, 1.0],
            ).createShader(bounds);
          },
          child: Text(
            'eM',
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              height: 1.0,
            ),
          ),
        );
      },
    );
  }
}
