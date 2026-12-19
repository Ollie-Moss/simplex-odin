package graphics

import "simplex:assets"
import "simplex:vmath"


Text_Command :: struct {
	position: vmath.vec2,
	color:    vmath.vec4,
	font:     ^Font,
	text:     string,
	size:     u16,
}

submit_text_command :: proc(renderer: ^BatchRenderer2D, cmd: Text_Command) {
	position := cmd.position.xy
	for code_point, i in cmd.text {
		char, scale := get_character(cmd.font, code_point, cmd.size)

		descent := f32(char.texture_size.y - char.y_bearing) * scale
		vertex := Quad_Vertex_2D {
			position         = {position.x, position.y - descent, 0},
			size             = vmath.vec2(char.texture_size) * scale,
			color            = cmd.color,
			texture_position = vmath.vec2(char.texture_offset) / cmd.font.atlas_size,
			texture_size     = vmath.vec2(char.texture_size) / cmd.font.atlas_size,
			texture          = cmd.font.texture,
		}

		// flip y
		// vertex.texture_position.y += vertex.texture_size.y
		// vertex.texture_size.y *= -1

		append(&renderer.buffer, vertex)

		advance := char.advance
		if i < len(cmd.text) - 1 {
			next_code_point := rune(cmd.text[i + 1])
			pair := get_kern_pair(code_point, next_code_point)
			if pair in cmd.font.kern_lookup {
				advance += cmd.font.kern_lookup[pair]
			}
		}

		position.x += f32(char.advance) * char.scale * scale
	}
}

draw_text :: proc(
	reg: ^assets.Asset_Registry,
	text: string,
	font_size: u16 = 24,
	color: vmath.vec4 = {0, 0, 0, 1},
	position: vmath.vec2 = {0, 0},
) {
	submit_text_command(
		&get_defaults(reg).renderer,
		Text_Command {
			text = text,
			font = assets.get_asset(reg, Font, get_defaults(reg).arial),
			size = font_size,
			color = color,
			position = position,
		},
	)
}
