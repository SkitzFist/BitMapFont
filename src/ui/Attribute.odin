package ui

import "core:mem"
import "core:slice"

Attributes :: struct {
	width:  [MAX_ELEMENTS]Size,
	height: [MAX_ELEMENTS]Size,
	name:   [MAX_ELEMENTS]string,
}

shift_attributes_down :: proc(
	attributes: ^Attributes,
	startIndex, currentLength, shifts, sliceLength: int,
) {
	shift_attribute_down(attributes.width[:], startIndex, currentLength, shifts, sliceLength)
	shift_attribute_down(attributes.height[:], startIndex, currentLength, shifts, sliceLength)
	shift_attribute_down(attributes.name[:], startIndex, currentLength, shifts, sliceLength)
}

@(private = "file")
shift_attribute_down :: proc(arr: []$T, startIndex, currentLength, shifts, sliceLength: int) {
	dst := raw_data(arr[startIndex + shifts:currentLength + shifts])
	src := raw_data(arr[startIndex:currentLength])
	bytes := size_of(T) * sliceLength

	mem.copy(dst, src, bytes)
}

SizeProperty :: enum {
	FIXED,
	FLEX,
}

SizeFixed :: struct {
	value: int,
}

SizeStretched :: struct {
	min: int,
	max: int,
}

Size :: union {
	SizeFixed,
	SizeStretched,
}
