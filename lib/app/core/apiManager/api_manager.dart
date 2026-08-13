import 'dart:convert';
import "dart:developer";
import 'dart:io';

import 'package:construction_technect/app/core/apiManager/api_exception.dart';
import 'package:construction_technect/app/core/apiManager/error_model.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/error_sheet.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ApiManager {
  // Local
  // static const String baseUrl = "http://10.20.250.206:5500";
  // Live
  static const String baseUrl = "https://api.constructiontechnect.com";

  /// Check if response contains invalid/expired token
  Future<void> _checkTokenValidity(dynamic response) async {
    if (response is Map<String, dynamic>) {
      final success = response['success'];
      final message = response['message']?.toString();

      log('🔍 Token Validation Check:');
      log('   Success: $success');
      log('   Message: $message');

      // Check for exact message "Invalid or expired token" or similar variations
      if (success == false &&
          (message == "Invalid or expired token" ||
              message == "Invalid token" ||
              message?.toLowerCase().contains("invalid") == true &&
                  message?.toLowerCase().contains("expired") == true &&
                  message?.toLowerCase().contains("token") == true)) {
        log('🔑 Invalid/Expired Token Detected: $message');
        await _handleTokenExpiry();
      }
    }
  }

  /// Handle token expiry by clearing data and redirecting to login
  Future<void> _handleTokenExpiry() async {
    // Clear user data and token
    await myPref.logout();

    // Show message to user
    SnackBars.errorSnackBar(content: 'Session expired. Please login again.');

    // Navigate to login screen
    Get.offAllNamed(Routes.ON_BOARDING);
  }

  /// GET method for requests with authorization header
  /// GET method with optional query parameters
  Future<dynamic> get({
    required String url,
    bool isAuthenticated = true,
    Map<String, dynamic>? params, // ✅ optional query params
  }) async {
    try {
      final token = myPref.getToken();
      if (token.isEmpty && isAuthenticated) {
        log('🌐 No authentication token found in ApiManager');
        throw UnauthorisedException('No authentication token found');
      }

      // Build full URL with query parameters check authenticated
      final headers = {
        'Content-Type': 'application/json',
        if (isAuthenticated) 'Authorization': 'Bearer $token',
      };

      final uri = Uri.parse(
        baseUrl + url,
      ).replace(queryParameters: params?.map((key, value) => MapEntry(key, value.toString())));
      log('🌐 API GET Request:');
      log('   URL: $uri');
      log('   Headers: $headers');

      final request = http.Request('GET', uri);
      request.headers.addAll(headers);

      final http.StreamedResponse response = await request.send();
      final map = await _returnResponse(response);

      // Check for invalid/expired token
      // _checkTokenValidity(map);

      log('✅ Parsed Response: $map');
      return map;
    } on SocketException {
      log('❌ Network Error: No Internet Connection');
      SnackBars.errorSnackBar(content: 'No Internet Connection');
      throw FetchDataException('No Internet connection');
    } catch (e) {
      log('❌ Unexpected Error: $e');
      throw FetchDataException(e.toString());
    }
  }

  /// POST method for JSON body requests
  Future<dynamic> postObject({required String url, required Object body}) async {
    try {
      final token = myPref.getToken();
      if (token.isEmpty) {
        throw UnauthorisedException('No authentication token found');
      }
      final headers = {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};

      log('🌐 API POST Request:');
      log('   URL: ${baseUrl + url}');
      log('   Headers: $headers');
      log('   Body: $body');

      final request = http.Request('POST', Uri.parse(baseUrl + url));
      request.body = json.encode(body);
      request.headers.addAll(headers);

      final http.StreamedResponse response = await request.send();

      log('📡 API Response:');
      log('   Status: ${response.statusCode}');
      log('   Headers: ${response.headers}');

      final map = await _returnResponse(response);

      // Check for invalid/expired token in response body
      // _checkTokenValidity(map);

      log('✅ Parsed Response: $map');
      return map;
    } on SocketException {
      log('❌ Network Error: No Internet Connection');
      SnackBars.errorSnackBar(content: 'No Internet Connection');
      throw FetchDataException('No Internet connection');
    } catch (e) {
      log('❌ Unexpected Error: $e');
      throw FetchDataException(e.toString());
    }
  }

  Future<dynamic> postObjectWithoutToken({required String url, required Object body}) async {
    try {
      final token = myPref.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      log('🌐 API POST Request:');
      log('   URL: ${baseUrl + url}');
      log('   Headers: $headers');
      log('   Body: $body');

      final request = http.Request('POST', Uri.parse(baseUrl + url));
      request.body = json.encode(body);
      request.headers.addAll(headers);

      final http.StreamedResponse response = await request.send();

      log('📡 API Response:');
      log('   Status: ${response.statusCode}');
      log('   Headers: ${response.headers}');

      final map = await _returnResponse(response);
      // Check for invalid/expired token in response body
      // _checkTokenValidity(map);
      log('✅ Parsed Response: $map');
      return map;
    } on SocketException {
      log('❌ Network Error: No Internet Connection');
      SnackBars.errorSnackBar(content: 'No Internet Connection');
      throw FetchDataException('No Internet connection');
    } catch (e) {
      log('❌ Unexpected Error: $e');
      throw FetchDataException(e.toString());
    }
  }

  ///PATCH Method for JSON body requests
  Future<dynamic> patchObject({required String url, required Object body}) async {
    try {
      final token = myPref.getToken();
      if (token.isEmpty) {
        throw UnauthorisedException('No authentication token found');
      }
      final headers = {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};

      log('🌐 API PATCH Request:');
      log('   URL: ${baseUrl + url}');
      log('   Headers: $headers');
      log('   Body: $body');

      final request = http.Request('PATCH', Uri.parse(baseUrl + url));

      request.body = json.encode(body);
      request.headers.addAll(headers);

      final http.StreamedResponse response = await request.send();

      log('📡 API Response:');
      log('   Status: ${response.statusCode}');
      log('   Headers: ${response.headers}');

      final map = await _returnResponse(response);

      // Optional token validation
      // _checkTokenValidity(map);

      log('✅ Parsed Response: $map');
      return map;
    } on SocketException {
      log('❌ Network Error: No Internet Connection');
      SnackBars.errorSnackBar(content: 'No Internet Connection');
      throw FetchDataException('No Internet connection');
    } catch (e) {
      log('❌ Unexpected Error: $e');
      throw FetchDataException(e.toString());
    }
  }

  /// PUT method for JSON body requests
  Future<dynamic> put({required String url}) async {
    try {
      final token = myPref.getToken();
      if (token.isEmpty) {
        throw UnauthorisedException('No authentication token found');
      }
      final headers = {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};

      log('🌐 API PUT Request:');
      log('   URL: ${baseUrl + url}');
      log('   Headers: $headers');

      final request = http.Request('PUT', Uri.parse(baseUrl + url));
      request.headers.addAll(headers);

      final http.StreamedResponse response = await request.send();

      log('📡 API Response:');
      log('   Status: ${response.statusCode}');
      log('   Headers: ${response.headers}');

      final map = await _returnResponse(response);

      // Check for invalid/expired token in response body
      // _checkTokenValidity(map);

      log('✅ Parsed Response: $map');
      return map;
    } on SocketException {
      log('❌ Network Error: No Internet Connection');
      SnackBars.errorSnackBar(content: 'No Internet Connection');
      throw FetchDataException('No Internet connection');
    } catch (e) {
      log('❌ Unexpected Error: $e');
      throw FetchDataException(e.toString());
    }
  }

  Future<dynamic> putObject({required String url, required Object body}) async {
    try {
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${myPref.getToken()}',
      };

      log('🌐 API PUT Request:');
      log('   URL: ${baseUrl + url}');
      log('   Headers: $headers');
      log('   Body: $body');

      final request = http.Request('PUT', Uri.parse(baseUrl + url));
      request.body = json.encode(body);
      request.headers.addAll(headers);

      final http.StreamedResponse response = await request.send();

      log('📡 API Response:');
      log('   Status: ${response.statusCode}');
      log('   Headers: ${response.headers}');

      final map = await _returnResponse(response);

      // Check for invalid/expired token in response body
      // _checkTokenValidity(map);

      log('✅ Parsed Response: $map');
      return map;
    } on SocketException {
      log('❌ Network Error: No Internet Connection');
      SnackBars.errorSnackBar(content: 'No Internet Connection');
      throw FetchDataException('No Internet connection');
    } catch (e) {
      log('❌ Unexpected Error: $e');
      throw FetchDataException(e.toString());
    }
  }

  /// POST method for multipart form data requests (file uploads)
  Future<dynamic> postMultipart({
    required String url,
    required Map<String, dynamic> fields,
    List<MapEntry<String, String>>? files,
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(baseUrl + url));

      // Add authorization header
      request.headers['Authorization'] = 'Bearer ${myPref.getToken()}';

      // Add form fields
      fields.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      // Add files
      if (files != null) {
        for (final entry in files) {
          final String path = entry.value;

          // Defensive check: If the path is a URL or empty, skip it
          if (path.isEmpty || path.startsWith('http')) {
            log('⏭️ Skipping non-local file: $path');
            continue;
          }

          final file = File(path);
          if (!file.existsSync()) {
            log('⚠️ File does not exist, skipping: $path');
            continue;
          }

          final fileName = file.path.split('/').last;
          final fileExtension = fileName.split('.').last.toLowerCase();

          // Determine MIME type based on file extension
          String? mimeType;
          switch (fileExtension) {
            case 'pdf':
              mimeType = 'application/pdf';
            case 'jpg':
            case 'jpeg':
              mimeType = 'image/jpeg';
            case 'png':
              mimeType = 'image/png';
            case 'doc':
              mimeType = 'application/msword';
            case 'docx':
              mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
            default:
              mimeType = 'application/octet-stream';
          }

          request.files.add(
            await http.MultipartFile.fromPath(
              entry.key,
              entry.value,
              filename: fileName,
              contentType: MediaType.parse(mimeType),
            ),
          );
        }
      }

      log('🌐 API POST Multipart Request:');
      log('   URL: ${baseUrl + url}');
      log('   Headers: ${request.headers}');
      log('   Fields: $fields');
      log('   Files: $files');

      final http.StreamedResponse response = await request.send();

      log('📡 API Response:');
      log('   Status: ${response.statusCode}');
      log('   Headers: ${response.headers}');

      final map = await _returnResponse(response);

      // Check for invalid/expired token in response body
      // _checkTokenValidity(map);

      log('✅ Parsed Response: $map');
      return map;
    } on SocketException {
      log('❌ Network Error: No Internet Connection');
      SnackBars.errorSnackBar(content: 'No Internet Connection');
      throw FetchDataException('No Internet connection');
    } catch (e) {
      log('❌ Unexpected Error: $e');
      throw FetchDataException(e.toString());
    }
  }

  /// PUT method for multipart form data requests (file uploads)
  Future<dynamic> putMultipart({
    required String url,
    required Map<String, dynamic> fields,
    List<MapEntry<String, String>>? files,
  }) async {
    try {
      final request = http.MultipartRequest('PUT', Uri.parse(baseUrl + url));

      // Add authorization header
      request.headers['Authorization'] = 'Bearer ${myPref.getToken()}';

      // Add form fields
      fields.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      // Add files
      if (files != null) {
        for (final entry in files) {
          final String path = entry.value;

          // Defensive check: If the path is a URL or empty, skip it
          if (path.isEmpty || path.startsWith('http')) {
            log('⏭️ Skipping non-local file: $path');
            continue;
          }

          final file = File(path);
          if (!file.existsSync()) {
            log('⚠️ File does not exist, skipping: $path');
            continue;
          }

          final fileName = file.path.split('/').last;
          final fileExtension = fileName.split('.').last.toLowerCase();

          // Determine MIME type based on file extension
          String? mimeType;
          switch (fileExtension) {
            case 'pdf':
              mimeType = 'application/pdf';
            case 'jpg':
            case 'jpeg':
              mimeType = 'image/jpeg';
            case 'png':
              mimeType = 'image/png';
            case 'doc':
              mimeType = 'application/msword';
            case 'docx':
              mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
            default:
              mimeType = 'application/octet-stream';
          }

          request.files.add(
            await http.MultipartFile.fromPath(
              entry.key,
              entry.value,
              filename: fileName,
              contentType: MediaType.parse(mimeType),
            ),
          );
        }
      }

      log('🌐 API PUT Multipart Request:');
      log('   URL: ${baseUrl + url}');
      log('   Headers: ${request.headers}');
      log('   Fields: $fields');
      log('   Files: $files');

      final http.StreamedResponse response = await request.send();

      log('📡 API Response:');
      log('   Status: ${response.statusCode}');
      log('   Headers: ${response.headers}');

      final map = await _returnResponse(response);

      // Check for invalid/expired token in response body
      // _checkTokenValidity(map);

      log('✅ Parsed Response: $map');
      return map;
    } on SocketException {
      log('❌ Network Error: No Internet Connection');
      SnackBars.errorSnackBar(content: 'No Internet Connection');
      throw FetchDataException('No Internet connection');
    } catch (e) {
      log('❌ Unexpected Error: $e');
      throw FetchDataException(e.toString());
    }
  }

  /// PATCH method for multipart form data requests (file uploads)
  Future<dynamic> patchMultipart({
    required String url,
    required Map<String, dynamic> fields,
    List<MapEntry<String, String>>? files,
  }) async {
    try {
      final request = http.MultipartRequest('PATCH', Uri.parse(baseUrl + url));

      // Add authorization header
      request.headers['Authorization'] = 'Bearer ${myPref.getToken()}';

      // Add form fields
      fields.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      // Add files
      if (files != null) {
        for (final entry in files) {
          final String path = entry.value;

          if (path.isEmpty || path.startsWith('http')) {
            log('⏭️ Skipping non-local file: $path');
            continue;
          }

          final file = File(path);
          if (!file.existsSync()) {
            log('⚠️ File does not exist, skipping: $path');
            continue;
          }

          final fileName = file.path.split('/').last;
          final fileExtension = fileName.split('.').last.toLowerCase();

          String mimeType;
          switch (fileExtension) {
            case 'pdf':
              mimeType = 'application/pdf';
            case 'jpg':
            case 'jpeg':
              mimeType = 'image/jpeg';
            case 'png':
              mimeType = 'image/png';
            default:
              mimeType = 'application/octet-stream';
          }

          request.files.add(
            await http.MultipartFile.fromPath(
              entry.key,
              entry.value,
              filename: fileName,
              contentType: MediaType.parse(mimeType),
            ),
          );
        }
      }

      log('🌐 API PATCH Multipart Request:');
      log('   URL: ${baseUrl + url}');
      log('   Headers: ${request.headers}');
      log('   Fields: $fields');

      final http.StreamedResponse response = await request.send();

      log('📡 API Response:');
      log('   Status: ${response.statusCode}');

      final map = await _returnResponse(response);
      log('✅ Parsed Response: $map');
      return map;
    } on SocketException {
      log('❌ Network Error: No Internet Connection');
      SnackBars.errorSnackBar(content: 'No Internet Connection');
      throw FetchDataException('No Internet connection');
    } catch (e) {
      log('❌ Unexpected Error: $e');
      throw FetchDataException(e.toString());
    }
  }

  /// DELETE method for requests with authorization header
  Future<dynamic> delete({required String url}) async {
    try {
      final token = myPref.getToken();
      if (token.isEmpty) {
        throw UnauthorisedException('No authentication token found');
      }
      final headers = {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};

      log('🌐 API DELETE Request:');
      log('   URL: ${baseUrl + url}');
      log('   Headers: $headers');

      final request = http.Request('DELETE', Uri.parse(baseUrl + url));
      request.headers.addAll(headers);

      final http.StreamedResponse response = await request.send();

      log('📡 API Response:');
      log('   Status: ${response.statusCode}');
      log('   Headers: ${response.headers}');

      final map = await _returnResponse(response);

      // Check for invalid/expired token in response body
      // _checkTokenValidity(map);

      log('✅ Parsed Response: $map');
      return map;
    } on SocketException {
      log('❌ Network Error: No Internet Connection');
      SnackBars.errorSnackBar(content: 'No Internet Connection');
      throw FetchDataException('No Internet connection');
    } catch (e) {
      log('❌ Unexpected Error: $e');
      throw FetchDataException(e.toString());
    }
  }

  Future<dynamic> deleteObject({required String url, required Object body}) async {
    try {
      final token = myPref.getToken();
      if (token.isEmpty) {
        throw UnauthorisedException('No authentication token found');
      }
      final headers = {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};

      log('🌐 API DELETE Request:');
      log('   URL: ${baseUrl + url}');
      log('   Headers: $headers');
      log('   Body: $body');

      final request = http.Request('DELETE', Uri.parse(baseUrl + url));
      request.body = json.encode(body);
      request.headers.addAll(headers);

      final http.StreamedResponse response = await request.send();

      log('📡 API Response:');
      log('   Status: ${response.statusCode}');
      log('   Headers: ${response.headers}');

      final map = await _returnResponse(response);

      // Check for invalid/expired token in response body
      // _checkTokenValidity(map);

      log('✅ Parsed Response: $map');
      return map;
    } on SocketException {
      log('❌ Network Error: No Internet Connection');
      SnackBars.errorSnackBar(content: 'No Internet Connection');
      throw FetchDataException('No Internet connection');
    } catch (e) {
      log('❌ Unexpected Error: $e');
      throw FetchDataException(e.toString());
    }
  }

  /// Handle HTTP response and return parsed data
  Future<dynamic> _returnResponse(http.StreamedResponse response) async {
    final responseString = await response.stream.bytesToString();

    switch (response.statusCode) {
      case 200:
        final responseJson = json.decode(responseString);
        return responseJson;

      case 201:
        final responseJson = json.decode(responseString);
        return responseJson;
      case 400:
        showErrorSheet(ErrorModel.fromJson(json.decode(responseString)).message ?? 'Bad Request');
        throw BadRequestException(
          ErrorModel.fromJson(json.decode(responseString)).message ?? 'Bad Request',
        );
      case 401:
        final responseJson = json.decode(responseString);
        final message = responseJson['message']?.toString();

        // Check for token expiry on 401 status
        if (message == "Invalid or expired token" ||
            message == "Invalid token" ||
            (message?.toLowerCase().contains("invalid") == true &&
                message?.toLowerCase().contains("expired") == true &&
                message?.toLowerCase().contains("token") == true)) {
          log('🔑 401 Unauthorized - Token Expired: $message');
          await _handleTokenExpiry();
          return responseJson; // Return response but don't throw exception
        }

        // For non-token-expiry 401 errors (like login failures), return the response
        // so the caller can handle it (e.g., show specific error messages)
        log('⚠️ 401 Unauthorized - Authentication Error: $message');
        showErrorSheet(message ?? 'Unauthorized');
        return responseJson; // Return response instead of throwing

      case 403:
        showErrorSheet(ErrorModel.fromJson(json.decode(responseString)).message ?? 'Forbidden');
        throw UnauthorisedException(
          ErrorModel.fromJson(json.decode(responseString)).message ?? 'Forbidden',
        );

      case 404:
        showErrorSheet(ErrorModel.fromJson(json.decode(responseString)).message ?? 'Not Found');
        throw FetchDataException(
          ErrorModel.fromJson(json.decode(responseString)).message ?? 'Not Found',
        );

      case 409:
        throw BadRequestException(
          ErrorModel.fromJson(json.decode(responseString)).message ?? 'Conflict Error',
        );
      case 502:
        showErrorSheet('Server is down. Please try again later.');
        throw BadRequestException('Server is down. Please try again later.');

      case 500:
      default:
        showErrorSheet(
          ErrorModel.fromJson(json.decode(responseString)).message ?? 'Conflict Error',
        );

        throw FetchDataException(
          'Error occurred while communicating with Server. Status Code: ${response.statusCode}',
        );
    }
  }
}
