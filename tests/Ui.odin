package tests

import "core:math/rand"
import "core:testing"

import UI "../src/ui"

@(test)
create_w_root :: proc(t: ^testing.T) {
	ui := UI.create_ui()

	testing.expect(t, ui.length == 1, "length should be one")
	testing.expect(t, ui.elements[0] == UI.ROOT)
}

///////////////////////////
///    ELEMENT INFO    ///
@(test)
get_depth :: proc(t: ^testing.T) {
	// given
	ui := UI.create_ui()
	//depth 1
	r_0_0 := UI.add_element(&ui, []u8{0})
	r_0_1 := UI.add_element(&ui, []u8{0})

	//depth 2
	r_0_0_0 := UI.add_element(&ui, []u8{0, 0})
	r_0_0_1 := UI.add_element(&ui, []u8{0, 0})
	r_0_1_0 := UI.add_element(&ui, []u8{0, 1})

	// depth 3
	r_0_0_0_0 := UI.add_element(&ui, []u8{0, 0, 0})
	r_0_0_0_1 := UI.add_element(&ui, []u8{0, 0, 0})
	r_0_0_1_0 := UI.add_element(&ui, []u8{0, 0, 1})
	r_0_1_0_0 := UI.add_element(&ui, []u8{0, 0, 0})


	/*  D
		0										[r]
		1					 [r_0_0]						 [r_0_1]
		2		[r_0_0_0]	 		  [r_0_0_1]		        		[r_0_1_0]
		3  [r_0_0_0_0] [r_0_0_0_1]			[r_0_0_1_0]		 			[r_0_1_0_0]
		4					  		 			[r_0_0_1_0_0]
	*/

	// expect

	// depth 1
	testing.expect(t, UI.get_depth(&r_0_0) == 1)
	testing.expect(t, UI.get_depth(&r_0_1) == 1)

	// depth 2
	testing.expect(t, UI.get_depth(&r_0_0_0) == 2)
	testing.expect(t, UI.get_depth(&r_0_0_1) == 2)
	testing.expect(t, UI.get_depth(&r_0_1_0) == 2)

	// depth 3
	testing.expect(t, UI.get_depth(&r_0_0_0_0) == 3)
	testing.expect(t, UI.get_depth(&r_0_0_0_1) == 3)
	testing.expect(t, UI.get_depth(&r_0_0_1_0) == 3)
	testing.expect(t, UI.get_depth(&r_0_1_0_0) == 3)
}

@(test)
get_depth_start_index :: proc(t: ^testing.T) {
	// given
	ui := UI.create_ui()
	//depth 1 start index 1
	r_0_0 := UI.add_element(&ui, []u8{0})
	r_0_1 := UI.add_element(&ui, []u8{0})

	//depth 2 start index 3
	r_0_0_0 := UI.add_element(&ui, []u8{0, 0})
	r_0_0_1 := UI.add_element(&ui, []u8{0, 0})
	r_0_1_0 := UI.add_element(&ui, []u8{0, 1})

	// depth 3 start index 6
	r_0_0_0_0 := UI.add_element(&ui, []u8{0, 0, 0})
	r_0_0_0_1 := UI.add_element(&ui, []u8{0, 0, 0})
	r_0_0_1_0 := UI.add_element(&ui, []u8{0, 1, 0})
	r_0_1_0_0 := UI.add_element(&ui, []u8{0, 0, 0})

	// depth 4 start index 10
	r_0_0_1_0_0 := UI.add_element(&ui, []u8{0, 0, 1, 0})


	/*  D
		0										[r]
		1					 [r_0_0]						 [r_0_1]
		2		[r_0_0_0]	 		  [r_0_0_1]		        		[r_0_1_0]
		3  [r_0_0_0_0] [r_0_0_0_1]			[r_0_0_1_0]		 			[r_0_1_0_0]
		4					  		 			[r_0_0_1_0_0]
	*/

	// depth 1
	testing.expect(t, UI.get_depth_start_index(&ui, 1) == 1)

	// depth 2
	testing.expect(t, UI.get_depth_start_index(&ui, 2) == 3)

	// depth 3
	testing.expect(t, UI.get_depth_start_index(&ui, 3) == 6)

	// depth 4
	testing.expect(t, UI.get_depth_start_index(&ui, 4) == 10)
}

@(test)
get_depth_order :: proc(t: ^testing.T) {
	ui := UI.create_ui()

	//given
	i_1 := UI.add_element(&ui, &UI.ROOT)
	i_2 := UI.add_element(&ui, &UI.ROOT)
	i_4 := UI.add_element(&ui, &i_1)
	i_3 := UI.add_element(&ui, &UI.ROOT)
	i_6 := UI.add_element(&ui, &i_4)
	i_5 := UI.add_element(&ui, &i_3)

	/*
						 [r]
				[i_1]	[i_2]	[i_3]
			[i_4]					[i_5]
		[i_6]
	*/

	//expect
	// depth 0
	testing.expect(t, UI.get_depth_order(&ui, &UI.ROOT) == 0)

	// depth 1
	testing.expect(t, UI.get_depth_order(&ui, &i_1) == 0)
	testing.expect(t, UI.get_depth_order(&ui, &i_2) == 1)
	testing.expect(t, UI.get_depth_order(&ui, &i_3) == 2)

	// depth 2
	testing.expect(t, UI.get_depth_order(&ui, &i_4) == 0)
	testing.expect(t, UI.get_depth_order(&ui, &i_5) == 1)

	//depth 3
	testing.expect(t, UI.get_depth_order(&ui, &i_6) == 0)
}

