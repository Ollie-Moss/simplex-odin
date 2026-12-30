#+feature dynamic-literals
package ui

import "core:mem"
import "simplex:vmath"

// main :: proc() {
// 	retained_root := {}
// 	for true {
// 		tree := build(&some_state)
// 		retained_root := reconcile(&tree, retained_root)
// 		layout(&retained_root)
// 		cmds := render(&retained_root)
// 	}
// }

ID :: distinct u64
ROOT_ID :: ID(0x726f6f74)

Axis :: enum {
	Width,
	Height,
}


Edges :: struct {
	top:    f32,
	right:  f32,
	bottom: f32,
	left:   f32,
}

Direction :: enum {
	Horizontal,
	Vertical,
	Horizontal_Reverse,
	Vertical_Reverse,
}

Rect_Command :: struct {
	position: vmath.vec2,
	size:     vmath.vec2,
	color:    vmath.vec4,
}

Text_Command :: struct {
	position:  vmath.vec2,
	color:     vmath.vec4,
	font_name: string,
	text:      string,
	size:      u16,
}

Render_Command :: union {
	Rect_Command,
	Text_Command,
}

Unit :: enum {
	Percent,
	Pixels,
}

Length :: struct {
	unit: Unit,
	size: f32,
}

SizeMode :: enum {
	Grow,
	Hug,
	Fixed,
}

MainAlign :: enum {
	Start,
	Center,
	End,
	SpaceBetween,
	SpaceAround,
	SpaceEvenly,
}

CrossAlign :: enum {
	Start,
	Center,
	End,
}

Overflow :: enum {
	Hidden,
	Scroll,
}

Text_Wrap :: enum {
	Word_Wrap,
	Character_Wrap,
	No_Wrap,
}

Paint_Style :: struct {
	color:           vmath.vec4,
	overflow_width:  Overflow,
	overflow_height: Overflow,
}

Layout_Style :: struct {
	width:            Length,
	width_mode:       SizeMode,
	height:           Length,
	height_mode:      SizeMode,
	main_align:       MainAlign,
	cross_align:      CrossAlign,
	padding:          Edges,
	margin:           Edges,
	gap:              f32,
	layout_direction: Direction,
}

Style :: struct {
	using layout: Layout_Style,
	using paint:  Paint_Style,
}

Default_Style :: Style{}

Label_Element :: struct {
	font_name: string,
	content:   string,
	size:      f32,
	color:     vmath.vec4,
	wrapping:  Text_Wrap,
}

Label_Node :: struct {
	using element: Label_Element,
	lines:         [dynamic]string,
	position:      vmath.vec2,
}

// Scroll_Element :: struct {}

// Scroll_Kind :: struct {
// 	using element: Scroll_Element,
// 	x_scroll:      f32,
// 	y_scroll:      f32,
// }

// Input_Kind :: struct {
// 	content:     string,
// 	cursor:      i32,
// 	selectStart: i32, // -1 is none
// 	focused:     bool,
// }

Element_Kind :: union {
	Label_Element,
	// Input_Kind,
}

Node_Kind :: union {
	Label_Node,
	// Input_Kind,
}

Node :: struct {
	id:              ID,
	using style:     Style,
	kind:            Node_Kind,
	retained_width:  f32,
	retained_height: f32,
	position:        vmath.vec2,
	parent:          ^Node,
	children:        [dynamic]^Node,
	dirty:           bit_set[Dirty_Flag],
}

Element :: struct {
	style:     Style,
	kind:      Element_Kind,
	// on_click:  Callback,
	key:       u64,
	has_key:   bool,
	slot, sub: int, // identity info, filled in by kids()
	children:  [dynamic]Element,
}

Tree :: struct {
	root:         ^Node,
	allocator:    mem.Allocator,
	layout_roots: [dynamic]^Node,
	backend:      ^Text_Backend,
}

Dirty_Flag :: enum {
	Layout_Root,
}

Text_Backend :: struct {
	allocator: mem.Allocator,
	measure:   Text_Measure_Proc,
	data:      rawptr, // user injected services for backend procs
}

Text_Measure_Options :: struct {
	font_name: string,
	font_size: f32,
}

Text_Measure_Proc :: proc(this: ^Text_Backend, text: string, opts: Text_Measure_Options) -> f32
