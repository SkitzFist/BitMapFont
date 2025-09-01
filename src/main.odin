package main

import "core:fmt"
import "core:time"

import UI "ui"
import rl "vendor:raylib"


main :: proc() {
	// width := rl.GetScreenWidth()
	// height := rl.GetScreenHeight()

	// rl.InitWindow(width, height, "Skz - bmp font generator")
	// defer rl.CloseWindow()

	// rl.SetWindowState({rl.ConfigFlag.WINDOW_RESIZABLE})

	// isRunning := true

	ui := UI.create_ui()

	start: time.Time
	end: time.Time

	fmt.println("Child count test")

	start = time.now()
	elem_0 := UI.add_element(&ui, &UI.ROOT, "elem_0")
	end = time.now()
	fmt.println("Duration:", time.diff(start, end))
	UI.ui_print(&ui)
	fmt.println("---")

	start = time.now()
	elem_1 := UI.add_element(&ui, &elem_0, "elem_1")
	end = time.now()
	fmt.println("Duration:", time.diff(start, end))
	UI.ui_print(&ui)
	fmt.println("---")

	start = time.now()
	elem_2 := UI.add_element(&ui, &UI.ROOT, "elem_2")
	end = time.now()
	fmt.println("Duration:", time.diff(start, end))
	UI.ui_print(&ui)
	fmt.println("---")

	start = time.now()
	elem_3 := UI.add_element(&ui, &elem_2, "elem_3")
	end = time.now()
	fmt.println("Duration:", time.diff(start, end))
	UI.ui_print(&ui)
	fmt.println("---")

	start = time.now()
	elem_4 := UI.add_element(&ui, &elem_0, "elem_4")
	end = time.now()
	fmt.println("Duration:", time.diff(start, end))
	UI.ui_print(&ui)
	fmt.println("---")

	fmt.println("Index elem 4:", UI.get_index(&ui, &elem_0))

	//loop
	// for isRunning && !rl.WindowShouldClose() {
	// 	input(&isRunning)
	// 	update()
	// 	render(&settings)
	// }
}

input :: proc(isRunning: ^bool) {
	if rl.IsKeyReleased(rl.KeyboardKey.ESCAPE) {
		isRunning^ = false
	}
}

update :: proc() {

}

render :: proc(settings: ^Settings) {
	rl.BeginDrawing()
	rl.ClearBackground(rl.RAYWHITE)

	paddingPerc: f32 = 0.02
	xPadding := i32(f32(rl.GetScreenWidth()) * paddingPerc)
	yPadding := i32(f32(rl.GetScreenHeight()) * paddingPerc)

	x, y: i32
	for row in 0 ..< settings.data.rows {
		for col in 0 ..< settings.data.columns {
			x = xPadding + i32(col * settings.data.cellSizeX)
			y = yPadding + i32(row * settings.data.cellSizeY)
			rl.DrawRectangleLines(
				x,
				y,
				i32(settings.data.cellSizeX),
				i32(settings.data.cellSizeY),
				rl.BLACK,
			)
		}
	}

	settings_render(settings, rl.GetScreenWidth() / 2, yPadding)

	rl.EndDrawing()
}
