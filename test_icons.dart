import 'dart:io';

void main() {
  final path = r'C:\Users\Microsoft\AppData\Local\Pub\Cache\hosted\pub.dev\hugeicons-1.1.7\lib\hugeicons.dart';
  final file = File(path);
  if (!file.existsSync()) {
    print('File does not exist: $path');
    return;
  }
  
  final lines = file.readAsLinesSync();
  final keywords = ['speed', 'dash', 'location', 'calendar', 'file', 'plane', 'airplane', 'info', 'power', 'analytics', 'invoice', 'route', 'map', 'timer', 'clock', 'setting', 'geofence', 'geo'];
  
  print('Searching hugeicons.dart...');
  int count = 0;
  for (var line in lines) {
    if (line.contains('static const List<List<dynamic>>')) {
      final name = line.split('static const List<List<dynamic>>').last.split('=').first.trim();
      final nameLower = name.toLowerCase();
      if (keywords.any((kw) => nameLower.contains(kw))) {
        print('  $name');
        count++;
        if (count > 150) {
          print('... and more');
          break;
        }
      }
    }
  }
}
