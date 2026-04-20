import 'package:flutter/material.dart';
import 'package:graphify_flutter/mind_map_graph.dart';

class MyPage extends StatelessWidget {
  const MyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mind Map')),
      body: MindMapGraph(
        data: MindMapData(
          center: 'Flutter',
          categories: [
            MindMapCategory(
              name: 'Interface',
              features: [
                MindMapFeature(name: 'Widgets'),
                MindMapFeature(name: 'Material'),
                MindMapFeature(name: 'Cupertino'),
              ],
            ),

            MindMapCategory(
              name: 'State',
              features: [
                MindMapFeature(name: 'setState'),
                MindMapFeature(name: 'Provider'),
                MindMapFeature(name: 'Riverpod'),
              ],
            ),

            MindMapCategory(
              name: 'Networking',
              features: [
                MindMapFeature(name: 'HTTP'),
                MindMapFeature(name: 'Dio'),
                MindMapFeature(name: 'WebSockets'),
              ],
            ),

            MindMapCategory(
              name: 'Platform',
              features: [
                MindMapFeature(name: 'Android'),
                MindMapFeature(name: 'iOS'),
                MindMapFeature(name: 'Web'),
              ],
            ),

            MindMapCategory(
              name: 'Performance',
              features: [
                MindMapFeature(name: 'Lazy Loading'),
                MindMapFeature(name: 'Isolates'),
                MindMapFeature(name: 'Caching'),
              ],
            ),

            MindMapCategory(
              name: 'Storage',
              features: [
                MindMapFeature(name: 'SharedPrefs'),
                MindMapFeature(name: 'SQLite'),
                MindMapFeature(name: 'Hive'),
              ],
            ),

            MindMapCategory(
              name: 'Testing',
              features: [
                MindMapFeature(name: 'Unit Test'),
                MindMapFeature(name: 'Widget Test'),
                MindMapFeature(name: 'Integration'),
              ],
            ),

            MindMapCategory(
              name: 'Deployment',
              features: [
                MindMapFeature(name: 'Play Store'),
                MindMapFeature(name: 'App Store'),
                MindMapFeature(name: 'CI/CD'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
