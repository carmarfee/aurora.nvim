package main

import "fmt"

func main() {
	level := 5
	choose := track
	file := choose(level)
	fmt.Println("Play", file)
}