@(test)
get_index_test :: proc(t: ^testing.T) {
	ui := UI.create_ui()

	//given
	i_1 := UI.add_element(&ui, &UI.ROOT)
	i_2 := UI.add_element(&ui, &UI.ROOT)
	i_4 := UI.add_element(&ui, &i_1)
	i_3 := UI.add_element(&ui, &UI.ROOT)
	i_6 := UI.add_element(&ui, &i_4)
	i_5 := UI.add_element(&ui, &i_3)

	/*
						 [r]
				[i_1]	[i_2]	[i_3]
			[i_4]					[i_5]
		[i_6]
	*/


	//expect
	testing.expect(t, UI.get_index(&ui, &i_1) == 1)
	testing.expect(t, UI.get_index(&ui, &i_2) == 2)
	testing.expect(t, UI.get_index(&ui, &i_3) == 3)
	testing.expect(t, UI.get_index(&ui, &i_4) == 4)
	testing.expect(t, UI.get_index(&ui, &i_5) == 5)
	testing.expect(t, UI.get_index(&ui, &i_6) == 6)
}

@(test)
get_index_assert_exists :: proc(t: ^testing.T) {
	ui := UI.create_ui()

	//given
	UI.add_element(&ui, &UI.ROOT)
	UI.add_element(&ui, &UI.ROOT)
	UI.add_element(&ui, &UI.ROOT)
	UI.add_element(&ui, []u8{0, 0})
	UI.add_element(&ui, []u8{0, 2})

	/*
						 [r]
				[i_1]	[i_2]	[i_3]
			[i_4]  				    [i_5]
	*/

	// when

	// should exist
	i_1, i_1_exists := UI.get_index_assert_exists(&ui, []u8{0, 0})
	i_2, i_2_exists := UI.get_index_assert_exists(&ui, []u8{0, 1})
	i_3, i_3_exists := UI.get_index_assert_exists(&ui, []u8{0, 2})
	i_4, i_4_exists := UI.get_index_assert_exists(&ui, []u8{0, 0, 0})
	i_5, i_5_exists := UI.get_index_assert_exists(&ui, []u8{0, 2, 0})

	// should not exist
	i_6, i_6_exists := UI.get_index_assert_exists(&ui, []u8{0, 0, 0, 0})
	i_7, i_7_exists := UI.get_index_assert_exists(&ui, []u8{1, 0})
	i_8, i_8_exists := UI.get_index_assert_exists(&ui, []u8{2, 0, 0})
	i_9, i_9_exists := UI.get_index_assert_exists(&ui, []u8{0, 0, 1})
	i_10, i_10_exists := UI.get_index_assert_exists(&ui, []u8{0, 2, 0, 0})


	//expect
	// should exist
	testing.expect(t, i_1_exists)
	testing.expect(t, i_2_exists)
	testing.expect(t, i_3_exists)
	testing.expect(t, i_4_exists)
	testing.expect(t, i_5_exists)
	testing.expect(t, i_1 == 1)
	testing.expect(t, i_2 == 2)
	testing.expect(t, i_3 == 3)
	testing.expect(t, i_4 == 4)
	testing.expect(t, i_5 == 5)

	//should not exist
	testing.expect(t, !i_6_exists)
	testing.expect(t, !i_7_exists)
	testing.expect(t, !i_8_exists)
	testing.expect(t, !i_9_exists)
	testing.expect(t, !i_10_exists)
}

@(test)
get_children_count :: proc(t: ^testing.T) {
	ui := UI.create_ui()

	i_0 := UI.add_element(&ui, &UI.ROOT)
	i_1 := UI.add_element(&ui, &UI.ROOT)
	i_2 := UI.add_element(&ui, &UI.ROOT)

	i_3 := UI.add_element(&ui, &i_0)
	i_4 := UI.add_element(&ui, &i_0)

	i_5 := UI.add_element(&ui, &i_1)

	i_6 := UI.add_element(&ui, &i_3)

	/*

							[r]
				[i_0]		[i_1]		[i_2]
			[i_3]	[i_4]		[i_5]
		[i_6]
	*/

	testing.expect(t, UI.get_children_count(&ui, &UI.ROOT) == 3)
	testing.expect(t, UI.get_children_count(&ui, &i_0) == 2)
	testing.expect(t, UI.get_children_count(&ui, &i_1) == 1)
	testing.expect(t, UI.get_children_count(&ui, &i_2) == 0)
	testing.expect(t, UI.get_children_count(&ui, &i_3) == 1)
	testing.expect(t, UI.get_children_count(&ui, &i_4) == 0)
	testing.expect(t, UI.get_children_count(&ui, &i_5) == 0)
	testing.expect(t, UI.get_children_count(&ui, &i_6) == 0)
}

