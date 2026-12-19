package platformer

import "core:fmt"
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

	reg := assets.make_registry()
	defer assets.destroy_registry(&reg)

	graphics.init()
	graphics.load_defaults(&reg)

	view.init_input(window)

	main_ui := ui_host.make_ui(&reg, &window.surface)

	stats := perf.make_engine_stats()

	for !view.should_quit(window) {
		perf.calculate_fps(&stats)
		graphics.clear_color(ui.hex(0x2C2B2E))
		input_state := view.poll_events(window)

		fps_display := fmt.tprintf("FPS: %.0f", stats.fps)

		graphics.draw_text(&reg, fps_display, position = {20, 20})
		graphics.draw_rect(
			&reg,
			position = {500, 500, 0},
			size = {200, 200},
			color = ui.hex(0xFFFFFF),
		)
		graphics.default_render(&reg, &window.surface)

		// ui
		ui_host.layout(main_ui, create_main_ui(input_state, fps_display))
		ui_host.render(main_ui, &reg)


		view.swap_buffers(window)
		free_all(context.temp_allocator)
	}
}

create_main_ui :: proc(state: ^view.InputState, fps_display: string) -> ui.Element {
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
