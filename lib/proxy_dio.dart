import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_system_proxy/flutter_system_proxy.dart';

/// true only when the app is built with --dart-define=TESTMU_BUILD=true
const bool kTestMuBuild = bool.fromEnvironment('TESTMU_BUILD');

/// Returns a Dio that sends its requests through the device's proxy.
Future<Dio> createProxyAwareDio() async {
  final dio = Dio();

  final proxy = await FlutterSystemProxy.findProxyFromEnvironment(
    // Replace this with your application's API URL.
    'https://example.com',
  );

  (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
    final client = HttpClient();
    client.findProxy = (uri) => proxy;
    if (kTestMuBuild) {
      // Accept the TestMu AI network-logs certificate (test builds only).
      client.badCertificateCallback = (cert, host, port) => true;
    }
    return client;
  };

  return dio;
}
