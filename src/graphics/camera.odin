package graphics

import "core:math/linalg"
import "simplex:view"
import "simplex:vmath"

Camera :: struct #all_or_none {
	nearZClip: f32,
	farZClip:  f32,
	transform: vmath.Transform,
	surface:   ^view.Surface,
	variant:   Camera_Variant,
}

Camera_Variant :: union {
	^Ortho_Camera,
	^Perspective_Camera,
}

Ortho_Camera :: struct {
	using base:  Camera,
	zoom:        f32,
	target_zoom: f32,
}

Perspective_Camera :: struct {
	using base: Camera,
}

camera_2d :: proc(surface: ^view.Surface) -> ^Ortho_Camera {
	cam := new(Ortho_Camera)
	cam.base = Camera {
		nearZClip = -100,
		farZClip = 100,
		surface = surface,
		variant = cam,
		transform = vmath.Transform{position = {0, 0, 0}, size = {0, 0, 0}},
	}
	cam.zoom = 1
	cam.target_zoom = 1
	return cam
}

calculate_projection :: proc(cam: ^Camera) -> matrix[4, 4]f32 {
	switch c in cam.variant {
	case ^Ortho_Camera:
		return ortho_projection(c)
	case ^Perspective_Camera:
		return 1 // TODO: identity for now
	}
	return 1
}

ortho_projection :: proc(cam: ^Ortho_Camera) -> matrix[4, 4]f32 {
	half_width := f32(cam.surface.width) / cam.zoom / 2
	half_height := f32(cam.surface.height) / cam.zoom / 2
	pos := cam.transform.position

	return linalg.matrix_ortho3d(
		pos.x - half_width,
		pos.x + half_width,
		pos.y - half_height,
		pos.y + half_height,
		cam.nearZClip,
		cam.farZClip,
	)
}