@(test)
get_sub_tree :: proc(t: ^testing.T) {
	ui := UI.create_ui()

	// depth 1
	id_1 := UI.add_element(&ui, []u8{0})
	id_2 := UI.add_element(&ui, []u8{0})
	id_3 := UI.add_element(&ui, []u8{0})

	//depth 2
	id_4 := UI.add_element(&ui, &id_2)
	id_5 := UI.add_element(&ui, &id_3)


	// depth 3
	id_6 := UI.add_element(&ui, &id_4)

	//depth 4
	id_7 := UI.add_element(&ui, &id_6)
	id_8 := UI.add_element(&ui, &id_6)

	/*  D
		0					 [r]
		1		[id_1]		[id_2]		[id_3]
								\			\
		2						[id_4]		[id_5]
								  /
		3					  [id_6]
							  /   \
		4				 [id_7]  [id_8] 
	*/


	// from root
	fromRoot := UI.get_sub_tree(&ui, &UI.ROOT)
	testing.expect(t, len(fromRoot) == ui.length)
	for i in 0 ..< ui.length {
		testing.expect(t, UI.element_match(&fromRoot[i], &ui.elements[i]))
	}

	// from id_1
	from_id_1 := UI.get_sub_tree(&ui, &id_1)
	testing.expect(t, len(from_id_1) == 1)
	testing.expect(t, UI.element_match(&from_id_1[0], &ui.elements[1]))

	//from id_2
	from_id_2 := UI.get_sub_tree(&ui, &id_2)
	testing.expect(t, len(from_id_2) == 5)
	indexes: [5]int = {2, 4, 6, 7, 8}
	for uiIndex, i in indexes {
		testing.expect(t, UI.element_match(&from_id_2[i], &ui.elements[uiIndex]))
	}

}


//////////////////////
///    ADDING     ///
@(test)
add_elements :: proc(t: ^testing.T) {
	//given
	ui := UI.create_ui()
	elements: [10]UI.Element

	elements[0] = UI.ROOT

	//when
	for i in 1 ..< 10 {
		randParent := rand.int_max(i)

		elements[i] = UI.add_element(&ui, &elements[randParent], "test_node")
	}

	//expect
	testing.expect(t, ui.length == 10)

	for i in 0 ..< 10 {
		found: bool = false
		for x in 0 ..< ui.length {
			if UI.element_match(
				elements[i].id[:elements[i].length],
				ui.elements[x].id[:ui.elements[x].length],
			) {
				found = true
			}
		}
		testing.expect(t, found, "Expect all added nodes to be present")
	}
}

@(test)
add_elements_by_id :: proc(t: ^testing.T) {
	// when
	ui := UI.create_ui()

	n_0_0 := UI.add_element(&ui, []u8{0})
	n_0_0_0 := UI.add_element(&ui, []u8{0, 0})
	n_0_0_0_0 := UI.add_element(&ui, []u8{0, 0, 0})
	n_0_1 := UI.add_element(&ui, []u8{0})
	n_0_1_0 := UI.add_element(&ui, []u8{0, 1})

	/*
	                        [R]
						[0,0]  [0,1]
					[0,0,0]		[0,0,1]		
				[0,0,0,0]
	*/

	// expect

	testing.expect(t, UI.element_match(&ui.elements[0], &UI.ROOT))
	testing.expect(t, UI.element_match(&ui.elements[1], &n_0_0))
	testing.expect(t, UI.element_match(&ui.elements[2], &n_0_1))
	testing.expect(t, UI.element_match(&ui.elements[3], &n_0_0_0))
	testing.expect(t, UI.element_match(&ui.elements[4], &n_0_1_0))
	testing.expect(t, UI.element_match(&ui.elements[5], &n_0_0_0_0))
}

///////////////////////
///    DELETING   ////

////////////////////////
///    SHIFTING    ////
@(test)
shift_elements_down :: proc(t: ^testing.T) {
	ui := UI.create_ui()

	UI.add_element(&ui, &UI.ROOT)

}

//////////////////////////
///    COMPARISON    ////
@(test)
element_match_is_working :: proc(t: ^testing.T) {
	//given
	a: []u8 = {0, 0, 0}
	b: []u8 = {0, 0, 0}
	c: []u8 = {0, 0, 0, 1}
	d: []u8 = {0, 0, 1}

	//expect
	testing.expect(t, UI.element_match(a, b))
	testing.expect(t, UI.element_match(b, a))
	testing.expect(t, !UI.element_match(a, c))
	testing.expect(t, !UI.element_match(a, d))
	testing.expect(t, !UI.element_match(d, c))
}
