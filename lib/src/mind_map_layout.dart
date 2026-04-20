import 'dart:math';

import 'package:flutter/material.dart';

import 'mind_map_data.dart';
import 'mind_map_theme.dart';

// ─── Node types ───────────────────────────────────────────────────────────────

enum _NodeType { center, category, feature }

// ─── Internal node ────────────────────────────────────────────────────────────

class _Node {
  final String label;
  final String? detail;
  final _NodeType type;
  final Offset position;

  const _Node({
    required this.label,
    this.detail,
    required this.type,
    required this.position,
  });
}

class _Edge {
  final int from;
  final int to;
  const _Edge({required this.from, required this.to});
}

// ─── Layout ───────────────────────────────────────────────────────────────────

class MindMapLayout {
  final List<_Node> nodes;
  final List<_Edge> edges;

  const MindMapLayout({required this.nodes, required this.edges});

  static MindMapLayout fromData(MindMapData data) {
    const canvasCenter = Offset(1000, 1000);
    const catRadius = 280.0;
    const featRadius = 520.0;

    final nodes = <_Node>[];
    final edges = <_Edge>[];

    // Center node
    nodes.add(
      _Node(label: data.center, type: _NodeType.center, position: canvasCenter),
    );

    final cats = data.categories;
    for (int ci = 0; ci < cats.length; ci++) {
      final catAngle = (ci / cats.length) * 2 * pi - pi / 2;
      final catPos = Offset(
        canvasCenter.dx + cos(catAngle) * catRadius,
        canvasCenter.dy + sin(catAngle) * catRadius,
      );
      final catIdx = nodes.length;
      nodes.add(
        _Node(label: cats[ci].name, type: _NodeType.category, position: catPos),
      );
      edges.add(_Edge(from: 0, to: catIdx));

      final feats = cats[ci].features;
      if (feats.isNotEmpty) {
        // Angular gap between this category and its neighbours.
        final sliceAngle = cats.length > 1 ? (2 * pi / cats.length) : (2 * pi);

        // Leave a safety margin on each side so nodes from adjacent categories
        // never touch. 0.80 = use 80 % of the half-slice on each side.
        final maxHalfFan = (sliceAngle / 2) * 0.80;

        // Minimum arc distance between two adjacent feature nodes at featRadius
        // (ensures labels don't collide even when the slice is wide).
        // 96 px = rough node width; we want at least that much arc between centres.
        const minNodeArcSpacing = 100.0; // px at featRadius
        final minStep = minNodeArcSpacing / featRadius; // radians

        // Step between features: spread them as wide as the slice allows,
        // but keep at least minStep between neighbours.
        final double fanStep;
        if (feats.length == 1) {
          fanStep = 0.0;
        } else {
          // ideal: fill the allowed arc evenly
          final idealStep = (maxHalfFan * 2) / (feats.length - 1);
          fanStep = idealStep.clamp(minStep, maxHalfFan);
        }

        for (int fi = 0; fi < feats.length; fi++) {
          final offset = (fi - (feats.length - 1) / 2.0) * fanStep;
          final featAngle = catAngle + offset;
          final featPos = Offset(
            canvasCenter.dx + cos(featAngle) * featRadius,
            canvasCenter.dy + sin(featAngle) * featRadius,
          );
          final featIdx = nodes.length;
          nodes.add(
            _Node(
              label: feats[fi].name,
              detail: feats[fi].detail,
              type: _NodeType.feature,
              position: featPos,
            ),
          );
          edges.add(_Edge(from: catIdx, to: featIdx));
        }
      }
    }

    return MindMapLayout(nodes: nodes, edges: edges);
  }

  /// Scale all node positions around the canvas centre for zoom.
  MindMapLayout scaled(double scale) {
    const canvasCenter = Offset(1000, 1000);
    final scaledNodes = nodes.map((n) {
      final delta = n.position - canvasCenter;
      return _Node(
        label: n.label,
        detail: n.detail,
        type: n.type,
        position: canvasCenter + delta * scale,
      );
    }).toList();
    return MindMapLayout(nodes: scaledNodes, edges: edges);
  }
}

// ─── Painter ──────────────────────────────────────────────────────────────────

class MindMapPainter extends CustomPainter {
  final MindMapLayout layout;
  final double animValue;
  final MindMapTheme theme;

  static const _nodeW = {
    _NodeType.center: 120.0,
    _NodeType.category: 104.0,
    _NodeType.feature: 96.0,
  };
  static const _nodeH = {
    _NodeType.center: 48.0,
    _NodeType.category: 42.0,
    _NodeType.feature: 38.0,
  };

  const MindMapPainter({
    required this.layout,
    required this.animValue,
    required this.theme,
  });

  Map<_NodeType, Color> get _fills => {
    _NodeType.center: theme.centerFill,
    _NodeType.category: theme.categoryFill,
    _NodeType.feature: theme.featureFill,
  };

  Map<_NodeType, Color> get _strokes => {
    _NodeType.center: theme.centerStroke,
    _NodeType.category: theme.categoryStroke,
    _NodeType.feature: theme.featureStroke,
  };

  Map<_NodeType, Color> get _texts => {
    _NodeType.center: theme.centerText,
    _NodeType.category: theme.categoryText,
    _NodeType.feature: theme.featureText,
  };

  Offset _animated(_Node node) {
    if (node.type == _NodeType.center) return node.position;
    const c = Offset(1000, 1000);
    return Offset.lerp(c, node.position, animValue)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final positions = layout.nodes.map(_animated).toList();

    // Edges
    final edgePaint = Paint()
      ..color = theme.edgeColor
      ..strokeWidth = theme.edgeWidth
      ..style = PaintingStyle.stroke;

    for (final e in layout.edges) {
      canvas.drawLine(positions[e.from], positions[e.to], edgePaint);
    }

    // Nodes
    for (int i = 0; i < layout.nodes.length; i++) {
      final node = layout.nodes[i];
      final pos = positions[i];
      final w = _nodeW[node.type]!;
      final h = _nodeH[node.type]!;

      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: pos, width: w, height: h),
        const Radius.circular(40),
      );

      canvas.drawRRect(rect, Paint()..color = _fills[node.type]!);
      canvas.drawRRect(
        rect,
        Paint()
          ..color = _strokes[node.type]!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      final fontSize = node.type == _NodeType.center ? 14.0 : 12.0;
      final tp = TextPainter(
        text: TextSpan(
          text: node.label,
          style: TextStyle(
            color: _texts[node.type],
            fontSize: fontSize,
            fontWeight: node.type == _NodeType.center
                ? FontWeight.w600
                : FontWeight.w500,
            height: 1.2,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLines: 2,
        ellipsis: '..',
      )..layout(maxWidth: w - 10);

      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(MindMapPainter old) =>
      old.animValue != animValue || old.layout != layout || old.theme != theme;
}
