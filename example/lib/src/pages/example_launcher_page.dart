import 'package:flutter/material.dart';

import 'debug_options_page.dart';
import 'object_controls_page.dart';
import 'object_gestures_page.dart';
import 'objects_on_planes_page.dart';
import 'screenshot_page.dart';
import 'transform_controls_page.dart';

class ExampleLauncherPage extends StatelessWidget {
  const ExampleLauncherPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<_ExampleEntry> examples = <_ExampleEntry>[
      const _ExampleEntry(
        title: 'Debug Options',
        subtitle: 'Toggle plane, origin, and feature-point overlays.',
        routeName: DebugOptionsPage.routeName,
      ),
      const _ExampleEntry(
        title: 'Objects on Planes',
        subtitle: 'Tap a detected plane to place anchored objects.',
        routeName: ObjectsOnPlanesPage.routeName,
      ),
      const _ExampleEntry(
        title: 'Object Gestures',
        subtitle: 'Place an object, then drag and rotate it with gestures.',
        routeName: ObjectGesturesPage.routeName,
      ),
      const _ExampleEntry(
        title: 'Object Controls',
        subtitle: 'Add a web model and apply random or reset transforms.',
        routeName: ObjectControlsPage.routeName,
      ),
      const _ExampleEntry(
        title: 'Transform Controls',
        subtitle: 'Test position, rotation, and scale with explicit buttons.',
        routeName: TransformControlsPage.routeName,
      ),
      const _ExampleEntry(
        title: 'Screenshot',
        subtitle: 'Place content in AR and preview a captured screenshot.',
        routeName: ScreenshotPage.routeName,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('AR Flutter Examples')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: examples.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          final _ExampleEntry example = examples[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              title: Text(example.title),
              subtitle: Text(example.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pushNamed(example.routeName),
            ),
          );
        },
      ),
    );
  }
}

class _ExampleEntry {
  const _ExampleEntry({
    required this.title,
    required this.subtitle,
    required this.routeName,
  });

  final String title;
  final String subtitle;
  final String routeName;
}
