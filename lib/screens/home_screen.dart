import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sony_camera_viewer/models/photo.dart';
import 'package:sony_camera_viewer/services/sony_camera_service.dart';
import 'package:sony_camera_viewer/screens/photo_viewer_screen.dart';

class HomeScreen extends StatefulWidget {
  final SonyCameraService camera;

  const HomeScreen({super.key, required this.camera});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Photo> _photos = [];
  bool _loading = false;
  String? _error;

  Future<void> _loadPhotos() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final photos = await widget.camera.getContentList();
      setState(() => _photos = photos);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  String imageUrl(String downloadUrl) {
    return widget.camera.toHttpUrl(downloadUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Camera Photos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _loadPhotos,
          ),
          IconButton(
            icon: const Icon(Icons.wifi_off),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadPhotos,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Error: $_error',
                            style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          onPressed: _loadPhotos,
                        ),
                      ],
                    ),
                  )
                : _photos.isEmpty
                    ? const Center(child: Text('No photos found on camera.'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 4,
                          mainAxisSpacing: 4,
                        ),
                        itemCount: _photos.length,
                        itemBuilder: (context, index) {
                          final photo = _photos[index];
                          return _PhotoTile(
                            photo: photo,
                            imageUrl: imageUrl(photo.downloadUrl),
                            camera: widget.camera,
                          );
                        },
                      ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loading ? null : _loadPhotos,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final Photo photo;
  final String imageUrl;
  final SonyCameraService camera;

  const _PhotoTile({
    required this.photo,
    required this.imageUrl,
    required this.camera,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PhotoViewerScreen(
              camera: camera,
              photo: photo,
              imageUrl: imageUrl,
            ),
          ),
        );
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: Colors.grey.shade200),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey.shade300,
                child: const Icon(Icons.broken_image),
              ),
            ),
            if (photo.isRaw)
              Positioned(
                bottom: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('RAW',
                      style: TextStyle(color: Colors.white, fontSize: 10)),
                ),
              ),
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  photo.displayName.length > 12
                      ? '${photo.displayName.substring(0, 12)}…'
                      : photo.displayName,
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
