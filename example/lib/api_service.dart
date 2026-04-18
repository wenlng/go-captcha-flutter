import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  static String getBaseUrl() {
    return 'http://192.168.1.4:9001';
  }

  static String _getUrl(String path) {
    return '${getBaseUrl()}$path';
  }

  static void _log(String message) {
    print('[ApiService] $message');
  }

  static Future<Map<String, dynamic>> generateClickCaptcha() async {
    try {
      final url = _getUrl('/api/go-captcha-data/click-shape');
      _log('Request URL: $url');

      final response = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 30),
          );

      _log('Response status code: ${response.statusCode}');
      if (response.body.isNotEmpty) {
        final preview = response.body.length > 200
            ? response.body.substring(0, 200)
            : response.body;
        _log('Response body: $preview');
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if ((data['code'] ?? -1) == 0) {
          return {
            'success': true,
            'captchaKey': data['captcha_key'] ?? '',
            'imageBase64': data['image_base64'] ?? '',
            'thumbBase64': data['thumb_base64'] ?? '',
          };
        }
        return {
          'success': false,
          'error': data['message'] ?? data['msg'] ?? 'Failed to load the captcha',
        };
      }

      return {
        'success': false,
        'error': 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
      };
    } catch (e) {
      _log('Error: $e');
      if (e is SocketException) {
        return {
          'success': false,
          'error': 'Unable to connect to the server. Please make sure ${getBaseUrl()} is reachable',
        };
      }
      if (e is TimeoutException) {
        return {
          'success': false,
          'error': 'Request timed out. Please check your network connection',
        };
      }
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> verifyClickCaptcha(
    String captchaKey,
    List<Map<String, dynamic>> points,
  ) async {
    try {
      final url = _getUrl('/api/go-captcha-check-data/click-shape');
      final dots = points
          .map((point) => '${point['x'] is num ? (point['x'] as num).round() : point['x']},${point['y'] is num ? (point['y'] as num).round() : point['y']}')
          .join(',');

      _log('Verification request URL: $url');
      _log('Verification dots: $dots');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'dots': dots,
          'key': captchaKey,
        },
      ).timeout(const Duration(seconds: 10));

      _log('Verification status code: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final code = data['code'];
        final isValid = code == 0 || data['success'] == true || data['valid'] == true;
        return {
          'success': isValid,
          'valid': isValid,
          'code': code,
          'message': data['message'] ?? data['msg'],
          'data': data,
        };
      }

      return {'success': false, 'valid': false, 'error': 'HTTP ${response.statusCode}'};
    } catch (e) {
      _log('Verification error: $e');
      if (e is SocketException) {
        return {
          'success': false,
          'valid': false,
          'error': 'Unable to connect to the server. Please make sure ${getBaseUrl()} is reachable',
        };
      }
      if (e is TimeoutException) {
        return {
          'success': false,
          'valid': false,
          'error': 'Verification request timed out. Please try again',
        };
      }
      return {'success': false, 'valid': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> generateSlideCaptcha() async {
    try {
      final url = _getUrl('/api/go-captcha-data/slide-basic');
      _log('Request URL: $url');

      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 30),
      );

      _log('Response status code: ${response.statusCode}');
      if (response.body.isNotEmpty) {
        final preview = response.body.length > 200
            ? response.body.substring(0, 200)
            : response.body;
        _log('Response body: $preview');
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if ((data['code'] ?? -1) == 0) {
          return {
            'success': true,
            'captchaKey': data['captcha_key'] ?? '',
            'imageBase64': data['image_base64'] ?? '',
            'thumbBase64': data['tile_base64'] ?? data['thumb_base64'] ?? '',
            'tileX': (data['tile_x'] as num?)?.toDouble() ?? 0.0,
            'tileY': (data['tile_y'] as num?)?.toDouble() ?? 0.0,
            'tileWidth': (data['tile_width'] as num?)?.toDouble() ?? 0.0,
            'tileHeight': (data['tile_height'] as num?)?.toDouble() ?? 0.0,
          };
        }
        return {
          'success': false,
          'error': data['message'] ?? data['msg'] ?? 'Failed to load the slider captcha',
        };
      }

      return {
        'success': false,
        'error': 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
      };
    } catch (e) {
      _log('Error: $e');
      if (e is SocketException) {
        return {
          'success': false,
          'error': 'Unable to connect to the server. Please make sure ${getBaseUrl()} is reachable',
        };
      }
      if (e is TimeoutException) {
        return {
          'success': false,
          'error': 'Request timed out. Please check your network connection',
        };
      }
      if (e is FormatException) {
        return {
          'success': false,
          'error': 'The server returned invalid data: $e',
        };
      }
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> verifySlideCaptcha(
    String captchaKey,
    double x,
    double y,
  ) async {
    try {
      final url = _getUrl('/api/go-captcha-check-data/slide-basic');
      final point = '${x.round()},${y.round()}';

      _log('Verification request URL: $url');
      _log('Verification point: $point');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'point': point,
          'key': captchaKey,
        },
      ).timeout(const Duration(seconds: 10));

      _log('Verification status code: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final code = data['code'];
        final isValid =
            code == 0 || data['success'] == true || data['valid'] == true;
        return {
          'success': isValid,
          'valid': isValid,
          'code': code,
          'message': data['message'] ?? data['msg'],
          'data': data,
        };
      }

      return {
        'success': false,
        'valid': false,
        'error': 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
      };
    } catch (e) {
      _log('Verification error: $e');
      if (e is SocketException) {
        return {
          'success': false,
          'valid': false,
          'error': 'Unable to connect to the server. Please make sure ${getBaseUrl()} is reachable',
        };
      }
      if (e is TimeoutException) {
        return {
          'success': false,
          'valid': false,
          'error': 'Verification request timed out. Please try again',
        };
      }
      if (e is FormatException) {
        return {
          'success': false,
          'valid': false,
          'error': 'The server returned invalid data: $e',
        };
      }
      return {'success': false, 'valid': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> generateSlideRegionCaptcha() async {
    try {
      final url = _getUrl('/api/go-captcha-data/slide-region');
      _log('Request URL: $url');

      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 30),
      );

      _log('Response status code: ${response.statusCode}');
      if (response.body.isNotEmpty) {
        final preview = response.body.length > 200
            ? response.body.substring(0, 200)
            : response.body;
        _log('Response body: $preview');
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if ((data['code'] ?? -1) == 0) {
          return {
            'success': true,
            'captchaKey': data['captcha_key'] ?? '',
            'imageBase64': data['image_base64'] ?? '',
            'thumbBase64': data['thumb_base64'] ?? data['tile_base64'] ?? '',
            'tileX': (data['tile_x'] as num?)?.toDouble() ?? 0.0,
            'tileY': (data['tile_y'] as num?)?.toDouble() ?? 0.0,
            'tileWidth': (data['tile_width'] as num?)?.toDouble() ?? 0.0,
            'tileHeight': (data['tile_height'] as num?)?.toDouble() ?? 0.0,
          };
        }
        return {
          'success': false,
          'error':
              data['message'] ??
              data['msg'] ??
              'Failed to load the slide-region captcha',
        };
      }

      return {
        'success': false,
        'error': 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
      };
    } catch (e) {
      _log('Error: $e');
      if (e is SocketException) {
        return {
          'success': false,
          'error': 'Unable to connect to the server. Please make sure ${getBaseUrl()} is reachable',
        };
      }
      if (e is TimeoutException) {
        return {
          'success': false,
          'error': 'Request timed out. Please check your network connection',
        };
      }
      if (e is FormatException) {
        return {
          'success': false,
          'error': 'The server returned invalid data: $e',
        };
      }
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> verifySlideRegionCaptcha(
    String captchaKey,
    double x,
    double y,
  ) async {
    try {
      final url = _getUrl('/api/go-captcha-check-data/slide-region');
      final point = '${x.round()},${y.round()}';

      _log('Verification request URL: $url');
      _log('Verification point: $point');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'point': point,
          'key': captchaKey,
        },
      ).timeout(const Duration(seconds: 10));

      _log('Verification status code: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final code = data['code'];
        final isValid =
            code == 0 || data['success'] == true || data['valid'] == true;
        return {
          'success': isValid,
          'valid': isValid,
          'code': code,
          'message': data['message'] ?? data['msg'],
          'data': data,
        };
      }

      return {
        'success': false,
        'valid': false,
        'error': 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
      };
    } catch (e) {
      _log('Verification error: $e');
      if (e is SocketException) {
        return {
          'success': false,
          'valid': false,
          'error': 'Unable to connect to the server. Please make sure ${getBaseUrl()} is reachable',
        };
      }
      if (e is TimeoutException) {
        return {
          'success': false,
          'valid': false,
          'error': 'Verification request timed out. Please try again',
        };
      }
      if (e is FormatException) {
        return {
          'success': false,
          'valid': false,
          'error': 'The server returned invalid data: $e',
        };
      }
      return {'success': false, 'valid': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> generateRotateCaptcha() async {
    try {
      final url = _getUrl('/api/go-captcha-data/rotate-basic');
      _log('Request URL: $url');

      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 30),
      );

      _log('Response status code: ${response.statusCode}');
      if (response.body.isNotEmpty) {
        final preview = response.body.length > 200
            ? response.body.substring(0, 200)
            : response.body;
        _log('Response body: $preview');
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if ((data['code'] ?? -1) == 0) {
          return {
            'success': true,
            'captchaKey': data['captcha_key'] ?? '',
            'imageBase64': data['image_base64'] ?? '',
            'thumbBase64': data['thumb_base64'] ?? '',
            'thumbSize': (data['thumb_size'] as num?)?.toDouble() ?? 0.0,
          };
        }
        return {
          'success': false,
          'error': data['message'] ?? data['msg'] ?? 'Failed to load the rotate captcha',
        };
      }
      return {
        'success': false,
        'error': 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
      };
    } catch (e) {
      _log('Error: $e');
      if (e is SocketException) {
        return {
          'success': false,
          'error': 'Unable to connect to the server. Please make sure ${getBaseUrl()} is reachable',
        };
      }
      if (e is TimeoutException) {
        return {
          'success': false,
          'error': 'Request timed out. Please check your network connection',
        };
      }
      if (e is FormatException) {
        return {
          'success': false,
          'error': 'The server returned invalid data: $e',
        };
      }
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> verifyRotateCaptcha(
    String captchaKey,
    double angle,
  ) async {
    try {
      final url = _getUrl('/api/go-captcha-check-data/rotate-basic');
      final angleText = angle.round().toString();
      final keyText = captchaKey.trim();

      _log('Verification request URL: $url');
      _log('Verification angle: $angleText');
      _log('Verification key: "$keyText"');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'angle': angleText,
          'key': keyText,
        },
      ).timeout(const Duration(seconds: 10));

      _log('Verification status code: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final code = data['code'];
        final isValid =
            code == 0 || data['success'] == true || data['valid'] == true;
        return {
          'success': isValid,
          'valid': isValid,
          'code': code,
          'message': data['message'] ?? data['msg'],
          'data': data,
        };
      }
      return {
        'success': false,
        'valid': false,
        'error': 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
      };
    } catch (e) {
      _log('Verification error: $e');
      if (e is SocketException) {
        return {
          'success': false,
          'valid': false,
          'error': 'Unable to connect to the server. Please make sure ${getBaseUrl()} is reachable',
        };
      }
      if (e is TimeoutException) {
        return {
          'success': false,
          'valid': false,
          'error': 'Verification request timed out. Please try again',
        };
      }
      if (e is FormatException) {
        return {
          'success': false,
          'valid': false,
          'error': 'The server returned invalid data: $e',
        };
      }
      return {'success': false, 'valid': false, 'error': e.toString()};
    }
  }
}
