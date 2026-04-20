import 'package:flutter/material.dart';

import 'mind_map_data.dart';
import 'mind_map_layout.dart';
import 'mind_map_theme.dart';

/// A self-contained, scrollable, zoomable mind-map widget.
///
/// Drop it anywhere in your widget tree:
///
/// ```dart
/// MindMapGraph(
///   data: MindMapData(
///     center: 'Flutter',
///     categories: [
///       MindMapCategory(
///         name: 'UI',
///         features: [
///           MindMapFeature(name: 'Widgets', detail: 'Everything is a widget'),
///         ],
///       ),
///     ],
///   ),
/// )
/// ```
class MindMapGraph extends StatefulWidget {
  /// The data to render.
  final MindMapData data;

  /// Visual overrides. Omit to use the built-in palette.
  final MindMapTheme theme;

  /// Whether to show the zoom controls (+ / reset / −).
  final bool showZoomControls;

  /// Whether to show the "Scroll to explore" hint.
  final bool showScrollHint;

  const MindMapGraph({
    super.key,
    required this.data,
    this.theme = const MindMapTheme(),
    this.showZoomControls = true,
    this.showScrollHint = true,
  });

  @override
  State<MindMapGraph> createState() => _MindMapGraphState();
}

class _MindMapGraphState extends State<MindMapGraph>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  final _hScroll = ScrollController();
  final _vScroll = ScrollController();

  double _scale = 1.0;
  static const double _minScale = 0.4;
  static const double _maxScale = 2.0;
  static const double _canvasSize = 2000.0;

  late MindMapLayout _layout;

  @override
  void initState() {
    super.initState();
    _layout = MindMapLayout.fromData(widget.data);

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _ctrl.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) => _centerScroll());
  }

  @override
  void didUpdateWidget(MindMapGraph old) {
    super.didUpdateWidget(old);
    if (old.data != widget.data) {
      _layout = MindMapLayout.fromData(widget.data);
      _ctrl.forward(from: 0);
      WidgetsBinding.instance.addPostFrameCallback((_) => _centerScroll());
    }
  }

  void _centerScroll() {
    if (!_hScroll.hasClients || !_vScroll.hasClients) return;
    final viewW = _hScroll.position.viewportDimension;
    final viewH = _vScroll.position.viewportDimension;
    _hScroll.jumpTo((_canvasSize * _scale - viewW) / 2);
    _vScroll.jumpTo((_canvasSize * _scale - viewH) / 2);
  }

  void _zoom(double delta) {
    setState(() => _scale = (_scale + delta).clamp(_minScale, _maxScale));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _hScroll.dispose();
    _vScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: widget.theme.backgroundColor,
      child: Column(
        children: [
          // ── Canvas ──────────────────────────────────────────────────────
          Expanded(
            child: Stack(
              children: [
                // Scrollable canvas
                Scrollbar(
                  controller: _vScroll,
                  child: SingleChildScrollView(
                    controller: _vScroll,
                    child: Scrollbar(
                      controller: _hScroll,
                      child: SingleChildScrollView(
                        controller: _hScroll,
                        scrollDirection: Axis.horizontal,
                        child: AnimatedBuilder(
                          animation: _anim,
                          builder: (_, __) {
                            final scaled = _layout.scaled(_scale);
                            return GestureDetector(
                              child: CustomPaint(
                                size: Size(
                                  _canvasSize * _scale,
                                  _canvasSize * _scale,
                                ),
                                painter: MindMapPainter(
                                  layout: scaled,
                                  animValue: _anim.value,
                                  theme: widget.theme,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                // Zoom controls
                if (widget.showZoomControls)
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: _ZoomControls(
                      scale: _scale,
                      min: _minScale,
                      max: _maxScale,
                      onZoomIn: () => _zoom(0.15),
                      onZoomOut: () => _zoom(-0.15),
                      onReset: () {
                        setState(() => _scale = 1.0);
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => _centerScroll(),
                        );
                      },
                    ),
                  ),

                // Scale indicator
                Positioned(
                  right: 16,
                  top: 12,
                  child: _ScaleIndicator(scale: _scale),
                ),

                // Scroll hint
                if (widget.showScrollHint)
                  const Positioned(left: 16, top: 12, child: _ScrollHint()),
              ],
            ),
          ),

          // ── Legend ──────────────────────────────────────────────────────
          if (widget.theme.showLegend) _Legend(theme: widget.theme),
        ],
      ),
    );
  }
}

// ─── Supporting widgets ───────────────────────────────────────────────────────

class _ScaleIndicator extends StatelessWidget {
  final double scale;
  const _ScaleIndicator({required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Text(
        '${(scale * 100).round()}%',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: Color(0xFF555555),
        ),
      ),
    );
  }
}

class _ScrollHint extends StatelessWidget {
  const _ScrollHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.open_with, size: 13, color: Color(0xFF888888)),
          SizedBox(width: 4),
          Text(
            'Scroll to explore',
            style: TextStyle(fontSize: 11, color: Color(0xFF888888)),
          ),
        ],
      ),
    );
  }
}

class _ZoomControls extends StatelessWidget {
  final double scale, min, max;
  final VoidCallback onZoomIn, onZoomOut, onReset;

  const _ZoomControls({
    required this.scale,
    required this.min,
    required this.max,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ZoomBtn(
            icon: Icons.add,
            onTap: scale < max ? onZoomIn : null,
            isTop: true,
          ),
          Container(height: 0.5, color: const Color(0xFFE0E0E0)),
          _ZoomBtn(icon: Icons.refresh, onTap: onReset, tooltip: 'Reset zoom'),
          Container(height: 0.5, color: const Color(0xFFE0E0E0)),
          _ZoomBtn(
            icon: Icons.remove,
            onTap: scale > min ? onZoomOut : null,
            isBottom: true,
          ),
        ],
      ),
    );
  }
}

class _ZoomBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool isTop, isBottom;
  final String? tooltip;

  const _ZoomBtn({
    required this.icon,
    this.onTap,
    this.isTop = false,
    this.isBottom = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip ?? '',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.vertical(
          top: isTop ? const Radius.circular(14) : Radius.zero,
          bottom: isBottom ? const Radius.circular(14) : Radius.zero,
        ),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            size: 18,
            color: enabled ? const Color(0xFF333333) : const Color(0xFFCCCCCC),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final MindMapTheme theme;
  const _Legend({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _dot(theme.centerFill, theme.centerStroke, 'Center'),
          const SizedBox(width: 20),
          _dot(theme.categoryFill, theme.categoryStroke, 'Category'),
          const SizedBox(width: 20),
          _dot(theme.featureFill, theme.featureStroke, 'Feature'),
        ],
      ),
    );
  }

  Widget _dot(Color fill, Color stroke, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(color: stroke, width: 1.5),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
        ),
      ],
    );
  }
}
