// 选择雨声采样
fun track(level: Int): String {
    if (level > 3) {
        return "storm.wav"
    }
    return "rain.wav"
}

fun main() {
    val level = 5
    val file = track(level)
    println("Play $file")
}
