package ui

import "core:terminal"

MAX_INPUT :: 10

InputField :: struct {
	input:  [MAX_INPUT]u8,
	length: u8,
	marker: u8,
}

create_input_field :: proc(str: string) -> InputField {
	input: [MAX_INPUT]u8
	size := u8(len(str))

	for i in 0 ..< size {
		input[i] = str[i]
	}

	return {input = input, length = size, marker = size - 1}
}


input_field_add_rune :: proc(inputField: ^InputField, r: rune) {
	if inputField.marker >= MAX_INPUT {
		return
	}

	inputField.input[inputField.marker] = u8(r)
	inputField.marker += 1
	inputField.length += 1
}

input_field_delete_backwards :: proc(inputField: ^InputField) {
	if inputField.marker == 0 {
		return
	}

	inputField.length -= 1
	inputField.marker -= 1
}

input_field_compute_size :: proc(inputFild: ^InputField, fontSize: int) {

}
