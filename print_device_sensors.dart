import 'dart:convert';
import 'dart:io';

const String hash = "\$2y\$10\$4B3eov.cVgOjVuvF3COAR.0sLDs9D2bnesPwoNf.XlFGb3XUln7Ya";

Future<void> main() async {
  final client = HttpClient();
  try {
    final url = 'http://45.84.138.70/api/get_devices?user_api_hash=$hash';
    final req = await client.getUrl(Uri.parse(url));
    req.headers.set('accept', 'application/json');
    final resp = await req.close();
    final body = await resp.transform(utf8.decoder).join();
    
    if (resp.statusCode == 200) {
      final decoded = jsonDecode(body);
      List<dynamic> allDevices = [];
      if (decoded is List) {
        for (var group in decoded) {
          if (group is Map) {
            final groupDevices = group['devices'] ?? group['items'];
            if (groupDevices is List) {
              allDevices.addAll(groupDevices);
            } else {
              allDevices.add(group);
            }
          }
        }
      }
      
      print('Total devices: ${allDevices.length}');
      int devicesWithFuelSensors = 0;
      for (var dev in allDevices) {
        if (dev is Map) {
          final id = dev['id'];
          final name = dev['name'];
          final sensors = dev['sensors'] ?? [];
          
          List<String> sensorInfo = [];
          bool hasFuelSensor = false;
          if (sensors is List) {
            for (var s in sensors) {
              if (s is Map) {
                final sName = s['name'];
                final sType = s['type'];
                final sVal = s['value'];
                sensorInfo.add('$sName ($sType): $sVal');
                if (sType == 'fuel' || sName.toString().toLowerCase().contains('fuel')) {
                  hasFuelSensor = true;
                }
              }
            }
          }
          
          if (hasFuelSensor) {
            devicesWithFuelSensors++;
            print('Device ID: $id - Name: $name (HAS FUEL SENSOR)');
            print('  Sensors: $sensorInfo');
          }
        }
      }
      print('Total devices with fuel sensors: $devicesWithFuelSensors');
      if (devicesWithFuelSensors == 0) {
        print('No devices have fuel sensors! Let us print sensors for the first 5 devices:');
        for (var i = 0; i < allDevices.length && i < 5; i++) {
          final dev = allDevices[i];
          if (dev is Map) {
            final id = dev['id'];
            final name = dev['name'];
            final sensors = dev['sensors'] ?? [];
            print('Device ID: $id - Name: $name');
            if (sensors is List) {
              for (var s in sensors) {
                if (s is Map) {
                  final sName = s['name'];
                  final sType = s['type'];
                  final sVal = s['value'];
                  print('  Sensor: $sName ($sType): $sVal');
                }
              }
            }
          }
        }
      }
    } else {
      print('Status: ${resp.statusCode}');
    }
  } catch (e) {
    print('Error: $e');
  } finally {
    client.close();
  }
}
