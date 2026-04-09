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

class ObjectGesturesPage extends StatefulWidget {
  const ObjectGesturesPage({super.key});

  static const String routeName = '/object-gestures';

  @override
  State<ObjectGesturesPage> createState() => _ObjectGesturesPageState();
}

class _ObjectGesturesPageState extends State<ObjectGesturesPage> {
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
      appBar: AppBar(title: const Text('Object Transformation Gestures')),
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
                child: FilledButton(
                  onPressed: _removeEverything,
                  child: const Text('Remove Everything'),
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
      handlePans: true,
      handleRotation: true,
    );
    _arObjectManager!.onInitialize();

    _arSessionManager!.onPlaneOrPointTap = _onPlaneOrPointTapped;
    _arObjectManager!.onPanStart = _onPanStarted;
    _arObjectManager!.onPanChange = _onPanChanged;
    _arObjectManager!.onPanEnd = _onPanEnded;
    _arObjectManager!.onRotationStart = _onRotationStarted;
    _arObjectManager!.onRotationChange = _onRotationChanged;
    _arObjectManager!.onRotationEnd = _onRotationEnded;
  }

  Future<void> _removeEverything() async {
    for (final ARAnchor anchor in List<ARAnchor>.from(_anchors)) {
      await _arAnchorManager?.removeAnchor(anchor);
    }
    _anchors.clear();
    _nodes.clear();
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

  void _onPanStarted(String nodeName) {
    debugPrint('Started panning node $nodeName');
    _showMessage('Pan started');
  }

  void _onPanChanged(String nodeName) {
    debugPrint('Continued panning node $nodeName');
  }

  void _onPanEnded(String nodeName, Matrix4 newTransform) {
    debugPrint('Ended panning node $nodeName');
    _showMessage('Pan ended');
  }

  void _onRotationStarted(String nodeName) {
    debugPrint('Started rotating node $nodeName');
    _showMessage('Rotation started');
  }

  void _onRotationChanged(String nodeName) {
    debugPrint('Continued rotating node $nodeName');
  }

  void _onRotationEnded(String nodeName, Matrix4 newTransform) {
    debugPrint('Ended rotating node $nodeName');
    _showMessage('Rotation ended');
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
