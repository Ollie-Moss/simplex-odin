package ui_host

import "simplex:assets"
import "simplex:graphics"

Defaults :: struct {
	arial: graphics.Font_Handle,
}

load_defaults :: proc(registry: ^assets.Asset_Registry) -> ^Defaults {
	defaults := Defaults {
		arial = graphics.load_font_from_bytes(
			registry,
			{raw_data = #load("../../fonts/arial.ttf")},
		),
	}
	return assets.set_defaults(registry, defaults)
}

get_defaults :: proc(asset_registry: ^assets.Asset_Registry) -> ^Defaults {
	return assets.get_defaults(asset_registry, Defaults)
}
