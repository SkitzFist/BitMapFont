package ui

import "core:bytes"
import "core:c"
import "core:fmt"
import "core:math/rand"
import "core:mem"
import "core:strconv"
import "core:strings"

MAX_DEPTH :: 10
MAX_ELEMENTS :: 100
ROOT: Element = {
	length = 1,
}

Element :: struct {
	id:     [MAX_DEPTH]u8,
	length: int,
}

Ui :: struct {
	elements:   [MAX_ELEMENTS]Element,
	depthSize:  [MAX_DEPTH]int,
	attributes: Attributes,
	length:     int,
}

@(private = "file")
SEARCH_RESULT: [MAX_ELEMENTS]Element

@(private = "file")
TMP: [MAX_DEPTH]u8

create_ui_attributes :: proc(width: Size, height: Size) -> Ui {
	ui: Ui

	//add root
	ui.depthSize[0] = 1
	ui.elements[0] = ROOT
	ui.attributes.width[0] = width
	ui.attributes.height[0] = height
	ui.attributes.name[0] = "ROOT"
	ui.length = 1

	return ui
}

create_ui_default :: proc() -> Ui {
	ui: Ui

	//add root
	ui.depthSize[0] = 1
	ui.elements[0] = ROOT
	ui.attributes.width[0] = SizeFixed {
		value = 800,
	}
	ui.attributes.height[0] = SizeFixed {
		value = 600,
	}
	ui.attributes.name[0] = "ROOT"
	ui.length = 1

	return ui
}

create_ui :: proc {
	create_ui_default,
	create_ui_attributes,
}

add_random_nodes :: proc(ui: ^Ui, count: int) {
	buf: [10]u8
	for i in 0 ..< count {
		randParentIndex := rand.int_max(ui.length)
		add_element(ui, &ui.elements[randParentIndex], fmt.tprintf("i_%d", i))
	}
}


///////////////////////////
///    ELEMENT INFO    ///
get_depth :: proc(element: ^Element) -> int {
	return element.length - 1
}

get_depth_start_index :: proc(ui: ^Ui, depth: int) -> int {

	index := 0
	for i in 0 ..< depth {
		index += ui.depthSize[i]
	}

	return index
}

@(private = "file")
get_depth_order_by_element :: proc(ui: ^Ui, element: ^Element) -> int {
	return get_depth_order_by_id(ui, element.id[:element.length])
}

@(private = "file")
get_depth_order_by_id :: proc(ui: ^Ui, id: []u8) -> int {
	depth := len(id) - 1
	order := 0
	startIndex := get_depth_start_index(ui, depth)
	for i in 0 ..< ui.depthSize[depth] {
		element: ^Element = &ui.elements[startIndex + i]
		if element_is_lesser(id, element.id[:element.length]) {
			break
		}

		order += 1
	}

	return order
}

get_depth_order :: proc {
	get_depth_order_by_id,
	get_depth_order_by_element,
}

get_total_depth :: proc(ui: ^Ui) -> int {
	return get_depth(&ui.elements[ui.length])
}

@(private = "file")
get_index_by_element :: proc(ui: ^Ui, element: ^Element) -> int {
	return get_index_by_id(ui, element.id[:element.length])
}

@(private = "file")
get_index_by_id :: proc(ui: ^Ui, id: []u8) -> (index: int) {
	depth := len(id) - 1
	startIndex := get_depth_start_index(ui, depth)
	order := get_depth_order(ui, id)
	index = startIndex + order

	return index
}

get_index :: proc {
	get_index_by_element,
	get_index_by_id,
}

get_index_assert_exists :: proc(ui: ^Ui, id: []u8) -> (index: int, ok: bool) {
	depth := len(id) - 1
	index = get_depth_start_index(ui, depth) + get_depth_order(ui, id)
	element := &ui.elements[index]
	return index, element_match(id, element.id[:element.length])
}

