package graphics

import "simplex:assets"
import "simplex:vmath"

Rect_Command :: struct {
	position: vmath.vec3,
	size:     vmath.vec2,
	color:    vmath.vec4,
	flip_tex: bool,
	texture:  Texture_Handle,
}

draw_rect :: proc(
	reg: ^assets.Asset_Registry,
	position: vmath.vec3 = {0, 0, 0},
	size: vmath.vec2 = {100, 100},
	color: vmath.vec4 = {0, 0, 0, 1},
) {
	submit_rect_command(
		&get_defaults(reg).renderer,
		&Rect_Command {
			position = position,
			size = size,
			texture = assets.NULL_ASSET,
			color = color,
		},
	)
}

submit_rect_command :: proc(renderer: ^BatchRenderer2D, cmd: ^Rect_Command) {
	vertex := Quad_Vertex_2D {
		position         = cmd.position,
		size             = cmd.size.xy,
		color            = cmd.color,
		texture_position = cmd.position.xy,
		texture_size     = {1, 1},
	}

	if cmd.flip_tex {
		vertex.texture_size = {1, -1}
	}

	vertex.texture = cmd.texture
	append(&renderer.buffer, vertex)
}
