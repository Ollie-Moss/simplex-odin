package ui

import "core:fmt"
import "simplex:vmath"

parent_flagged :: proc(node: ^Node) -> bool {
	cur := node.parent
	for cur != nil && !(.Layout_Root in cur.dirty) {cur = cur.parent}
	if cur == nil do return false
	return true
}

layout :: proc(tree: ^Tree, surface_size: vmath.vec2) {
	if (tree.root.width_mode == .Grow || tree.root.height_mode == .Grow) &&
	   surface_size != {tree.root.retained_width, tree.root.retained_height} {
		layout_subtree(tree.root, surface_size, tree.backend)
		return
	}
	for root in tree.layout_roots {
		if parent_flagged(root) do continue
		prev := vmath.vec2{root.retained_width, root.retained_height}
		layout_subtree(root, surface_size, tree.backend)
		after := vmath.vec2{root.retained_width, root.retained_height}

		// grow mode is most likely a layout boundary but sometimes it isnt
		// as seen here. So sometimes we do a double layout (or more if this happens more than once per roort)
		// but most of the time this never happens so its worth
		if prev != after && speculative_boundary(root) && root.parent != nil {
			layout_subtree(root.parent, surface_size, tree.backend)
		}
	}
	for root in tree.layout_roots {root.dirty -= {.Layout_Root}}
	clear(&tree.layout_roots)
}

layout_subtree :: proc(node: ^Node, surface_size: vmath.vec2, backend: ^Text_Backend) {
	fixed_pass(node, backend)
	hug_pass(node, .Width, backend)

	grow_pass(node, surface_size, .Width)

	// Wrap text
	text_pass(node, backend)

	hug_pass(node, .Height, backend)

	grow_pass(node, surface_size, .Height)

	position_pass(node, .Width)
	position_pass(node, .Height)
	position_text(node)
}

get_size_mode :: proc(n: ^Node, a: Axis) -> SizeMode {
	return n.width_mode if a == .Width else n.height_mode
}

get_retained :: proc(n: ^Node, a: Axis) -> ^f32 {
	return &n.retained_width if a == .Width else &n.retained_height
}

get_len_for_axis_vec2 :: proc(n: vmath.vec2, a: Axis) -> f32 {
	return n.x if a == .Width else n.y
}

set_retained :: proc(n: ^Node, a: Axis, target_retained: f32) {
	retained: ^f32 = get_retained(n, a)
	retained^ = target_retained
}

get_position :: proc(n: ^Node, a: Axis) -> ^f32 {
	return &n.position.x if a == .Width else &n.position.y
}

set_position :: proc(n: ^Node, a: Axis, target_retained: f32) {
	retained: ^f32 = get_position(n, a)
	retained^ = target_retained
}

get_padding :: proc(n: ^Node, a: Axis) -> f32 {
	return n.padding.left + n.padding.right if a == .Width else n.padding.top + n.padding.bottom
}

get_content_start :: proc(n: ^Node, a: Axis) -> f32 {
	pos := get_position(n, a)^
	return pos + n.padding.left if a == .Width else pos + n.padding.top
}

get_available :: proc(n: ^Node, a: Axis) -> f32 {
	return get_retained(n, a)^ - get_padding(n, a)
}

is_main_axis :: proc(n: ^Node, a: Axis) -> bool {
	horizontal :=
		(n.layout_direction == .Horizontal || n.layout_direction == .Horizontal_Reverse) &&
		a == .Width
	vertical :=
		(n.layout_direction == .Vertical || n.layout_direction == .Vertical_Reverse) &&
		a == .Height
	return horizontal || vertical
}

fixed_pass :: proc(node: ^Node, backend: ^Text_Backend) {
	breadth_first(node, fixed_sizing, backend)
}

fixed_sizing :: proc(node: ^Node, backend: ^Text_Backend) {
	if get_size_mode(node, .Width) == .Fixed && node.width.unit == .Pixels {
		set_retained(node, .Width, node.width.size)
	}
	if get_size_mode(node, .Height) == .Fixed && node.height.unit == .Pixels {
		set_retained(node, .Height, node.height.size)
	}

	label, is_label := &node.kind.(Label_Node)
	if (!is_label || label.wrapping != .No_Wrap) do return

	measured := backend.measure(
		backend,
		label.content,
		Text_Measure_Options{font_name = label.font_name, font_size = label.size},
	)
	set_retained(node, .Height, label.size)
	set_retained(node, .Width, measured)
}

hug_pass :: proc(node: ^Node, axis: Axis, backend: ^Text_Backend) {
	reverse_breadth_first(node, hug_axis, axis, backend)
}

