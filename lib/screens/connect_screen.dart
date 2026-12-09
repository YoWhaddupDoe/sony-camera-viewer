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
  String? _connectedIp;
  final TextEditingController _ipController = TextEditingController();

  Future<void> _checkCamera() async {
    setState(() {
      _checking = true;
      _error = null;
      _status = null;
      _connectedIp = null;
    });

    try {
      setState(() => _status = 'Scanning for camera on common IPs...');
      final found = await widget.camera.connectToCamera();
      if (!found) {
        setState(() {
          _error = 'Camera not found on any common IP.\n'
              'Try entering the IP manually below, or check:\n'
              '1. Phone is on the camera Wi-Fi network\n'
              '2. Camera Wi-Fi is on (Menu → Wi-Fi → Send to Smartphone)\n'
              '3. Camera IP may differ from common list';
        });
        return;
      }

      _connectedIp = widget.camera.workingIp;
      setState(() => _status = 'Camera found at $_connectedIp! Connecting...');

      await _proceedWithConnection();
    } catch (e) {
      setState(() => _error = 'Error: $e');
    } finally {
      setState(() => _checking = false);
    }
  }

  Future<void> _testManualIp() async {
    final ip = _ipController.text.trim();
    if (ip.isEmpty) {
      setState(() => _error = 'Please enter an IP address');
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
      _status = null;
      _connectedIp = null;
    });
    try {
      setState(() => _status = 'Testing camera at $ip...');
      widget.camera.setBaseUrl('http://$ip:10000');
      final reachable = await widget.camera.isReachable();
      if (!reachable) {
        setState(() => _error = 'Camera not reachable at $ip\n'
            'Check that the camera Wi-Fi is on and your phone is on the camera network.');
        return;
      }
      _connectedIp = ip;
      setState(() => _status = 'Camera found at $ip! Connecting...');
      await _proceedWithConnection();
    } catch (e) {
      setState(() => _error = 'Error at $ip: $e');
    } finally {
      setState(() => _checking = false);
    }
  }

  Future<void> _proceedWithConnection() async {
    final authed = await widget.camera.authenticate();
    if (!authed) {
      setState(() {
        _error = 'Connected to camera at $_connectedIp but authentication failed.';
      });
      return;
    }

    setState(() => _status = 'Authenticated. Switching to transfer mode...');
    final modeSet = await widget.camera.setContentsTransferMode();
    if (!modeSet) {
      setState(() {
        _error = 'Connected but could not set Contents Transfer mode.\n'
            'Try camera Menu → Wi-Fi → "Smart Remote Control" instead of "Send to Smartphone".';
      });
      return;
    }

    widget.onConnected();
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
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
                '1. Turn on camera Wi‑Fi.\n'
                '2. On your phone, join the camera Wi‑Fi network.\n'
                '3. Tap "Check Camera" to scan, or enter IP manually.\n'
                '\n'
                'Note: Phone saying "No internet" is normal.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              if (_status != null) ...[
                Text(
                  _status!,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ],
              if (_connectedIp != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Text(
                    'Camera IP: $_connectedIp',
                    style: const TextStyle(color: Colors.blue),
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ipController,
                      decoration: const InputDecoration(
                        labelText: 'Camera IP (optional)',
                        hintText: 'e.g. 10.0.0.1',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _checking ? null : _testManualIp,
                    icon: const Icon(Icons.search),
                    label: const Text('Test IP'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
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
                label: Text(_checking ? 'Scanning...' : 'Check Camera'),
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
