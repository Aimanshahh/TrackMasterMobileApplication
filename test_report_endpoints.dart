import 'dart:convert';
import 'dart:io';

const String hash = "\$2y\$10\$4B3eov.cVgOjVuvF3COAR.0sLDs9D2bnesPwoNf.XlFGb3XUln7Ya";

Future<void> probeEndpoint(HttpClient client, String endpoint) async {
  try {
    final payload = {
      "user_api_hash": hash,
      "type": 6,
      "devices": [1349],
      "date_from": "2026-06-18 00:00:00",
      "date_to": "2026-06-25 23:59:59",
    };
    
    final url = 'http://45.84.138.70/api$endpoint';
    print('Probing POST $url ...');
    
    final req = await client.postUrl(Uri.parse(url));
    req.headers.set('content-type', 'application/json');
    req.headers.set('accept', 'application/json');
    req.write(jsonEncode(payload));
    
    final resp = await req.close();
    final body = await resp.transform(utf8.decoder).join();
    
    print('STATUS: ${resp.statusCode}');
    if (resp.statusCode != 404) {
      print('RESPONSE BODY: $body');
    } else {
      print('404 Not Found');
    }
    print('-----------------------------------------');
  } catch (e) {
    print('ERROR probing $endpoint: $e');
    print('-----------------------------------------');
  }
}

Future<void> main() async {
  final client = HttpClient();
  try {
    await probeEndpoint(client, '/get_report_data');
    await probeEndpoint(client, '/report_data');
    await probeEndpoint(client, '/get_report');
    await probeEndpoint(client, '/reports/get');
    await probeEndpoint(client, '/report/get');
  } finally {
    client.close();
  }
}
