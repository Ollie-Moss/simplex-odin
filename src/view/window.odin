package view

import "base:runtime"
import "core:fmt"
import "core:strings"
import "simplex:vmath"
import "vendor:OpenGL"
import "vendor:glfw"

Window_State :: struct {
	input_state: ^Input_State,
	window:      ^Window,
}

Window :: struct {
	handle:  glfw.WindowHandle,
	surface: Surface,
}

Window_Options :: struct {
	windowSize: vmath.uvec2,
	title:      string,
	vsync:      bool,
}

init :: proc() {
	glfw.SetErrorCallback(error_callback)

	if !glfw.Init() {
		panic("EXIT_FAILURE")
	}

	glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 2)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 0)
}

update_title :: proc(window: ^Window, title: string) {
	glfw.SetWindowTitle(window.handle, strings.clone_to_cstring(title))
}

get_window_size :: proc(window: ^Window) -> vmath.ivec2 {
	w, h := glfw.GetWindowSize(window.handle)
	return {w, h}
}

create_window :: proc(options: Window_Options) -> ^Window {
	windowHandle := glfw.CreateWindow(
		i32(options.windowSize.x),
		i32(options.windowSize.y),
		strings.clone_to_cstring(options.title),
		nil,
		nil,
	)

	if windowHandle == nil {
		panic("EXIT_FAILURE")
	}

	glfw.MakeContextCurrent(windowHandle)
	glfw.SetFramebufferSizeCallback(windowHandle, framebuffer_size_callback)

	if (!options.vsync) {
		glfw.SwapInterval(-1)
	}


	window := new(Window)
	window.handle = windowHandle
	window.surface = Surface {
		width  = options.windowSize.x,
		height = options.windowSize.y,
	}

	state := new(Window_State)
	state.input_state = new(Input_State)
	state.window = window

	glfw.SetWindowUserPointer(windowHandle, state)

	return window
}

close_window :: proc(window: ^Window) {
	free(get_state(window.handle))
	glfw.SetWindowUserPointer(window.handle, nil)
	glfw.DestroyWindow(window.handle)
	glfw.Terminate()
}

error_callback :: proc "c" (code: i32, desc: cstring) {
	context = runtime.default_context()
	fmt.println(desc, code)
}

framebuffer_size_callback :: proc "c" (window: glfw.WindowHandle, width: i32, height: i32) {
	state := cast(^Window_State)glfw.GetWindowUserPointer(window)

	state.window.surface.width = u32(width)
	state.window.surface.height = u32(height)

	OpenGL.Viewport(0, 0, width, height)
}

swap_buffers :: proc(window: ^Window) {
	glfw.SwapBuffers(window.handle)
}

should_quit :: proc(window: ^Window) -> bool {
	return bool(glfw.WindowShouldClose(window.handle))
}
