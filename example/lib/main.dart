import 'package:flutter/material.dart';

import 'src/pages/debug_options_page.dart';
import 'src/pages/example_launcher_page.dart';
import 'src/pages/object_controls_page.dart';
import 'src/pages/object_gestures_page.dart';
import 'src/pages/objects_on_planes_page.dart';
import 'src/pages/screenshot_page.dart';
import 'src/pages/transform_controls_page.dart';

void main() {
  runApp(const ExampleRunnerApp());
}

class ExampleRunnerApp extends StatelessWidget {
  const ExampleRunnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AR Flutter Examples',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ExampleLauncherPage(),
      routes: <String, WidgetBuilder>{
        DebugOptionsPage.routeName: (_) => const DebugOptionsPage(),
        ObjectsOnPlanesPage.routeName: (_) => const ObjectsOnPlanesPage(),
        ObjectGesturesPage.routeName: (_) => const ObjectGesturesPage(),
        ObjectControlsPage.routeName: (_) => const ObjectControlsPage(),
        TransformControlsPage.routeName: (_) => const TransformControlsPage(),
        ScreenshotPage.routeName: (_) => const ScreenshotPage(),
      },
    );
  }
}
