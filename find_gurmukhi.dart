import 'dart:convert';
import 'dart:io';

void main() {
  final file = File(r'd:\local\TrackMaster-main (1)\TrackMaster-main\assets\translations\pa.json');
  final content = file.readAsStringSync();
  final data = json.decode(content);

  final gurmukhiRx = RegExp(r'[\u0a00-\u0a7f]');

  void findGurmukhi(dynamic d, [String path = '']) {
    if (d is Map) {
      d.forEach((k, v) {
        findGurmukhi(v, path.isEmpty ? k : '$path.$k');
      });
    } else if (d is List) {
      for (var i = 0; i < d.length; i++) {
        findGurmukhi(d[i], '$path[$i]');
      }
    } else if (d is String) {
      if (gurmukhiRx.hasMatch(d)) {
        print('$path: $d');
      }
    }
  }

  findGurmukhi(data);
}
