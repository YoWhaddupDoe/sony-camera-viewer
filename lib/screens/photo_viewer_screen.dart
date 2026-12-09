import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sony_camera_viewer/models/photo.dart';
import 'package:sony_camera_viewer/services/sony_camera_service.dart';

class PhotoViewerScreen extends StatefulWidget {
  final SonyCameraService camera;
  final Photo photo;
  final String imageUrl;

  const PhotoViewerScreen({
    super.key,
    required this.camera,
    required this.photo,
    required this.imageUrl,
  });

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  bool _saving = false;
  String? _message;
  Color _messageColor = Colors.green;

  Future<void> _saveJpeg() async {
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      final bytes = await widget.camera.downloadBytes(widget.photo.downloadUrl);
      final dir = await getDownloadsDirectory();
      final path = '${dir?.path}/${widget.photo.displayName}.jpg';
      final file = File(path);
      await file.writeAsBytes(bytes);
      _show('Saved JPEG to Downloads\n$path', Colors.green);
    } catch (e) {
      _show('Save error: $e', Colors.red);
    } finally {
      setState(() => _saving = false);
    }
  }

  Future<void> _downloadRaw() async {
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      final dir = await getDownloadsDirectory();
      final path = '${dir?.path}/${widget.photo.displayName}.arw';
      await widget.camera.downloadToFile(
        indexUrl: widget.photo.downloadUrl,
        savePath: path,
      );
      _show('RAW saved to Downloads\n$path', Colors.green);
    } catch (e) {
      _show('RAW download error: $e', Colors.red);
    } finally {
      setState(() => _saving = false);
    }
  }

  void _show(String text, Color color) {
    setState(() {
      _message = text;
      _messageColor = color;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRaw = widget.photo.isRaw;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.photo.displayName),
        actions: [
          if (isRaw)
            IconButton(
              icon: const Icon(Icons.file_download),
              onPressed: _saving ? null : _downloadRaw,
              tooltip: 'Download RAW (.arw)',
            ),
          if (!isRaw)
            IconButton(
              icon: const Icon(Icons.save_alt),
              onPressed: _saving ? null : _saveJpeg,
              tooltip: 'Save JPEG to Photos',
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: isRaw
                ? _rawPlaceholder()
                : InteractiveViewer(
                    panEnabled: true,
                    scaleEnabled: true,
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: Image.network(
                      widget.imageUrl,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              const Text('Loading...'),
                            ],
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(child: Icon(Icons.broken_image)),
                    ),
                  ),
          ),
          if (_message != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: _messageColor.withOpacity(0.1),
              child: Text(
                _message!,
                textAlign: TextAlign.center,
                style: TextStyle(color: _messageColor, fontWeight: FontWeight.w500),
              ),
            ),
        ],
      ),
    );
  }

  Widget _rawPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.camera_alt, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('RAW (.arw) file',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          const Text(
            'Phones cannot display Sony RAW files directly.\n'
            'Tap "Download RAW" to save the .arw file to your Downloads folder.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.file_download),
            label: const Text('Download RAW to Downloads'),
            onPressed: _saving ? null : _downloadRaw,
          ),
        ],
      ),
    );
  }
}
