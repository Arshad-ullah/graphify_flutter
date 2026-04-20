/// Mind Map Graph — a Flutter package for rendering interactive mind maps
/// from static data.
///
/// Usage:
/// ```dart
/// MindMapGraph(
///   data: MindMapData(
///     center: 'Flutter',
///     categories: [
///       MindMapCategory(
///         name: 'UI',
///         features: [
///           MindMapFeature(name: 'Widgets', detail: 'Everything is a widget'),
///           MindMapFeature(name: 'Themes'),
///         ],
///       ),
///     ],
///   ),
/// )
/// ```
library mind_map_graph;

export 'src/mind_map_data.dart';
export 'src/mind_map_graph.dart';
export 'src/mind_map_theme.dart';