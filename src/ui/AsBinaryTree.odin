package ui

import "core:math"

X_POS: [MAX_ELEMENTS]i32
NODE_DEPTH: [MAX_ELEMENTS]i32
PARENT: [MAX_ELEMENTS]i32
DEPTH_LARGEST_X: [MAX_DEPTH]i32

NODE_SIZE :: 50
NODE_PADDING :: NODE_SIZE

TreeData :: struct {
	x:         []i32,
	nodeDepth: []i32,
	parent:    []i32,
}

compute_as_tree :: proc(ui: ^Ui) -> TreeData {

	for &i in DEPTH_LARGEST_X {
		i = 0
	}

	compute_node(ui, &ROOT, 0, -1)

	return {x = X_POS[:ui.length], nodeDepth = NODE_DEPTH[:ui.length], parent = PARENT[:ui.length]}
}

@(private = "file")
compute_node :: proc(ui: ^Ui, node: ^Element, lastX: i32, parentIndex: i32) -> i32 {
	nodeIndex := i32(get_index(ui, node))
	depth: i32 = i32(get_depth(node))

	childStart, childCount := get_children(ui, node.id[:node.length])
	x := math.max(lastX, DEPTH_LARGEST_X[depth])
	if childCount == 0 {
		x += NODE_SIZE + NODE_PADDING
	} else {
		firstChildX: i32 = 0
		for i in 0 ..< childCount {
			x = compute_node(ui, &ui.elements[childStart + i], x, nodeIndex)
			if i == 0 {
				firstChildX = x
			}
		}

		x = firstChildX + (x - firstChildX) / 2
	}

	if x > DEPTH_LARGEST_X[depth] {
		DEPTH_LARGEST_X[depth] = x
	}

	X_POS[nodeIndex] = x
	NODE_DEPTH[nodeIndex] = depth
	PARENT[nodeIndex] = parentIndex


	return x
}
