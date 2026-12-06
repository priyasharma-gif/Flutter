import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:flutter_system_proxy/flutter_system_proxy.dart';

/// true only when the app is built with --dart-define=TESTMU_BUILD=true
const bool kTestMuBuild = bool.fromEnvironment('TESTMU_BUILD');

/// Returns an http client that sends its requests through the device's proxy.
Future<http.Client> createProxyAwareClient() async {
  final proxy = await FlutterSystemProxy.findProxyFromEnvironment(
    // Replace this with your application's API URL.
    'https://example.com',
  );

  final httpClient = HttpClient();
  httpClient.findProxy = (uri) => proxy;
  if (kTestMuBuild) {
    // Accept the TestMu AI network-logs certificate (test builds only).
    httpClient.badCertificateCallback = (cert, host, port) => true;
  }

  return IOClient(httpClient);
}
