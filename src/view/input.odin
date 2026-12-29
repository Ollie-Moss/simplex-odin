package view

import "simplex:vmath"
import "vendor:glfw"

KeyState :: enum i32 {
	Release = glfw.RELEASE,
	Repeat  = glfw.REPEAT,
	Pressed = glfw.PRESS,
}

MouseButton :: enum i32 {
	Mouse1 = glfw.MOUSE_BUTTON_1,
	Mouse2 = glfw.MOUSE_BUTTON_2,
	Mouse3 = glfw.MOUSE_BUTTON_3,
	Mouse4 = glfw.MOUSE_BUTTON_4,
	Mouse5 = glfw.MOUSE_BUTTON_5,
	Mouse6 = glfw.MOUSE_BUTTON_6,
	Mouse7 = glfw.MOUSE_BUTTON_7,
	Mouse8 = glfw.MOUSE_BUTTON_8,
}

Key :: enum i32 {
	Unknown      = glfw.KEY_UNKNOWN,
	Space        = glfw.KEY_SPACE,
	Apostrophe   = glfw.KEY_APOSTROPHE,
	Comma        = glfw.KEY_COMMA,
	Minus        = glfw.KEY_MINUS,
	Period       = glfw.KEY_PERIOD,
	Slash        = glfw.KEY_SLASH,

	// Numbers
	Num0         = glfw.KEY_0,
	Num1         = glfw.KEY_1,
	Num2         = glfw.KEY_2,
	Num3         = glfw.KEY_3,
	Num4         = glfw.KEY_4,
	Num5         = glfw.KEY_5,
	Num6         = glfw.KEY_6,
	Num7         = glfw.KEY_7,
	Num8         = glfw.KEY_8,
	Num9         = glfw.KEY_9,
	Semicolon    = glfw.KEY_SEMICOLON,
	Equal        = glfw.KEY_EQUAL,

	// Letters
	A            = glfw.KEY_A,
	B            = glfw.KEY_B,
	C            = glfw.KEY_C,
	D            = glfw.KEY_D,
	E            = glfw.KEY_E,
	F            = glfw.KEY_F,
	G            = glfw.KEY_G,
	H            = glfw.KEY_H,
	I            = glfw.KEY_I,
	J            = glfw.KEY_J,
	K            = glfw.KEY_K,
	L            = glfw.KEY_L,
	M            = glfw.KEY_M,
	N            = glfw.KEY_N,
	O            = glfw.KEY_O,
	P            = glfw.KEY_P,
	Q            = glfw.KEY_Q,
	R            = glfw.KEY_R,
	S            = glfw.KEY_S,
	T            = glfw.KEY_T,
	U            = glfw.KEY_U,
	V            = glfw.KEY_V,
	W            = glfw.KEY_W,
	X            = glfw.KEY_X,
	Y            = glfw.KEY_Y,
	Z            = glfw.KEY_Z,
	LeftBracket  = glfw.KEY_LEFT_BRACKET,
	Backslash    = glfw.KEY_BACKSLASH,
	RightBracket = glfw.KEY_RIGHT_BRACKET,
	GraveAccent  = glfw.KEY_GRAVE_ACCENT,
	World1       = glfw.KEY_WORLD_1,
	World2       = glfw.KEY_WORLD_2,

	// Function keys
	Escape       = glfw.KEY_ESCAPE,
	Enter        = glfw.KEY_ENTER,
	Tab          = glfw.KEY_TAB,
	Backspace    = glfw.KEY_BACKSPACE,
	Insert       = glfw.KEY_INSERT,
	Delete       = glfw.KEY_DELETE,
	Right        = glfw.KEY_RIGHT,
	Left         = glfw.KEY_LEFT,
	Down         = glfw.KEY_DOWN,
	Up           = glfw.KEY_UP,
	PageUp       = glfw.KEY_PAGE_UP,
	PageDown     = glfw.KEY_PAGE_DOWN,
	Home         = glfw.KEY_HOME,
	End          = glfw.KEY_END,
	CapsLock     = glfw.KEY_CAPS_LOCK,
	ScrollLock   = glfw.KEY_SCROLL_LOCK,
	NumLock      = glfw.KEY_NUM_LOCK,
	PrintScreen  = glfw.KEY_PRINT_SCREEN,
	Pause        = glfw.KEY_PAUSE,
	F1           = glfw.KEY_F1,
	F2           = glfw.KEY_F2,
	F3           = glfw.KEY_F3,
	F4           = glfw.KEY_F4,
	F5           = glfw.KEY_F5,
	F6           = glfw.KEY_F6,
	F7           = glfw.KEY_F7,
	F8           = glfw.KEY_F8,
	F9           = glfw.KEY_F9,
	F10          = glfw.KEY_F10,
	F11          = glfw.KEY_F11,
	F12          = glfw.KEY_F12,

	// Keypad
	Kp0          = glfw.KEY_KP_0,
	Kp1          = glfw.KEY_KP_1,
	Kp2          = glfw.KEY_KP_2,
	Kp3          = glfw.KEY_KP_3,
	Kp4          = glfw.KEY_KP_4,
	Kp5          = glfw.KEY_KP_5,
	Kp6          = glfw.KEY_KP_6,
	Kp7          = glfw.KEY_KP_7,
	Kp8          = glfw.KEY_KP_8,
	Kp9          = glfw.KEY_KP_9,
	KpDecimal    = glfw.KEY_KP_DECIMAL,
	KpDivide     = glfw.KEY_KP_DIVIDE,
	KpMultiply   = glfw.KEY_KP_MULTIPLY,
	KpSubtract   = glfw.KEY_KP_SUBTRACT,
	KpAdd        = glfw.KEY_KP_ADD,
	KpEnter      = glfw.KEY_KP_ENTER,
	KpEqual      = glfw.KEY_KP_EQUAL,

	// Modifiers
	LeftShift    = glfw.KEY_LEFT_SHIFT,
	LeftControl  = glfw.KEY_LEFT_CONTROL,
	LeftAlt      = glfw.KEY_LEFT_ALT,
	LeftSuper    = glfw.KEY_LEFT_SUPER,
	RightShift   = glfw.KEY_RIGHT_SHIFT,
	RightControl = glfw.KEY_RIGHT_CONTROL,
	RightAlt     = glfw.KEY_RIGHT_ALT,
	RightSuper   = glfw.KEY_RIGHT_SUPER,
	Menu         = glfw.KEY_MENU,
}