hug_axis :: proc(node: ^Node, axis: Axis, backend: ^Text_Backend) {
	if (get_size_mode(node, axis) != .Hug && get_size_mode(node, axis) != .Grow) {
		return
	}

	gap := f32(max(0, len(node.children) - 1)) * node.gap
	padding := get_padding(node, axis)

	target_retained: f32
	if is_main_axis(node, axis) {
		target_retained = gap + padding + sum_children(node, axis)
	} else {
		target_retained = padding + get_largest_child(node, axis)
	}

	set_retained(node, axis, target_retained)


	// FIXME: Better indicator than 0 len & placement (this is label sizing)
	label, is_label := &node.kind.(Label_Node)
	if (!is_label) do return

	if get_retained(node, .Height)^ == 0 && get_size_mode(node, .Height) == .Hug {
		set_retained(node, .Height, label.size * f32(len(label.lines)))
	}
}

grow_pass :: proc(node: ^Node, surface_size: vmath.vec2, axis: Axis) {
	if get_size_mode(node, axis) == .Grow {
		target_len := get_len_for_axis_vec2(surface_size, axis)
		if node.parent != nil {
			target_len = get_retained(node.parent, axis)^
		}
		set_retained(node, axis, target_len)
	}
	breadth_first(node, grow_axis, axis)
}

grow_axis :: proc(node: ^Node, axis: Axis) {
	growable_children := make([dynamic]^Node, context.temp_allocator)
	for child in node.children {
		if get_size_mode(child, axis) == .Grow {
			append(&growable_children, child)
		}
	}

	if len(growable_children) == 0 {
		return
	}

	available_length: f32 = get_retained(node, axis)^ - get_padding(node, axis)

	if !is_main_axis(node, axis) {
		for child in growable_children {
			set_retained(child, axis, available_length)
		}
		return
	}

	available_length -= max(0, f32(len(node.children)) - 1) * node.gap

	for child in node.children {
		if get_size_mode(child, axis) == .Hug || get_size_mode(child, axis) == .Fixed {
			available_length -= get_retained(child, axis)^
		}
	}

	if available_length <= 0 {
		return
	}

	// TODO: Make this grow smallest first so each child ends up the same size
	// as some growable children might already have some length due to the hug pass
	per_child_len := available_length / f32(len(growable_children))
	for child in growable_children {
		target_retained: f32 = per_child_len
		set_retained(child, axis, target_retained)
	}
}

text_pass :: proc(node: ^Node, backend: ^Text_Backend) {
	reverse_breadth_first(node, text_sizing, backend)
}

text_sizing :: proc(node: ^Node, backend: ^Text_Backend) {
	label, is_label := &node.kind.(Label_Node)
	if !is_label || len(label.content) <= 0 {
		return
	}

	measured := backend.measure(
		backend,
		label.content,
		Text_Measure_Options{font_name = label.font_name, font_size = label.size},
	)

	// FIXME: Better indicator than 0 len & placement (this is label sizing)
	if get_retained(node, .Width)^ == 0 && get_size_mode(node, .Width) == .Hug {
		set_retained(node, .Width, measured)
	}

	clear(&label.lines)

	if label.wrapping == .No_Wrap {
	}

	switch label.wrapping {
	case .No_Wrap:
		append(&label.lines, label.content[:])
	case .Character_Wrap:
		character_wrap(node, label, backend)
	case .Word_Wrap:
		word_wrap(node, label, backend)
	}
}

character_wrap :: proc(node: ^Node, label: ^Label_Node, backend: ^Text_Backend) {
	max_width := node.retained_width
	start := 0
	end := 0

	for start < len(label.content) {
		end = start
		for end < len(label.content) {
			measured := backend.measure(
				backend,
				label.content[start:end + 1],
				Text_Measure_Options{font_name = label.font_name, font_size = label.size},
			)
			if measured > max_width {
				break
			}
			end += 1
		}

		// not even one char fits, so just use a single char
		// to stop infinite loop
		if end == start {
			end += 1
		}

		append(&label.lines, label.content[start:end])
		start = end
	}
}

word_wrap :: proc(node: ^Node, label: ^Label_Node, backend: ^Text_Backend) {
	max_width := node.retained_width
	start := 0
	word_end := 0
	end := 0

	for start < len(label.content) {
		end = start
		for end < len(label.content) {
			// find end of word
			for char, i in label.content[word_end:] {
				if char == ' ' || i == len(label.content) - word_end - 1 {
					end = i + word_end
					break
				}
			}

			measured := backend.measure(
				backend,
				label.content[start:end + 1],
				Text_Measure_Options{font_name = label.font_name, font_size = label.size},
			)
			if measured > max_width {
				break
			}

			if end == word_end {
				end += 1
			}
			word_end = end
		}

		// couldn't fit one word, so just advance by a word
		// to stop infinite loop
		if word_end == start {
			word_end = end + 1
		}
		append(&label.lines, label.content[start:word_end])
		start = word_end
	}
}

position_pass :: proc(node: ^Node, axis: Axis) {
	breadth_first(node, position_axis, axis)
}

position_axis :: proc(node: ^Node, axis: Axis) {
	if is_main_axis(node, axis) {
		position_main_align(node, axis)
	} else {
		position_cross_align(node, axis)
	}
}

