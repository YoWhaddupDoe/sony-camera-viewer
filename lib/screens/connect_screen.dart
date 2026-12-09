import 'package:flutter/material.dart';
import '../services/sony_camera_service.dart';

class ConnectScreen extends StatefulWidget {
  final SonyCameraService camera;
  final VoidCallback onConnected;

  const ConnectScreen({
    super.key,
    required this.camera,
    required this.onConnected,
  });

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  bool _checking = false;
  String? _status;
  String? _error;

  Future<void> _checkCamera() async {
    setState(() {
      _checking = true;
      _error = null;
      _status = 'Checking camera...';
    });
    try {
      final reachable = await widget.camera.isReachable();
      if (reachable) {
        setState(() => _status = 'Camera found! Connecting...');
        await widget.camera.authenticate();
        await widget.camera.setContentsTransferMode();
        widget.onConnected();
      } else {
        setState(() => _status = 'Camera not found.');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connect to Camera')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_alt, size: 80, color: Colors.blue),
              const SizedBox(height: 24),
              const Text(
                'Sony a6000 Photo Viewer',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Before connecting:\n'
                '1. Turn on the camera Wi‑Fi (Menu → Wi‑Fi → Send to Smartphone).\n'
                '2. On your phone, join the camera Wi‑Fi network (e.g. "DIRECT-XXXX:ILCE-6000") in Settings.\n'
                '3. Return here and tap "Check Camera".',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 32),
              if (_status != null) ...[
                Text(_status!,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
              ],
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(_error!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center),
                ),
                const SizedBox(height: 16),
              ],
              ElevatedButton.icon(
                onPressed: _checking ? null : _checkCamera,
                icon: _checking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.wifi),
                label: Text(_checking ? 'Checking...' : 'Check Camera'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _checking ? null : () {},
                child: const Text('I\'m already connected to camera Wi‑Fi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
