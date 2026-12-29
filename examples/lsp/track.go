package main

// track 根据雨量等级选择音频文件。
func track(level int) string {
	if level > 3 {
		return "storm.wav"
	}
	return "rain.wav"
}
