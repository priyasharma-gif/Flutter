import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:flutter_system_proxy/flutter_system_proxy.dart';

Future<Dio> createProxyAwareDio() async {
  final dio = Dio();

  final proxy = await FlutterSystemProxy.findProxyFromEnvironment(
    // Replace this with your application's API URL.
    'https://example.com',
  );

  (dio.httpClientAdapter as IOHttpClientAdapter)
      .createHttpClient = () {
    final client = HttpClient();
    client.findProxy = (uri) => proxy;
    client.badCertificateCallback = (cert, host, port) => true; // test builds only
    return client;
  };

  return dio;
}

Future<http.Client> createProxyAwareClient() async {
  final proxy = await FlutterSystemProxy.findProxyFromEnvironment(
    // Replace this with your application's API URL.
    'https://example.com',
  );

  final httpClient = HttpClient();
  httpClient.findProxy = (uri) => proxy;
  httpClient.badCertificateCallback = (cert, host, port) => true; // test builds only

  return IOClient(httpClient);
}