@(private = "file")
get_children_count_by_element :: proc(ui: ^Ui, element: ^Element) -> int {
	return get_children_count_by_id(ui, element.id[:element.length])
}

@(private = "file")
get_children_count_by_id :: proc(ui: ^Ui, id: []u8) -> int {
	count: int = 0

	//child depth
	depth := (len(id))
	depthStartIndex := get_depth_start_index(ui, depth)

	for i in 0 ..< ui.depthSize[depth] {
		child := &ui.elements[depthStartIndex + i]
		if is_parent(id, child.id[:child.length]) {
			count += 1
		}
	}

	return count
}

get_children_count :: proc {
	get_children_count_by_element,
	get_children_count_by_id,
}

get_children_by_element :: proc(ui: ^Ui, parent: ^Element) -> (start, count: int) {
	return get_children_by_id(ui, parent.id[:parent.length])
}

get_children_by_id :: proc(ui: ^Ui, parent: []u8) -> (start, count: int) {

	count = get_children_count(ui, parent)

	if count == 0 {
		return 0, 0
	}

	for id, i in parent {
		TMP[i] = id
	}

	TMP[len(parent)] = 0

	index, exists := get_index_assert_exists(ui, TMP[:len(parent) + 1])

	if !exists {
		panic("[UI] get_children_by_id: node does not exist but should.")
	}

	return index, count
}

get_children :: proc {
	get_children_by_id,
	get_children_by_element,
}

@(private = "file")
get_sub_tree_by_element :: proc(ui: ^Ui, element: ^Element) -> []Element {
	return get_sub_tree_by_id(ui, element.id[:element.length])
}


@(private = "file")
get_prev_sibling_by_element :: proc(ui: ^Ui, element: ^Element) -> (int, bool) {
	return get_prev_sibling_by_id(ui, element.id[:element.length])
}

@(private = "file")
get_prev_sibling_by_id :: proc(ui: ^Ui, id: []u8) -> (int, bool) {
	for i in 0 ..< (len(id) - 1) {
		TMP[i] = id[i]
	}

	TMP[len(id) - 1] = id[len(id) - 1] - 1

	return get_index_assert_exists(ui, TMP[:len(id)])
}

get_prev_sibling :: proc {
	get_prev_sibling_by_element,
	get_prev_sibling_by_id,
}

@(private = "file")
get_sub_tree_by_id :: proc(ui: ^Ui, id: []u8) -> []Element {
	SEARCH_RESULT[0] = ui.elements[get_index_by_id(ui, id)]
	resultLength: int = 1

	startDepth := len(id)
	startIndex := get_depth_start_index(ui, startDepth)
	// could be minorly optimized to get child count, then only fetch that amount
	// before moving to the next depth.
	for i in startIndex ..< ui.length {
		element := &ui.elements[i]
		if is_ancestor(id, element.id[:element.length]) {
			SEARCH_RESULT[resultLength] = ui.elements[i]
			resultLength += 1
		}
	}

	return SEARCH_RESULT[:resultLength]
}


get_sub_tree :: proc {
	get_sub_tree_by_element,
	get_sub_tree_by_id,
}

//////////////////////
///    ADDING     ///
@(private = "file")
add_element_by_element :: proc(ui: ^Ui, parent: ^Element, name: string = "") -> Element {
	return add_element_by_id(ui, parent.id[:parent.length], name)
}

@(private = "file")
add_element_by_id :: proc(ui: ^Ui, parent: []u8, name: string = "") -> Element {

	//todo make proper return values
	index, exists := get_index_assert_exists(ui, parent)
	if !exists {
		return {}
	}

	parentLength := len(parent)
	parentChildCount := get_children_count(ui, parent)

	depth := parentLength

	element: Element

	for i, index in parent {
		element.id[index] = i
	}

	element.id[parentLength] = u8(parentChildCount)
	element.length = parentLength + 1

	elementIndex := get_index(ui, element.id[:element.length])
	shift_elements_down(ui, elementIndex)

	ui.depthSize[depth] += 1
	ui.elements[elementIndex] = element
	ui.attributes.name[elementIndex] = name
	ui.length += 1

	return ui.elements[elementIndex]
}

