/// A single leaf node in the mind map.
class MindMapFeature {
  /// The label shown on the node.
  final String name;

  /// Optional detail text shown in a bottom-sheet when the user taps the node.
  final String? detail;

  const MindMapFeature({required this.name, this.detail});
}

/// A mid-level category node that groups [features].
class MindMapCategory {
  /// The label shown on the node.
  final String name;

  /// Child feature nodes.
  final List<MindMapFeature> features;

  const MindMapCategory({required this.name, this.features = const []});
}

/// The full data model for one mind map.
class MindMapData {
  /// The label for the root/center node.
  final String center;

  /// Top-level categories radiating from the center.
  final List<MindMapCategory> categories;

  const MindMapData({required this.center, this.categories = const []});
}
