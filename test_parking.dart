import 'dart:convert';
import 'dart:io';

const String baseUrl = "http://45.85.147.132/api";

List<dynamic> extractDevices(dynamic raw) {
  List<dynamic> devices = [];
  if (raw is List) {
    bool isGroupList = false;
    for (final dynamic item in raw) {
      if (item is Map) {
        final dynamic groupDevices = item['devices'] ?? item['items'];
        if (groupDevices is List) {
          isGroupList = true;
          devices.addAll(groupDevices);
        }
      }
    }
    if (!isGroupList) {
      devices = raw;
    }
  } else if (raw is Map) {
    final dynamic inner =
        raw['devices'] ?? raw['data'] ?? raw['result'] ?? raw['items'];
    if (inner is List) {
      bool isGroupList = false;
      for (final dynamic item in inner) {
        if (item is Map) {
          final dynamic groupDevices = item['devices'] ?? item['items'];
          if (groupDevices is List) {
            isGroupList = true;
            devices.addAll(groupDevices);
          }
        }
      }
      if (!isGroupList) {
        devices = inner;
      }
    } else {
      final List<dynamic> mapValues = raw.values.toList();
      bool isGroupMap = false;
      for (final dynamic item in mapValues) {
        if (item is Map) {
          final dynamic groupDevices = item['devices'] ?? item['items'];
          if (groupDevices is List) {
            isGroupMap = true;
            devices.addAll(groupDevices);
          }
        }
      }
      if (!isGroupMap) {
        devices = mapValues;
      }
    }
  }
  return devices;
}

Future<void> main(List<String> args) async {
  final client = HttpClient();
  
  final List<String> hashesToTry = [];
  if (args.isNotEmpty) {
    hashesToTry.add(args[0]);
  } else {
    hashesToTry.addAll([
      "\$2y\$10\$4B3eov.cVgOjVuvF3COAR.0sLDs9D2bnesPwoNf.XlFGb3XUln7Ya",
      "\$2y\$10\$GXKzm8MTKqyiVYTLo5g9DOHcvoa8vjRCLV8/ToQSq7wZ8gcnNsLuC",
    ]);
  }

  String? activeHash;
  dynamic geofencesResponse;

  try {
    print('=== STEP 1: Resolving a valid User API Hash ===');
    for (final h in hashesToTry) {
      print('Testing user_api_hash: $h');
      final getGeofencesUrl = '$baseUrl/get_geofences?user_api_hash=$h';
      
      try {
        final req = await client.getUrl(Uri.parse(getGeofencesUrl));
        req.headers.set('accept', 'application/json');
        final resp = await req.close();
        final body = await resp.transform(utf8.decoder).join();
        
        if (resp.statusCode == 200) {
          final decoded = jsonDecode(body);
          if (decoded is List || (decoded is Map && decoded['status'] != 0)) {
            activeHash = h;
            geofencesResponse = decoded;
            print('-> Success! Using this hash.\n');
            break;
          } else {
            print('-> Server returned error: $body\n');
          }
        } else {
          print('-> Server returned status: ${resp.statusCode}\n');
        }
      } catch (e) {
        print('-> Error testing hash: $e\n');
      }
    }

    if (activeHash == null) {
      print('❌ ERROR: No working API hash found.');
      print('Please run the script with a valid hash as an argument:');
      print('  dart test_parking.dart <YOUR_USER_API_HASH>');
      return;
    }

    print('=== STEP 2: Fetching current Geofences ===');
    print('RAW RESPONSE: $geofencesResponse');
    
    print('\n=== STEP 3: Fetching Devices to get a Valid ID and Location ===');
    final getDevicesUrl = '$baseUrl/get_devices?user_api_hash=$activeHash';
    print('GET: $getDevicesUrl');
    
    var req = await client.getUrl(Uri.parse(getDevicesUrl));
    req.headers.set('accept', 'application/json');
    var resp = await req.close();
    var body = await resp.transform(utf8.decoder).join();
    
    print('STATUS: ${resp.statusCode}');
    print('RAW GET_DEVICES RESPONSE: $body');
    
    int? testDeviceId;
    double? testLat;
    double? testLng;
    
    if (resp.statusCode == 200) {
      final decoded = jsonDecode(body);
      final List<dynamic> devices = extractDevices(decoded);
      print('Parsed ${devices.length} devices from the response.');
      
      if (devices.isNotEmpty) {
        dynamic selectedDevice;
        for (final device in devices) {
          if (device is Map) {
            final deviceData = device['device_data'];
            if (deviceData != null) {
              final lat = double.tryParse(deviceData['lat']?.toString() ?? '');
              final lng = double.tryParse(deviceData['lng']?.toString() ?? '');
              if (lat != null && lng != null && lat != 0.0 && lng != 0.0) {
                selectedDevice = device;
                testLat = lat;
                testLng = lng;
                break;
              }
            }
          }
        }

        if (selectedDevice == null) {
          selectedDevice = devices.first;
          if (selectedDevice is Map) {
            final deviceData = selectedDevice['device_data'];
            if (deviceData != null) {
              testLat = double.tryParse(deviceData['lat']?.toString() ?? '');
              testLng = double.tryParse(deviceData['lng']?.toString() ?? '');
            }
          }
        }

        if (selectedDevice is Map) {
          testDeviceId = selectedDevice['id'];
          print('Selected test device: ${selectedDevice['name']} (ID: $testDeviceId), Location: ($testLat, $testLng)');
        }
      } else {
        print('No devices found after parsing.');
      }
    } else {
      print('Failed to load devices: $body');
    }
    
    if (testDeviceId != null && testLat != null && testLng != null && testLat != 0.0) {
      print('\n=== STEP 4: Attempting to Add Geofence (Activate Parking Guard) ===');
      final addGeofenceUrl = '$baseUrl/add_geofence';
      print('POST: $addGeofenceUrl');
      
      final postReq = await client.postUrl(Uri.parse(addGeofenceUrl));
      postReq.headers.set('content-type', 'application/json');
      postReq.headers.set('accept', 'application/json');
      
      final Map<String, dynamic> requestBody = {
        'user_api_hash': activeHash,
        'name': 'Parking_Lock_$testDeviceId',
        'type': 'circle',
        'polygon': '',
        'center': '{"lat":$testLat,"lng":$testLng}',
        'radius': 50,
        'device_id': testDeviceId,
        'polygon_color': '#FF0000',
      };
      
      print('Payload: ${jsonEncode(requestBody)}');
      postReq.add(utf8.encode(jsonEncode(requestBody)));
      
      final postResp = await postReq.close();
      final postBody = await postResp.transform(utf8.decoder).join();
      
      print('STATUS: ${postResp.statusCode}');
      print('RESPONSE BODY: $postBody');
    } else {
      print('\nSkipping Step 4: No valid device coordinates available.');
    }
    
  } catch (e) {
    print('ERROR: $e');
  } finally {
    client.close();
  }
}
