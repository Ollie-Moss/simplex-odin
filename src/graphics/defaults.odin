package graphics

import "simplex:assets"

Defaults :: struct {
	sprite_shader: Shader_Handle,
}

load_defaults :: proc(registry: ^assets.Asset_Registry) -> ^Defaults {
	defaults := Defaults {
		sprite_shader = load_shader_from_source(
			registry,
			{
				vertexSource = #load("../shaders/sprite.vert", string),
				fragmentSource = #load("../shaders/sprite.frag", string),
			},
		),
	}
	return assets.set_defaults(registry, defaults)
}

get_defaults :: proc(asset_registry: ^assets.Asset_Registry) -> ^Defaults {
	return assets.get_defaults(asset_registry, Defaults)
}
