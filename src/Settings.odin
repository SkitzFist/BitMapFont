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

SettingsGraphics :: struct {}
