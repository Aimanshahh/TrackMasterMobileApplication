import 'dart:io';

void main() {
  final src = File(r'C:\Users\Microsoft\.gemini\antigravity-ide\brain\5d6fc07d-98a6-470b-b657-c6135d328f60\media__1783421894595.png');
  final dstDir = Directory(r'd:\local\TrackMaster-main (1)\TrackMaster-main\assets\images');
  final dst = File('${dstDir.path}/track_master_logo.png');

  try {
    if (!dstDir.existsSync()) {
      dstDir.createSync(recursive: true);
    }
    src.copySync(dst.path);
    print('================================================');
    print('SUCCESS: track_master_logo.png copied successfully!');
    print('================================================');
  } catch (e) {
    print('Error copying logo file: $e');
  }
}
