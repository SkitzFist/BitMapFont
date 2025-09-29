package main

import rl "vendor:raylib"

import "core:fmt"

main :: proc() {
	rl.InitWindow(1280, 720, "BitMapFont Generator")
	defer rl.CloseWindow()
	rl.IsWindowState({.VSYNC_HINT, .WINDOW_RESIZABLE})


	for !rl.WindowShouldClose() {
		//input

		//update

		//render
	}
}
