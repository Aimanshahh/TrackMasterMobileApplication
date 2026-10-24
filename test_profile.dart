import 'dart:convert';
import 'dart:io';

const String hash =
    "\$2y\$10\$GXKzm8MTKqyiVYTLo5g9DOHcvoa8vjRCLV8/ToQSq7wZ8gcnNsLuC";

Future<void> testEndpoint(HttpClient client, String endpoint,
    {String method = 'GET'}) async {
  try {
    final url = 'http://45.84.138.70/api$endpoint?user_api_hash=$hash';
    print('Testing $method $url ...');

    HttpClientRequest req;
    if (method == 'POST') {
      req = await client.postUrl(Uri.parse('http://45.84.138.70/api$endpoint'));
      req.headers.set('content-type', 'application/json');
      req.headers.set('accept', 'application/json');
      req.write(jsonEncode({"user_api_hash": hash}));
    } else {
      req = await client.getUrl(Uri.parse(url));
      req.headers.set('accept', 'application/json');
    }

    final resp = await req.close();
    final body = await resp.transform(utf8.decoder).join();

    print('STATUS: ${resp.statusCode}');
    print('RESPONSE BODY:');
    print(body);
    print('-----------------------------------------');
  } catch (e) {
    print('FAILED $endpoint: $e');
    print('-----------------------------------------');
  }
}

Future<void> main() async {
  final client = HttpClient();
  try {
    // Probe common GPSWOX user info/profile endpoints
    await testEndpoint(client, '/get_user_info');
    await testEndpoint(client, '/get_profile');
    await testEndpoint(client, '/profile');
    await testEndpoint(client, '/update_user_profile', method: 'GET');
    await testEndpoint(client, '/update_user_profile', method: 'POST');
  } finally {
    client.close();
  }
}
