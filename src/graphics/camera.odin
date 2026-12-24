package graphics

import "core:fmt"
import "core:math/linalg"
import "simplex:view"
import "simplex:vmath"

projection :: proc(
	cam: ^Camera,
	transform: ^vmath.Transform,
	surface: ^view.Surface,
	calculate: Projection_Proc,
) -> Projection {
	return Projection {
		cam = cam,
		transform = transform,
		surface = surface,
		calculate = calculate_projection,
		calculate_impl = calculate,
	}
}

calculate_projection :: proc(projection: ^Projection) -> matrix[4, 4]f32 {
	return projection.calculate_impl(projection.cam, projection.transform, projection.surface^)
}

Projection_Proc :: proc(_: ^Camera, _: ^vmath.Transform, _: view.Surface) -> matrix[4, 4]f32

Projection :: struct {
	cam:            ^Camera,
	transform:      ^vmath.Transform,
	surface:        ^view.Surface,
	calculate:      proc(_: ^Projection) -> matrix[4, 4]f32,
	calculate_impl: Projection_Proc,
}

Camera :: struct {
	using camera: Camera_Base,
	kind:         Camera_Kind,
}

Camera_Kind :: union {
	Ortho_Camera,
	Perspective_Camera,
}

Camera_Base :: struct {
	nearZClip:  f32,
	farZClip:   f32,
	projection: Projection,
}

Ortho_Camera :: struct {
	zoom:            f32,
	smoothing_speed: f32,
	deadzone:        [2]vmath.vec2,
}

Perspective_Camera :: struct {}

camera_2d :: proc(transform: ^vmath.Transform, surface: ^view.Surface) -> ^Camera {
	cam := new(Camera)

	cam.nearZClip = -100.0
	cam.farZClip = 100.0
	cam.projection = projection(cam, transform, surface, ortho_projection)

	ortho := Ortho_Camera {
		zoom = 1.0,
	}

	cam.kind = ortho
	return cam
}

ortho_projection :: proc(
	cam: ^Camera,
	transform: ^vmath.Transform,
	surface: view.Surface,
) -> matrix[4, 4]f32 {
	ortho, is_ortho := cam.kind.(Ortho_Camera)
	assert(is_ortho)

	halfWidth := f32(surface.width) / ortho.zoom / 2.0
	halfHeight := f32(surface.height) / ortho.zoom / 2.0

	return linalg.matrix_ortho3d(
		transform.position.x - halfWidth,
		transform.position.x + halfWidth,
		transform.position.y - halfHeight,
		transform.position.y + halfHeight,
		cam.nearZClip,
		cam.farZClip,
	)
}
