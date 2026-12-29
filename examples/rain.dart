// 选择雨声采样
String track(int level) {
  if (level > 3) {
    return "storm.wav";
  }
  return "rain.wav";
}

void main() {
  final level = 5;
  final file = track(level);
  print("Play $file");
}