// FIXME: these could probs be refactored but i think they work
position_main_align :: proc(node: ^Node, axis: Axis) {
	switch node.main_align {
	case .Start:
		pos := get_content_start(node, axis)
		for child in node.children {
			set_position(child, axis, pos)
			pos += get_retained(child, axis)^
			pos += node.gap
		}
	case .Center:
		available_length: f32 = get_available(node, axis) - sum_children(node, axis)
		available_length -= max(0, f32(len(node.children)) - 1) * node.gap

		pos := get_content_start(node, axis) + available_length / 2
		for child in node.children {
			set_position(child, axis, pos)
			pos += get_retained(child, axis)^
			pos += node.gap
		}
	case .End:
		available_length: f32 = get_available(node, axis) - sum_children(node, axis)
		available_length -= max(0, f32(len(node.children)) - 1) * node.gap

		pos := get_content_start(node, axis) + available_length
		for child in node.children {
			set_position(child, axis, pos)
			pos += get_retained(child, axis)^
			pos += node.gap
		}
	case .SpaceBetween:
		available_length: f32 = get_available(node, axis) - sum_children(node, axis)

		between_gap := available_length / f32(len(node.children))

		pos := get_content_start(node, axis)
		last_index := len(node.children) - 1

		for child, i in node.children {
			// last child needs the gap placed before it
			if i == last_index {
				pos += between_gap
			}
			set_position(child, axis, pos)

			pos += between_gap
			pos += get_retained(child, axis)^
		}
	case .SpaceEvenly:
		available_length: f32 = get_available(node, axis) - sum_children(node, axis)

		even_gap := available_length / (max(0, f32(len(node.children)) - 1) + 2) // number of "gaps" + 2 for the start and end

		pos := get_content_start(node, axis) + even_gap
		for child in node.children {
			set_position(child, axis, pos)

			pos += even_gap
			pos += get_retained(child, axis)^
		}
	case .SpaceAround:
		available_length: f32 = get_retained(node, axis)^ - get_padding(node, axis)

		for child in node.children {
			available_length -= get_retained(child, axis)^
		}

		even_gap := available_length / (f32(len(node.children)) + 2)

		pos := get_content_start(node, axis)
		for child in node.children {
			pos += even_gap
			set_position(child, axis, pos)

			pos += even_gap
			pos += get_retained(child, axis)^
		}
	}
}

// FIXME: thse could probs be refactored but i think they work
position_cross_align :: proc(node: ^Node, axis: Axis) {
	// pos + some_offset
	pos := get_content_start(node, axis)
	available := get_available(node, axis)

	for child in node.children {
		offset: f32 = 0
		switch node.cross_align {
		case .Start:
		case .Center:
			offset = (available - get_retained(child, axis)^) / 2
		case .End:
			offset = available - get_retained(child, axis)^
		}
		set_position(child, axis, pos + offset)
	}
}

position_text :: proc(node: ^Node) {
	breadth_first(node, proc(node: ^Node) {
		if label, ok := &node.kind.(Label_Node); ok {
			label.position = node.position + node.padding.left + node.padding.top
		}
	})
}

sum_children :: proc(node: ^Node, axis: Axis) -> f32 {
	total: f32 = 0
	for child in node.children {
		total += get_retained(child, axis)^
	}
	return total
}

// returns 0 if no children
get_largest_child :: proc(node: ^Node, axis: Axis) -> f32 {
	largest: f32 = 0
	for child in node.children {
		retained := get_retained(child, axis)^
		if (retained > largest) {
			largest = retained
		}
	}
	return largest
}

breadth_first :: proc {
	breadth_first0,
	breadth_first1,
	breadth_first1_with_return,
}

breadth_first0 :: proc(node: ^Node, call_back: proc(node: ^Node)) {
	call_back(node)
	for child in node.children {
		breadth_first0(child, call_back)
	}
}

breadth_first1 :: proc(node: ^Node, call_back: proc(node: ^Node, a: $A), a: A) {
	call_back(node, a)
	for child in node.children {
		breadth_first1(child, call_back, a)
	}
}

breadth_first1_with_return :: proc(node: ^Node, call_back: proc(node: ^Node, a: $A) -> A, a: A) {
	result := call_back(node, a)
	for child in node.children {
		breadth_first1(child, call_back, result)
	}
}

reverse_breadth_first :: proc {
	reverse_breadth_first0,
	reverse_breadth_first1,
	reverse_breadth_first2,
}

reverse_breadth_first0 :: proc(node: ^Node, call_back: proc(node: ^Node)) {
	for child in node.children {
		reverse_breadth_first0(child, call_back)
	}
	call_back(node)
}

reverse_breadth_first1 :: proc(node: ^Node, call_back: proc(node: ^Node, a: $A), a: A) {
	for child in node.children {
		reverse_breadth_first1(child, call_back, a)
	}
	call_back(node, a)
}

reverse_breadth_first2 :: proc(
	node: ^Node,
	call_back: proc(node: ^Node, a: $A, b: $B),
	a: A,
	b: B,
) {
	for child in node.children {
		reverse_breadth_first2(child, call_back, a, b)
	}
	call_back(node, a, b)
}
