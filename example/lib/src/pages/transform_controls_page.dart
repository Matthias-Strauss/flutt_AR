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

class TransformControlsPage extends StatefulWidget {
  const TransformControlsPage({super.key});

  static const String routeName = '/transform-controls';

  @override
  State<TransformControlsPage> createState() => _TransformControlsPageState();
}

class _TransformControlsPageState extends State<TransformControlsPage> {
  static const String _duckUri =
      'https://github.com/KhronosGroup/glTF-Sample-Models/raw/refs/heads/main/2.0/Duck/glTF-Binary/Duck.glb';
  static const double _defaultScale = 0.2;
  static const double _positionStep = 0.05;
  static const double _rotationStep = pi / 12;
  static const double _scaleStep = 0.05;

  ARSessionManager? _arSessionManager;
  ARObjectManager? _arObjectManager;
  ARNode? _node;

  double _x = 0;
  double _y = 0;
  double _z = 0;
  double _pitch = 0;
  double _yaw = 0;
  double _roll = 0;
  double _scale = _defaultScale;

  @override
  void dispose() {
    _arSessionManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transform Controls')),
      body: Stack(
        children: <Widget>[
          ARView(
            onARViewCreated: _onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.center,
                          children: <Widget>[
                            FilledButton(
                              onPressed: _toggleObject,
                              child: Text(
                                _node == null ? 'Add Object' : 'Remove Object',
                              ),
                            ),
                            FilledButton.tonal(
                              onPressed: _node == null ? null : _resetTransform,
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildControlSection('Position', <Widget>[
                          _stepButton(
                            'X-',
                            _node == null,
                            () => _move(dx: -_positionStep),
                          ),
                          _stepButton(
                            'X+',
                            _node == null,
                            () => _move(dx: _positionStep),
                          ),
                          _stepButton(
                            'Y-',
                            _node == null,
                            () => _move(dy: -_positionStep),
                          ),
                          _stepButton(
                            'Y+',
                            _node == null,
                            () => _move(dy: _positionStep),
                          ),
                          _stepButton(
                            'Z-',
                            _node == null,
                            () => _move(dz: -_positionStep),
                          ),
                          _stepButton(
                            'Z+',
                            _node == null,
                            () => _move(dz: _positionStep),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        _buildControlSection('Rotation', <Widget>[
                          _stepButton(
                            'Pitch -',
                            _node == null,
                            () => _rotate(dpitch: -_rotationStep),
                          ),
                          _stepButton(
                            'Pitch +',
                            _node == null,
                            () => _rotate(dpitch: _rotationStep),
                          ),
                          _stepButton(
                            'Yaw -',
                            _node == null,
                            () => _rotate(dyaw: -_rotationStep),
                          ),
                          _stepButton(
                            'Yaw +',
                            _node == null,
                            () => _rotate(dyaw: _rotationStep),
                          ),
                          _stepButton(
                            'Roll -',
                            _node == null,
                            () => _rotate(droll: -_rotationStep),
                          ),
                          _stepButton(
                            'Roll +',
                            _node == null,
                            () => _rotate(droll: _rotationStep),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        _buildControlSection('Scale', <Widget>[
                          _stepButton('Smaller', _node == null, _shrink),
                          _stepButton('Larger', _node == null, _grow),
                        ]),
                        const SizedBox(height: 12),
                        Text(
                          'x=${_x.toStringAsFixed(2)} y=${_y.toStringAsFixed(2)} '
                          'z=${_z.toStringAsFixed(2)} scale=${_scale.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.bodySmall,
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

  Widget _buildControlSection(String title, List<Widget> children) {
    return Column(
      children: <Widget>[
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: children,
        ),
      ],
    );
  }

  Widget _stepButton(String label, bool disabled, VoidCallback onPressed) {
    return FilledButton.tonal(
      onPressed: disabled ? null : onPressed,
      child: Text(label),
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
    if (_node != null) {
      _arObjectManager?.removeNode(_node!);
      setState(() {
        _node = null;
        _resetValues();
      });
      _showMessage('Removed object');
      return;
    }

    final ARNode newNode = ARNode(
      type: NodeType.webGLB,
      uri: _duckUri,
      scale: Vector3(_defaultScale, _defaultScale, _defaultScale),
    );
    final bool? didAddNode = await _arObjectManager?.addNode(newNode);
    if (didAddNode == true) {
      setState(() {
        _node = newNode;
        _resetValues();
      });
      _applyTransform();
      _showMessage('Added object');
      return;
    }

    _showMessage('Adding object failed');
  }

  void _resetTransform() {
    if (_node == null) {
      return;
    }
    setState(_resetValues);
    _applyTransform();
    _showMessage('Reset transform');
  }

  void _move({double dx = 0, double dy = 0, double dz = 0}) {
    setState(() {
      _x += dx;
      _y += dy;
      _z += dz;
    });
    _applyTransform();
  }

  void _rotate({double dpitch = 0, double dyaw = 0, double droll = 0}) {
    setState(() {
      _pitch += dpitch;
      _yaw += dyaw;
      _roll += droll;
    });
    _applyTransform();
  }

  void _shrink() {
    setState(() {
      _scale = max(0.05, _scale - _scaleStep);
    });
    _applyTransform();
  }

  void _grow() {
    setState(() {
      _scale = min(1.0, _scale + _scaleStep);
    });
    _applyTransform();
  }

  void _applyTransform() {
    final ARNode? node = _node;
    if (node == null) {
      return;
    }

    final Matrix4 transform = Matrix4.identity()
      ..setTranslation(Vector3(_x, _y, _z))
      ..rotateX(_pitch)
      ..rotateY(_yaw)
      ..rotateZ(_roll)
      ..scaleByDouble(_scale, _scale, _scale, 1.0);
    node.transform = transform;
  }

  void _resetValues() {
    _x = 0;
    _y = 0;
    _z = 0;
    _pitch = 0;
    _yaw = 0;
    _roll = 0;
    _scale = _defaultScale;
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
