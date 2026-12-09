import 'package:flutter/material.dart';
import 'package:sony_camera_viewer/screens/connect_screen.dart';
import 'package:sony_camera_viewer/screens/home_screen.dart';
import 'package:sony_camera_viewer/services/sony_camera_service.dart';

void main() {
  runApp(const SonyCameraApp());
}

class SonyCameraApp extends StatelessWidget {
  const SonyCameraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sony Camera Viewer',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const CameraWrapper(),
    );
  }
}

class CameraWrapper extends StatefulWidget {
  const CameraWrapper({super.key});

  @override
  State<CameraWrapper> createState() => _CameraWrapperState();
}

class _CameraWrapperState extends State<CameraWrapper> {
  late final SonyCameraService _camera;
  bool _connected = false;

  @override
  void initState() {
    super.initState();
    _camera = SonyCameraService();
  }

  @override
  Widget build(BuildContext context) {
    if (!_connected) {
      return ConnectScreen(
        camera: _camera,
        onConnected: () => setState(() => _connected = true),
      );
    }
    return HomeScreen(camera: _camera);
  }
}
