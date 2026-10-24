import 'dart:convert';
import 'dart:io';

const String hash = "\$2y\$10\$4B3eov.cVgOjVuvF3COAR.0sLDs9D2bnesPwoNf.XlFGb3XUln7Ya";

Future<void> testGenerateReportJson(HttpClient client) async {
  try {
    final payload = {
      "user_api_hash": hash,
      "type": 6, // Fuel report type
      "devices": [1349],
      "date_from": "2026-06-18 00:00:00",
      "date_to": "2026-06-25 23:59:59",
      "format": "json", // Request JSON format
    };
    
    final url = 'http://45.84.138.70/api/generate_report';
    print('Sending POST payload to $url:');
    print(jsonEncode(payload));
    
    final req = await client.postUrl(Uri.parse(url));
    req.headers.set('content-type', 'application/json');
    req.headers.set('accept', 'application/json');
    req.write(jsonEncode(payload));
    
    final resp = await req.close();
    final body = await resp.transform(utf8.decoder).join();
    
    print('STATUS: ${resp.statusCode}');
    print('RESPONSE BODY:');
    print(body);
  } catch (e) {
    print('ERROR: $e');
  }
}

Future<void> main() async {
  final client = HttpClient();
  try {
    await testGenerateReportJson(client);
  } finally {
    client.close();
  }
}
