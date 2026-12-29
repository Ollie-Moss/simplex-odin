package color

import "simplex:vmath"

hex :: proc(color: u32) -> vmath.vec4 {
	return {
		f32((color >> 16) & 0xFF) / 255,
		f32((color >> 8) & 0xFF) / 255,
		f32(color & 0xFF) / 255,
		1,
	}
}
