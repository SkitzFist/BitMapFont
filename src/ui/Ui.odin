package ui

import "core:fmt"
import "core:mem"
import "core:strconv"
import "core:strings"

MAX_DEPTH :: 10
MAX_ELEMENTS :: 100

ROOT: Element = {
	length = 1,
	name   = "ROOT",
}

Element :: struct {
	id:     [MAX_DEPTH]u8,
	length: int,

	//debug
	name:   string,
}

Ui :: struct {
	elements:  [MAX_ELEMENTS]Element,
	depthSize: [MAX_DEPTH]int,
	length:    int,
}

create_ui :: proc() -> Ui {
	ui: Ui

	//add root
	ui.depthSize[0] = 1
	ui.elements[0] = ROOT
	ui.length = 1

	return ui
}

get_depth :: proc(element: ^Element) -> int {
	return element.length - 1
}

get_depth_start_index :: proc(ui: ^Ui, depth: int) -> (index: int) {

	for i in 0 ..< depth {
		index += ui.depthSize[i]
	}

	return index
}

get_index :: proc(ui: ^Ui, element: ^Element) -> int {
	depth := get_depth(element)
	startIndex := get_depth_start_index(ui, depth)
	order := get_depth_order(ui, depth, element)

	return startIndex + order
}

get_depth_order :: proc(ui: ^Ui, depth: int, element: ^Element) -> int {
	order := 0
	startIndex := get_depth_start_index(ui, depth)
	for i in 0 ..< ui.depthSize[depth] {
		if element_is_lesser(element, &ui.elements[startIndex + i]) {
			break
		}

		order += 1
	}

	return order
}

add_element :: proc(ui: ^Ui, parent: ^Element, name: string) -> Element {
	elementDepth := get_depth(parent) + 1

	parentChildCount := get_children_count(ui, parent)

	element: Element

	for i in 0 ..< parent.length {
		element.id[i] = parent.id[i]
	}

	element.id[parent.length] = parentChildCount
	element.length = parent.length + 1
	element.name = name

	elementIndex := get_index(ui, &element)
	shift_elements_down(ui, elementIndex)

	ui.depthSize[elementDepth] += 1
	ui.elements[elementIndex] = element
	ui.length += 1

	return ui.elements[elementIndex]
}

shift_elements_down :: proc(ui: ^Ui, startIndex: int) {
	maxLength := len(ui.elements)
	currentLength := ui.length

	sliceLength := currentLength - startIndex

	if sliceLength <= 0 {
		return
	}

	if currentLength + 1 >= maxLength {
		panic("UI L103: Going out of bounds on shift down")
	}

	dst := raw_data(ui.elements[startIndex + 1:currentLength + 1])
	src := raw_data(ui.elements[startIndex:currentLength])

	mem.copy(dst, src, size_of(Element) * sliceLength)
}

get_children_count :: proc(ui: ^Ui, element: ^Element) -> (count: u8) {
	//child depth
	depth := get_depth(element) + 1
	depthStartIndex := get_depth_start_index(ui, depth)

	for i in 0 ..< ui.depthSize[depth] {
		if is_parent(element, &ui.elements[depthStartIndex + i]) {
			count += 1
		}
	}

	return count
}

//////////////////////////
///    COMPARISON    ////
is_parent :: proc(parent: ^Element, child: ^Element) -> bool {
	for i in 0 ..< parent.length {
		if child.id[i] != parent.id[i] {
			return false
		}
	}

	return true
}

element_match :: proc(a: ^Element, b: ^Element) -> bool {
	if a.length != b.length {
		return false
	}

	for i in 0 ..< a.length {
		if a.id[i] != b.id[i] {
			return false
		}
	}

	return true
}

element_is_lesser :: proc(a: ^Element, b: ^Element) -> bool {
	if a.length > b.length {
		return false
	}

	if a.length < b.length {
		return true
	}

	for i in 0 ..< a.length {
		if a.id[i] > b.id[i] {
			return false
		} else if a.id[i] < b.id[i] {
			return true
		}
	}

	return true
}

element_is_larger :: proc(a: ^Element, b: ^Element) -> bool {
	if a.length < b.length {
		return false
	}

	if a.length > b.length {
		return true
	}

	for i in 0 ..< a.length {
		if a.id[i] < b.id[i] {
			return false
		}
	}

	return true
}

//debug

ui_print :: proc(ui: ^Ui) {
	for i in 0 ..< ui.length {
		fmt.println(
			i,
			": name:",
			ui.elements[i].name,
			"  length: ",
			ui.elements[i].length,
			"  childCount:  ",
			get_children_count(ui, &ui.elements[i]),
			"  id: ",
			ui.elements[i].id[:ui.elements[i].length],
			sep = "",
		)
	}
}
