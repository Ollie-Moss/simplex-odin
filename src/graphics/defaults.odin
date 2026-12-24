package graphics

import "simplex:assets"
import "simplex:view"
import "simplex:vmath"

Defaults :: struct {
	arial:         Font_Handle,
	sprite_shader: Shader_Handle,
	renderer:      BatchRenderer2D,
}

load_defaults :: proc(reg: ^assets.Asset_Registry) -> ^Defaults {
	defaults := Defaults{}
	defaults.sprite_shader = load_shader_from_source(
		reg,
		{
			vertexSource = #load("../shaders/sprite.vert", string),
			fragmentSource = #load("../shaders/sprite.frag", string),
		},
	)
	assets.set_defaults(reg, defaults)
	defaults.arial = load_font_from_bytes(reg, {raw_data = #load("../../fonts/arial.ttf")})

	defaults.renderer = make_renderer_2D(reg)
	return assets.set_defaults(reg, defaults)
}

get_defaults :: proc(asset_registry: ^assets.Asset_Registry) -> ^Defaults {
	return assets.get_defaults(asset_registry, Defaults)
}

default_render :: proc(reg: ^assets.Asset_Registry, surface: ^view.Surface) {
	render(
		&get_defaults(reg).renderer,
		reg,
		vmath.calculate_projection({f32(surface.width), f32(surface.height)}),
	)
}

default_render_cam :: proc(reg: ^assets.Asset_Registry, cam: ^Camera) {
	render(&get_defaults(reg).renderer, reg, cam.projection.calculate(&cam.projection))
}
