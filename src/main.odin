package main

import "core:fmt"
import "core:time"

import UI "ui"
import rl "vendor:raylib"

NODE_COUNT :: 20

main :: proc() {
	width: i32 = 800
	height: i32 = 600

	rl.InitWindow(width, height, "Skz - bmp font generator")
	defer rl.CloseWindow()

	rl.SetWindowState({rl.ConfigFlag.WINDOW_RESIZABLE})

	isRunning := true

	ui := UI.create_ui(UI.SizeFixed{value = 800}, UI.SizeFixed{value = 600})
	UI.add_random_nodes(&ui, NODE_COUNT)

	UI.ui_print(&ui)

	start := time.now()
	treeData := UI.compute_as_tree(&ui)
	dur := time.diff(start, time.now())
	fmt.println("compute duration:", dur)

	for isRunning && !rl.WindowShouldClose() {
		input(&isRunning, &ui, &treeData)
		update(&ui)
		render(&ui, treeData)
	}
}

input :: proc(isRunning: ^bool, ui: ^UI.Ui, treeData: ^UI.TreeData) {
	if rl.IsKeyReleased(rl.KeyboardKey.ESCAPE) {
		isRunning^ = false
	} else if rl.IsKeyPressed(rl.KeyboardKey.Q) {
		ui := UI.create_ui(UI.SizeFixed{value = 800}, UI.SizeFixed{value = 600})
		UI.add_random_nodes(&ui, NODE_COUNT)

		start := time.now()
		treeData^ = UI.compute_as_tree(&ui)
		dur := time.diff(start, time.now())
		fmt.println("compute duration:", dur)
	}
}

update :: proc(ui: ^UI.Ui) {

}

render :: proc(ui: ^UI.Ui, treeData: UI.TreeData) {
	rl.BeginDrawing()
	rl.ClearBackground(rl.RAYWHITE)

	rect: rl.Rectangle = {0, 0, UI.NODE_SIZE, UI.NODE_SIZE}
	parentRect: rl.Rectangle = {0, 0, UI.NODE_SIZE, UI.NODE_SIZE}
	buf: [32]u8
	for i in 0 ..< ui.length {
		rect.x = f32(treeData.x[i])
		rect.y = f32(treeData.nodeDepth[i] * (UI.NODE_SIZE + UI.NODE_PADDING) + 100)
		rl.DrawRectangleRounded(rect, 0.1, 8, rl.GRAY)
		rl.DrawText(
			UI.to_cstring(buf[:], ui.attributes.name[i]),
			i32(rect.x + 10),
			i32(rect.y + 10),
			12,
			rl.WHITE,
		)

		//draw line to parent
		parentIndex := treeData.parent[i]
		if parentIndex >= 0 {
			parentRect.x = f32(treeData.x[parentIndex])
			parentRect.y = f32(
				treeData.nodeDepth[parentIndex] * (UI.NODE_SIZE + UI.NODE_PADDING) + 100,
			)
			rl.DrawLine(
				i32(parentRect.x + parentRect.width / 2),
				i32(parentRect.y + parentRect.height),
				i32(rect.x + rect.width / 2),
				i32(rect.y),
				rl.GRAY,
			)
		}
	}

	rl.EndDrawing()
}

visualize_as_tree :: proc() {

}