Input_State :: struct {
	keys:              [glfw.KEY_LAST + 1]KeyState,
	mouse_buttons:     [glfw.MOUSE_BUTTON_LAST + 1]KeyState,
	scroll_delta:      f32,
	current_mouse_pos: vmath.vec2,
	last_mouse_pos:    vmath.vec2,
}

// ---------------------------------------------------------------------------
// GLFW callbacks
//
// These are `proc "c"`, so they can't capture anything and have no Odin
// context. The InputState is stashed on the window via the user pointer and
// fetched back out here. Fixed arrays (not maps) are used so nothing needs to
// allocate inside a callback.
// ---------------------------------------------------------------------------

@(private)
get_state :: #force_inline proc "contextless" (window: glfw.WindowHandle) -> ^Input_State {
	state := cast(^Window_State)glfw.GetWindowUserPointer(window)
	return state.input_state
}

key_callback :: proc "c" (window: glfw.WindowHandle, key, scancode, action, mods: i32) {
	if key == glfw.KEY_UNKNOWN {
		return
	}
	get_state(window).keys[key] = KeyState(action)
}

mouse_callback :: proc "c" (window: glfw.WindowHandle, button, action, mods: i32) {
	get_state(window).mouse_buttons[button] = KeyState(action)
}

scroll_callback :: proc "c" (window: glfw.WindowHandle, xoffset, yoffset: f64) {
	get_state(window).scroll_delta += f32(yoffset)
}

// ---------------------------------------------------------------------------
// Lifecycle
// ---------------------------------------------------------------------------

init_input :: proc(window: ^Window) {
	handle := window.handle
	glfw.SetKeyCallback(handle, key_callback)
	glfw.SetMouseButtonCallback(handle, mouse_callback)
	glfw.SetScrollCallback(handle, scroll_callback)
}

// Call once per frame. Resets per-frame values, pumps GLFW events, updates
// the mouse position, and returns the state for this frame.
poll_events :: proc(window: ^Window) -> ^Input_State {
	state := get_state(window.handle)
	state.scroll_delta = 0

	glfw.PollEvents()

	x, y := glfw.GetCursorPos(window.handle)
	_, height := glfw.GetWindowSize(window.handle)
	state.last_mouse_pos = state.current_mouse_pos
	state.current_mouse_pos = {f32(x), f32(height) - f32(y)}

	return state
}

// ---------------------------------------------------------------------------
// Queries
// ---------------------------------------------------------------------------

is_pressed :: proc {
	is_pressed_key,
	is_pressed_mouse,
}

is_held :: proc {
	is_held_key,
	is_held_mouse,
}

is_held_key :: proc(state: ^Input_State, key: Key) -> bool {
	if key == .Unknown {return false}
	s := state.keys[int(key)]
	return s == .Pressed || s == .Repeat
}

is_held_mouse :: proc(state: ^Input_State, button: MouseButton) -> bool {
	s := state.mouse_buttons[int(button)]
	return s == .Pressed || s == .Repeat
}

is_pressed_key :: proc(state: ^Input_State, key: Key) -> bool {
	if key == .Unknown {return false}
	s := state.keys[int(key)]
	return s == .Pressed || s == .Repeat
}

is_pressed_mouse :: proc(state: ^Input_State, button: MouseButton) -> bool {
	s := state.mouse_buttons[int(button)]
	return s == .Pressed || s == .Repeat
}

get_scroll_delta :: proc(state: ^Input_State) -> f32 {
	return state.scroll_delta
}

get_mouse_pos :: proc(state: ^Input_State) -> vmath.vec2 {
	return state.current_mouse_pos
}

get_last_mouse_pos :: proc(state: ^Input_State) -> vmath.vec2 {
	return state.last_mouse_pos
}

get_mouse_delta :: proc(state: ^Input_State) -> vmath.vec2 {
	return state.current_mouse_pos - state.last_mouse_pos
}
