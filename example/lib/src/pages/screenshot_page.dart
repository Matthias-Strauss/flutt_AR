import 'package:ar_flutter_plugin_2/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin_2/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_2/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_2/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_2/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_2/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_2/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin_2/models/ar_node.dart';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart';

class ScreenshotPage extends StatefulWidget {
  const ScreenshotPage({super.key});

  static const String routeName = '/screenshot';

  @override
  State<ScreenshotPage> createState() => _ScreenshotPageState();
}

class _ScreenshotPageState extends State<ScreenshotPage> {
  ARSessionManager? _arSessionManager;
  ARObjectManager? _arObjectManager;
  ARAnchorManager? _arAnchorManager;

  final List<ARNode> _nodes = <ARNode>[];
  final List<ARAnchor> _anchors = <ARAnchor>[];

  @override
  void dispose() {
    _arSessionManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Screenshots')),
      body: Stack(
        children: <Widget>[
          ARView(
            onARViewCreated: _onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: <Widget>[
                    FilledButton(
                      onPressed: _removeEverything,
                      child: const Text('Remove Everything'),
                    ),
                    FilledButton.tonal(
                      onPressed: _takeScreenshot,
                      child: const Text('Take Screenshot'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onARViewCreated(
    ARSessionManager arSessionManager,
    ARObjectManager arObjectManager,
    ARAnchorManager arAnchorManager,
    ARLocationManager arLocationManager,
  ) {
    _arSessionManager = arSessionManager;
    _arObjectManager = arObjectManager;
    _arAnchorManager = arAnchorManager;

    _arSessionManager!.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      showWorldOrigin: true,
    );
    _arObjectManager!.onInitialize();

    _arSessionManager!.onPlaneOrPointTap = _onPlaneOrPointTapped;
    _arObjectManager!.onNodeTap = _onNodeTapped;
  }

  Future<void> _removeEverything() async {
    for (final ARAnchor anchor in List<ARAnchor>.from(_anchors)) {
      await _arAnchorManager?.removeAnchor(anchor);
    }
    _anchors.clear();
    _nodes.clear();
  }

  Future<void> _takeScreenshot() async {
    final ImageProvider<Object>? image = await _arSessionManager?.snapshot();
    if (!mounted || image == null) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: AspectRatio(
          aspectRatio: 9 / 16,
          child: DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(image: image, fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onNodeTapped(List<String> nodes) async {
    final int number = nodes.length;
    _showMessage('Tapped $number node${number == 1 ? '' : 's'}');
  }

  Future<void> _onPlaneOrPointTapped(
    List<ARHitTestResult> hitTestResults,
  ) async {
    final ARHitTestResult singleHitTestResult = hitTestResults.firstWhere(
      (ARHitTestResult hitTestResult) =>
          hitTestResult.type == ARHitTestResultType.plane,
    );

    final ARPlaneAnchor newAnchor = ARPlaneAnchor(
      transformation: singleHitTestResult.worldTransform,
    );
    final bool? didAddAnchor = await _arAnchorManager?.addAnchor(newAnchor);
    if (didAddAnchor != true) {
      _showMessage('Adding anchor failed');
      return;
    }

    _anchors.add(newAnchor);
    final ARNode newNode = ARNode(
      type: NodeType.webGLB,
      uri:
          'https://github.com/KhronosGroup/glTF-Sample-Models/raw/refs/heads/main/2.0/Duck/glTF-Binary/Duck.glb',
      scale: Vector3(0.2, 0.2, 0.2),
      position: Vector3.zero(),
      rotation: Vector4(1.0, 0.0, 0.0, 0.0),
    );
    final bool? didAddNodeToAnchor = await _arObjectManager?.addNode(
      newNode,
      planeAnchor: newAnchor,
    );

    if (didAddNodeToAnchor == true) {
      _nodes.add(newNode);
      return;
    }

    _showMessage('Adding node to anchor failed');
  }

  void _showMessage(String message) {
    final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(
      context,
    );
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
