package main

import "fmt"

// 选择雨声采样
func track(level int) string {
	if level > 3 {
		return "storm.wav"
	}
	return "rain.wav"
}

func main() {
	level := 5
	file := track(level)
	fmt.Println("Play", file)
}
