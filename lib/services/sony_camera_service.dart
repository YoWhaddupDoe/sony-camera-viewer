import 'dart:typed_data';

import 'package:dio/dio.dart';
import '../models/photo.dart';

class SonyCameraService {
  static final List<String> _commonIps = [
    '192.168.122.1',
    '10.0.0.1',
    '192.168.1.1',
    '192.168.43.1',
    '172.20.10.1',
  ];
  static const int _port = 10000;

  final Dio _dio = Dio();
  String? _baseUrl;
  String? _workingIp;

  SonyCameraService() {
    _dio.options
      ..connectTimeout = const Duration(seconds: 5)
      ..receiveTimeout = const Duration(seconds: 15)
      ..headers = {
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      };
  }

  String? get baseUrl => _baseUrl;
  String? get workingIp => _workingIp;

  /// Generic JSON-RPC POST to a Sony service on the current base URL.
  Future<Map<String, dynamic>> _rpc(String service, String method,
      [List<dynamic> params = const []]) async {
    if (_baseUrl == null) {
      throw Exception('Camera not connected. Call connectToCamera() first.');
    }
    final response = await _dio.post(
      '$_baseUrl/sony/$service',
      data: {
        'version': '1.0',
        'method': method,
        'params': params,
        'id': 1,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  /// Try each common Sony camera IP until one responds.
  Future<bool> connectToCamera() async {
    for (final ip in _commonIps) {
      final url = 'http://$ip:$_port';
      try {
        final test = await _dio.post(
          '$url/sony/camera',
          data: {
            'version': '1.0',
            'method': 'getAvailableApiList',
            'params': [],
            'id': 1,
          },
        );
        if (test.statusCode == 200) {
          _baseUrl = url;
          _workingIp = ip;
          return true;
        }
      } catch (_) {
        // Try next IP
      }
    }
    return false;
  }

  /// Try to authenticate with the camera. Some firmware versions accept
  /// empty credentials; others require the full nonce/SHA-256 handshake.
  Future<bool> authenticate({
    String developerID = '22222222-2222-2222-2222-222222222222',
    String developerName = 'Sony Camera Viewer',
    String methods =
        'camera/getAvailableApiList:camera/setCameraFunction:camera/getAvailableCameraFunction:avContent/getContentList:avContent/getSourceList:avContent/getContentCount',
  }) async {
    // Step 1: get nonce
    final r1 = await _rpc('accessControl', 'actEnableMethods', [
      {
        'developerID': '',
        'sg': '',
        'methods': '',
        'developerName': '',
      }
    ]);
    final result = r1['result'] as List?;
    if (result == null || result.isEmpty) return false;
    final dg = (result.first as Map)['dg'] as String?;

    // Try with empty sg first (some cameras accept this)
    final r2 = await _rpc('accessControl', 'actEnableMethods', [
      {
        'developerID': developerID,
        'sg': dg ?? '',
        'methods': methods,
        'developerName': developerName,
      }
    ]);
    final r2Result = r2['result'] as List?;
    if (r2Result == null || r2Result.isEmpty) return false;
    return true;
  }

  /// Switch camera to Contents Transfer mode so files can be listed/downloaded.
  Future<bool> setContentsTransferMode() async {
    final r = await _rpc('camera', 'setCameraFunction', ['Contents Transfer']);
    final result = r['result'] as List?;
    return result != null && result.isNotEmpty && result.first == 0;
  }

  /// List available photo/movie content from the camera.
  Future<List<Photo>> getContentList({String source = 'SD card'}) async {
    final r = await _rpc('avContent', 'getContentList', [
      {'source': source}
    ]);
    final result = r['result'] as List?;
    if (result == null || result.isEmpty) return [];

    final items = result.first as List?;
    if (items == null) return [];

    return items.map((item) {
      final map = item as Map<String, dynamic>;
      return Photo(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        contentType: map['contentType']?.toString() ?? '',
        downloadUrl: map['url']?.toString() ?? '',
        thumbnailUrl: map['thumbnailUrl']?.toString(),
        dateTime: map['dateTime']?.toString(),
        size: map['size'] is int
            ? map['size']
            : int.tryParse(map['size']?.toString() ?? ''),
      );
    }).toList();
  }

  /// Convert the camera's index:// download URL to a plain http URL.
  String toHttpUrl(String indexUrl) {
    final decoded = Uri.decodeComponent(indexUrl);
    final cleaned = decoded.replaceFirst('index://', '');
    return '$_baseUrl/$cleaned';
  }

  /// Download file bytes (JPEG or RAW). Returns raw bytes.
  Future<Uint8List> downloadBytes(String indexUrl) async {
    final url = toHttpUrl(indexUrl);
    final response = await _dio.get(
      url,
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: false,
        validateStatus: (status) => status != null && status < 500,
        extra: {
          'Accept': 'image/jpeg, image/x-sony-arw, */*',
          'User-Agent': 'Mozilla/5.0 (Sony Camera Remote)',
          'Range': 'bytes=0-',
        },
      ),
    );
    if (response.statusCode == null || response.statusCode! >= 400) {
      throw Exception('Download failed: HTTP ${response.statusCode}');
    }
    return Uint8List.fromList(response.data as List<int>);
  }

  /// Download and save to a local path, with progress callback.
  Future<String> downloadToFile({
    required String indexUrl,
    required String savePath,
    void Function(int received, int total)? onProgress,
  }) async {
    final url = toHttpUrl(indexUrl);
    await _dio.download(
      url,
      savePath,
      onReceiveProgress: onProgress,
      options: Options(
        followRedirects: false,
        validateStatus: (status) => status != null && status < 500,
        extra: {
          'Accept': 'image/jpeg, image/x-sony-arw, */*',
          'User-Agent': 'Mozilla/5.0 (Sony Camera Remote)',
        },
      ),
    );
    return savePath;
  }

  /// Quick probe to see if camera is reachable.
  Future<bool> isReachable() async {
    if (_baseUrl == null) {
      return await connectToCamera();
    }
    try {
      await _rpc('camera', 'getAvailableApiList', []);
      return true;
    } catch (_) {
      return false;
    }
  }
}