add_element :: proc {
	add_element_by_element,
	add_element_by_id,
}

///////////////////////
///    DELETING   ////

////////////////////////
///    SHIFTING    ////
shift_elements_down :: proc(ui: ^Ui, startIndex: int, shifts: int = 1) {
	maxLength := len(ui.elements)
	currentLength := ui.length

	sliceLength := currentLength - startIndex

	if sliceLength <= 0 {
		return
	}

	if currentLength + shifts >= maxLength {
		panic("UI shift_elements_down: Going out of bounds on shift down")
	}

	dst := raw_data(ui.elements[startIndex + shifts:currentLength + shifts])
	src := raw_data(ui.elements[startIndex:currentLength])
	bytes := size_of(Element) * sliceLength

	mem.copy(dst, src, bytes)

	shift_attributes_down(&ui.attributes, startIndex, currentLength, shifts, sliceLength)
}

shift_elements_up :: proc(ui: ^Ui, startIndex: int, shifts: int = 1) {

	if startIndex - shifts < 0 {
		panic("Ui shift_elements_up: trying to shift above 0")
	}

	dst := raw_data(ui.elements[startIndex - shifts:ui.length])
	src := raw_data(ui.elements[startIndex:ui.length])

	bytes := size_of(Element) * (ui.length - startIndex)

	mem.copy(dst, src, bytes)
}

//////////////////////////
///    COMPARISON    ////
is_parent :: proc(parent: []u8, child: []u8) -> bool {

	if len(child) != len(parent) + 1 {
		return false
	}

	for i in 0 ..< len(parent) {
		if child[i] != parent[i] {
			return false
		}
	}

	return true
}

is_ancestor :: proc(ancestor: []u8, child: []u8) -> bool {

	if len(child) < len(ancestor) {
		return false
	}

	for i in 0 ..< len(ancestor) {
		if child[i] != ancestor[i] {
			return false
		}
	}

	return true
}

is_sibling :: proc(a: []u8, b: []u8) -> bool {
	if len(a) != len(b) {
		return false
	}

	for i in 0 ..< (len(a) - 1) {
		if a[i] != b[i] {
			return false
		}
	}

	return true
}

@(private = "file")
element_match_by_element :: proc(a: ^Element, b: ^Element) -> bool {
	return element_match_by_id(a.id[:a.length], b.id[:b.length])
}

@(private = "file")
element_match_by_id :: proc(a: []u8, b: []u8) -> bool {
	lenA := len(a)
	lenB := len(b)

	if lenA != lenB {
		return false
	}

	for i in 0 ..< lenA {
		if a[i] != b[i] {
			return false
		}
	}

	return true
}

element_match :: proc {
	element_match_by_element,
	element_match_by_id,
}

element_is_lesser :: proc(a: []u8, b: []u8) -> bool {
	lenA := len(a)
	lenB := len(b)
	if lenA > lenB {
		return false
	}

	if lenA < lenB {
		return true
	}

	for i in 0 ..< lenA {
		if a[i] > b[i] {
			return false
		} else if a[i] < b[i] {
			return true
		}
	}

	return true
}

element_is_larger :: proc(a: []u8, b: []u8) -> bool {
	lenA := len(a)
	lenB := len(b)

	if lenA < lenB {
		return false
	}

	if lenA > lenB {
		return true
	}

	for i in 0 ..< lenA {
		if a[i] < b[i] {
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
			ui.attributes.name[i],
			"  length: ",
			ui.elements[i].length,
			"  childCount:  ",
			get_children_count(ui, ui.elements[i].id[:ui.elements[i].length]),
			"  id: ",
			ui.elements[i].id[:ui.elements[i].length],
			sep = "",
		)
	}
}
