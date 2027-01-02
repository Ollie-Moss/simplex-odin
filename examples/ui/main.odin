#+feature dynamic-literals
package todo_app

import "core:fmt"
import "core:strings"
import "simplex:assets"
import "simplex:graphics"
import "simplex:perf"
import "simplex:ui"
import "simplex:ui_host"
import "simplex:view"

main :: proc() {
	view.init()
	window := view.create_window({windowSize = {1280, 720}, title = "Simplex", vsync = false})
	defer view.close_window(window)

	asset_registry := assets.make_registry()
	defer assets.destroy_registry(&asset_registry)

	graphics.init()
	graphics.load_defaults(&asset_registry)
	ui_host.load_defaults(&asset_registry)

	view.init_input(window)

	main_ui := ui_host.make_ui(&asset_registry, &window.surface)

	stats := perf.make_engine_stats()

	for !view.should_quit(window) {

		perf.calculate_stats(&stats, 0.04)
		graphics.clear_color(ui.hex(0x2C2B2E))
		input_state := view.poll_events(window)

		fps_str := fmt.tprintf("%.0f", stats.fps)
		fps_display := fmt.tprintf(
			"FPS: |%s|",
			strings.center_justify(fps_str, 20, " ", context.temp_allocator),
		)

		// ui
		ui_host.layout(main_ui, create_main_ui(input_state, fps_display))
		ui_host.render(main_ui, &asset_registry)

		view.swap_buffers(window)
		free_all(context.temp_allocator)
	}
}

create_main_ui :: proc(state: ^view.Input_State, fps_display: string) -> ui.Element {
	return ui.column(
		ui.Style {
			width_mode = .Grow,
			height_mode = .Grow,
			color = ui.hex(0x121211),
			padding = {10, 10, 10, 10},
			gap = 12,
		},
		ui.column(
			ui.Style {
				main_align = .Start,
				width_mode = .Grow,
				height_mode = .Grow,
				color = ui.hex(0x262624),
				padding = {top = 20, left = 20},
			}, // header
			ui.label("Hello, World!", {height_mode = .Hug, color = {0, 0, 0, 0}}),
			ui.label(fps_display, {height_mode = .Hug, color = {0, 0, 0, 0}}),
		),
		ui.element(
			ui.Style{width_mode = .Grow, color = ui.hex(0x262624)}, // content
			ui.show(view.is_held_mouse(state, .Mouse1), ui.label("Mouse Held")),
		),
	)
}
