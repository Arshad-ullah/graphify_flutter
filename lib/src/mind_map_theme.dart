import 'package:flutter/material.dart';

/// Colour + size overrides for the mind-map canvas.
///
/// All fields are optional — omit any to keep the built-in defaults.
class MindMapTheme {
  // ── Node fills ────────────────────────────────────────────────────────────
  final Color centerFill;
  final Color categoryFill;
  final Color featureFill;

  // ── Node strokes ──────────────────────────────────────────────────────────
  final Color centerStroke;
  final Color categoryStroke;
  final Color featureStroke;

  // ── Node text colours ─────────────────────────────────────────────────────
  final Color centerText;
  final Color categoryText;
  final Color featureText;

  // ── Edge ─────────────────────────────────────────────────────────────────
  final Color edgeColor;
  final double edgeWidth;

  // ── Canvas background ─────────────────────────────────────────────────────
  final Color backgroundColor;

  // ── Legend ────────────────────────────────────────────────────────────────
  /// Pass `false` to hide the legend strip at the bottom.
  final bool showLegend;

  const MindMapTheme({
    this.centerFill = const Color(0xFFCECBF6),
    this.categoryFill = const Color(0xFF9FE1CB),
    this.featureFill = const Color(0xFFFAC775),
    this.centerStroke = const Color(0xFF534AB7),
    this.categoryStroke = const Color(0xFF0F6E56),
    this.featureStroke = const Color(0xFF854F0B),
    this.centerText = const Color(0xFF26215C),
    this.categoryText = const Color(0xFF04342C),
    this.featureText = const Color(0xFF412402),
    this.edgeColor = Colors.black26,
    this.edgeWidth = 1.2,
    this.backgroundColor = const Color(0xFFF8F7F4),
    this.showLegend = true,
  });
}
