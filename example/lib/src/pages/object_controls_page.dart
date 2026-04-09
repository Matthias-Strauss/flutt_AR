import 'dart:math';

import 'package:ar_flutter_plugin_2/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin_2/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_2/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_2/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_2/models/ar_node.dart';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart';

class ObjectControlsPage extends StatefulWidget {
  const ObjectControlsPage({super.key});

  static const String routeName = '/object-controls';

  @override
  State<ObjectControlsPage> createState() => _ObjectControlsPageState();
}

class _ObjectControlsPageState extends State<ObjectControlsPage> {
  static const String _duckUri =
      'https://github.com/KhronosGroup/glTF-Sample-Models/raw/refs/heads/main/2.0/Duck/glTF-Binary/Duck.glb';

  final Random _random = Random();

  ARSessionManager? _arSessionManager;
  ARObjectManager? _arObjectManager;
  ARNode? _webObjectNode;

  @override
  void dispose() {
    _arSessionManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Object Controls')),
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
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: <Widget>[
                        FilledButton(
                          onPressed: _toggleObject,
                          child: Text(
                            _webObjectNode == null
                                ? 'Add Web Object'
                                : 'Remove Web Object',
                          ),
                        ),
                        FilledButton.tonal(
                          onPressed: _webObjectNode == null
                              ? null
                              : _shuffleTransform,
                          child: const Text('Shuffle Transform'),
                        ),
                        FilledButton.tonal(
                          onPressed: _webObjectNode == null
                              ? null
                              : _resetTransform,
                          child: const Text('Reset Transform'),
                        ),
                      ],
                    ),
                  ),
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

    _arSessionManager!.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      showWorldOrigin: true,
      handleTaps: false,
    );
    _arObjectManager!.onInitialize();
  }

  Future<void> _toggleObject() async {
    if (_webObjectNode != null) {
      _arObjectManager?.removeNode(_webObjectNode!);
      setState(() {
        _webObjectNode = null;
      });
      _showMessage('Removed web object');
      return;
    }

    final ARNode newNode = ARNode(
      type: NodeType.webGLB,
      uri: _duckUri,
      scale: Vector3(0.2, 0.2, 0.2),
    );
    final bool? didAddWebNode = await _arObjectManager?.addNode(newNode);
    if (didAddWebNode == true) {
      setState(() {
        _webObjectNode = newNode;
      });
      _showMessage('Added web object');
      return;
    }

    _showMessage('Adding web object failed');
  }

  void _shuffleTransform() {
    final ARNode? node = _webObjectNode;
    if (node == null) {
      return;
    }

    final double newScale = 0.1 + (_random.nextDouble() * 0.3);
    final int newTranslationAxis = _random.nextInt(3);
    final double newTranslationAmount = (_random.nextDouble() * 0.6) - 0.3;
    final Vector3 newTranslation = Vector3.zero();
    newTranslation[newTranslationAxis] = newTranslationAmount;

    final int newRotationAxisIndex = _random.nextInt(3);
    final double newRotationAmount = _random.nextDouble() * pi;
    final Vector3 newRotationAxis = Vector3.zero();
    newRotationAxis[newRotationAxisIndex] = 1.0;

    final Matrix4 newTransform = Matrix4.identity();
    newTransform.setTranslation(newTranslation);
    newTransform.rotate(newRotationAxis, newRotationAmount);
    newTransform.scaleByDouble(newScale, newScale, newScale, 1.0);

    node.transform = newTransform;
    _showMessage('Applied random transform');
  }

  void _resetTransform() {
    final ARNode? node = _webObjectNode;
    if (node == null) {
      return;
    }

    node.transform = Matrix4.identity()..scaleByDouble(0.2, 0.2, 0.2, 1.0);
    _showMessage('Reset transform');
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
