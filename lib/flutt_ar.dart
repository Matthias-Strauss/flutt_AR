export 'package:flutt_ar/widgets/ar_view.dart';

import 'dart:async';

import 'package:flutter/services.dart';

class FluttArPlugin {
  static const MethodChannel _channel = MethodChannel('flutt_ar');

  FluttArPlugin._();

  static Future<String> get platformVersion async {
    final String version = await _channel.invokeMethod('getPlatformVersion');
    return version;
  }
}
