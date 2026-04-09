import 'package:ar_flutter_plugin_2/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin_2/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_2/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_session_manager.dart';
import 'package:flutter/material.dart';

class DebugOptionsPage extends StatefulWidget {
  const DebugOptionsPage({super.key});

  static const String routeName = '/debug-options';

  @override
  State<DebugOptionsPage> createState() => _DebugOptionsPageState();
}

class _DebugOptionsPageState extends State<DebugOptionsPage> {
  ARSessionManager? _arSessionManager;
  ARObjectManager? _arObjectManager;
  bool _showFeaturePoints = false;
  bool _showPlanes = false;
  bool _showWorldOrigin = false;
  final bool _showAnimatedGuide = true;
  final bool _handleTaps = false;

  @override
  void dispose() {
    _arSessionManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Debug Options')),
      body: Stack(
        children: <Widget>[
          ARView(
            onARViewCreated: _onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
            showPlatformType: true,
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomRight,
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.6,
                child: Card(
                  margin: const EdgeInsets.all(16),
                  color: Colors.white.withValues(alpha: 0.88),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SwitchListTile(
                        title: const Text('Feature Points'),
                        value: _showFeaturePoints,
                        onChanged: (bool value) {
                          setState(() {
                            _showFeaturePoints = value;
                            _updateSessionSettings();
                          });
                        },
                      ),
                      SwitchListTile(
                        title: const Text('Planes'),
                        value: _showPlanes,
                        onChanged: (bool value) {
                          setState(() {
                            _showPlanes = value;
                            _updateSessionSettings();
                          });
                        },
                      ),
                      SwitchListTile(
                        title: const Text('World Origin'),
                        value: _showWorldOrigin,
                        onChanged: (bool value) {
                          setState(() {
                            _showWorldOrigin = value;
                            _updateSessionSettings();
                          });
                        },
                      ),
                    ],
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
      showFeaturePoints: _showFeaturePoints,
      showPlanes: _showPlanes,
      showWorldOrigin: _showWorldOrigin,
      showAnimatedGuide: _showAnimatedGuide,
      handleTaps: _handleTaps,
    );
    _arObjectManager!.onInitialize();
  }

  void _updateSessionSettings() {
    _arSessionManager?.onInitialize(
      showFeaturePoints: _showFeaturePoints,
      showPlanes: _showPlanes,
      showWorldOrigin: _showWorldOrigin,
      showAnimatedGuide: _showAnimatedGuide,
      handleTaps: _handleTaps,
    );
  }
}
