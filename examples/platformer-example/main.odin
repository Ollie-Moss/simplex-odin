#+feature dynamic-literals
package todo_app

import "simplex:assets"
import "simplex:graphics"
import "simplex:ui"
import "simplex:ui_host"
import "simplex:view"

main :: proc() {
	view.init()
	window := view.create_window({windowSize = {1280, 720}, title = "Simplex", vsync = true})
	defer view.close_window(window)

	asset_registry := assets.make_registry()
	defer assets.destroy_registry(&asset_registry)

	graphics.init()
	graphics.load_defaults(&asset_registry)
	ui_host.load_defaults(&asset_registry)

	view.init_input(window)

	main_ui := ui_host.make_ui(&asset_registry, &window.surface)

	for !view.should_quit(window) {
		graphics.clear_color(ui.hex(0x2C2B2E))
		input_state := view.poll_events(window)

		// ui
		ui_host.layout(main_ui, create_main_ui(input_state))
		ui_host.render(main_ui, &asset_registry)

		view.swap_buffers(window)
		free_all(context.temp_allocator)
	}
}

create_main_ui :: proc(state: ^view.InputState) -> ui.Element {
	return ui.column(
		ui.Style {
			width_mode = .Grow,
			height_mode = .Grow,
			color = ui.hex(0x121211),
			padding = {10, 10, 10, 10},
			gap = 12,
		},
		ui.row(
			ui.Style {
				main_align = .Center,
				width_mode = .Grow,
				height_mode = .Grow,
				color = ui.hex(0x262624),
			}, // header
			ui.label("Hello, World!", {width_mode = .Hug, color = {0, 0, 0, 0}}),
		),
		ui.element(
			ui.Style{width_mode = .Grow, color = ui.hex(0x262624)}, // content
			ui.show(view.is_held_mouse(state, .Mouse1), ui.label("Mouse Held")),
		),
	)
}
