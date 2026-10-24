import 'dart:convert';
import 'dart:io';

const String hash = "\$2y\$10\$GXKzm8MTKqyiVYTLo5g9DOHcvoa8vjRCLV8/ToQSq7wZ8gcnNsLuC";

Future<void> main() async {
  final client = HttpClient();
  try {
    final url = 'http://45.84.138.70/api/get_devices?user_api_hash=$hash';
    print('Sending GET request to $url');
    
    final req = await client.getUrl(Uri.parse(url));
    req.headers.set('accept', 'application/json');
    
    final resp = await req.close();
    final body = await resp.transform(utf8.decoder).join();
    
    print('STATUS: ${resp.statusCode}');
    if (resp.statusCode == 200) {
      final decoded = jsonDecode(body);
      print('DECODED RESPONSE TYPE: ${decoded.runtimeType}');
      if (decoded is List) {
        print('Total devices returned: ${decoded.length}');
        for (var dev in decoded) {
          if (dev is Map) {
            print('ID: ${dev['id']}, Name: ${dev['name']}, Plate: ${dev['plate_number']}');
          }
        }
      } else if (decoded is Map) {
        print('Response is a Map:');
        decoded.forEach((key, val) {
          print('Key: $key');
          if (val is Map) {
            final items = val['devices'] ?? val['items'] ?? [];
            print('  Contains nested items: ${items.length}');
            for (var item in items) {
              print('    Device ID: ${item['id']}, Name: ${item['name']}');
            }
          }
        });
      } else {
        print('Raw Body: $body');
      }
    } else {
      print('Error Body: $body');
    }
  } catch (e) {
    print('ERROR: $e');
  } finally {
    client.close();
  }
}
