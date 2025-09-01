package main

import "core:fmt"
import "core:math"
import "core:strings"

import rl "vendor:raylib"

import "ui"

Settings :: struct {
	data: SettingsData,
	gfx:  SettingsGraphics,
}

SettingsData :: struct {
	cellSizeX: u8,
	cellSizeY: u8,
	columns:   u8,
	rows:      u8,
}

SettingsGraphics :: struct {
	cellSizeX: ui.InputField,
	cellSizeY: ui.InputField,
}

settings_input :: proc(settings: ^SettingsData)

settings_update :: proc(settings: ^SettingsData)

settings_render :: proc(settings: ^Settings, startX, startY: i32) {
	data := &settings.data
	gfx := &settings.gfx

	fontsize: i32 : 16

	width := rl.GetScreenWidth() / 2 // todo, compute from ui lib
	rl.DrawRectangle(startX, 0, width, rl.GetScreenHeight(), rl.RAYWHITE)
	rl.DrawLine(startX, 0, startX, rl.GetScreenHeight(), rl.BLACK)

	x: i32 = startX + i32((f32(rl.GetScreenWidth()) * 0.05))
	y := startY

	strBuf: [32]u8

	//cell Size x
	draw_input(&x, &y, fontsize, "Cell Size X", &gfx.cellSizeX, strBuf[:], width)
	draw_input(&x, &y, fontsize, "Cell Size Y", &gfx.cellSizeY, strBuf[:], width)
}

draw_input :: proc(
	xS, yS: ^i32,
	fontsize: i32,
	title: cstring,
	inputF: ^ui.InputField,
	strBuf: []u8,
	width: i32,
) {
	x := xS^
	y := yS^

	rl.DrawText(title, x, y, fontsize, rl.BLACK)
	y += i32(rl.MeasureTextEx(rl.GetFontDefault(), title, f32(fontsize), 1.0).y)

	inputStr := to_cstring(strBuf[:], string(inputF.input[:inputF.length]))
	inputMeasure := rl.MeasureTextEx(rl.GetFontDefault(), inputStr, f32(fontsize), 1.0)
	inputWidth: i32 = i32(f32(width) * 0.5)
	inputHeight: i32 = math.max(i32(inputMeasure.y + 4), 10)
	rl.DrawRectangleLines(x, y, inputWidth, inputHeight, rl.BLACK)

	rl.DrawText(inputStr, x + 5, y + 1, fontsize, rl.BLACK)

	padding :: 5
	y += inputHeight + padding

	xS^ = x
	yS^ = y
}

to_cstring :: proc(buf: []u8, str: string) -> cstring {
	n := len(str)
	assert(len(buf) >= n + 1, "buffer to small")

	for i in 0 ..< n {
		buf[i] = str[i]
	}

	buf[n] = 0

	return cstring(raw_data(buf[:n + 1]))
}
