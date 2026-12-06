import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:proxy_baseline_app/proxy_dio.dart';  // Dio
import 'package:proxy_baseline_app/proxy_http.dart'; // http

// >>> STEP: after you create lib/proxy_http_client.dart from the document,
//     import it here, e.g.  import 'proxy_http_client.dart';

final logger = Logger();

void main() => runApp(const BaselineApp());

class BaselineApp extends StatelessWidget {
  const BaselineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Proxy Baseline',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _urlCtrl = TextEditingController(text: 'https://api.ipify.org?format=json');
  String _output = 'Tap a button to send a request.';
  bool _busy = false;

  // ---------------------------------------------------------------------------
  // Dio request. Right now this is Flutter's default and IGNORES the device
  // proxy. >>> STEP: replace the body of this method with the Dio snippet
  // from the document (or call the document's ProxyHttpClient here).
  // ---------------------------------------------------------------------------
  Future<String> _callWithDio(String url) async {
    final dio = await createProxyAwareDio();
    final response = await dio.get(url);
    return 'Dio → HTTP ${response.statusCode}\n${response.data}';
  }

  // ---------------------------------------------------------------------------
  // http request. Right now this is Flutter's default and IGNORES the device
  // proxy. >>> STEP: replace the body of this method with the http snippet
  // from the document (or call the document's ProxyHttpClient here).
  // ---------------------------------------------------------------------------
  Future<String> _callWithHttp(String url) async {
    final client = await createProxyAwareClient();
    final response = await client.get(Uri.parse(url));
    return 'http → HTTP ${response.statusCode}\n${response.body}';
  }

  Future<void> _run(Future<String> Function(String) call) async {
    setState(() {
      _busy = true;
      _output = 'Sending…';
    });
    final url = _urlCtrl.text.trim();
    String result;
    try {
      result = await call(url);
    } catch (e) {
      result = 'Request failed: $e';
    }
    logger.i(result);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _output = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Proxy Baseline App')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _urlCtrl,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'URL to request',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Build: TESTMU_BUILD = ${bool.fromEnvironment('TESTMU_BUILD')}',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: FilledButton(
                onPressed: _busy ? null : () => _run(_callWithDio),
                child: const Text('Call with Dio'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: _busy ? null : () => _run(_callWithHttp),
                child: const Text('Call with http'),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          SelectableText(_output,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
        ],
      ),
    );
  }
}
