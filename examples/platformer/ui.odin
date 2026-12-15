package example_simplex

import "simplex:input"
import "simplex:ui"
import "simplex:ui_host"
import "simplex:vmath"

game_ui :: proc(tree: ^ui.Tree, fps_display: string, surface_size: vmath.vec2) {
	ui_view := ui.column(
		ui.Style {
			width_mode = .Grow,
			height_mode = .Grow,
			color = ui.hex(0x121211),
			padding = {10, 10, 10, 10},
			gap = 12,
		},
		ui.row(
			ui.Style{width_mode = .Grow, height_mode = .Grow, color = ui.hex(0x262624)}, // header
			ui.label(fps_display, {width_mode = .Grow, color = {0, 0, 0, 0}}),
		),
		ui.element(
			ui.Style{width_mode = .Grow, color = ui.hex(0x262624)}, // content
			ui.show(input.is_held_mouse(.Mouse1), ui.label("Mouse Held")),
		),
	)


	ui.reconcile(tree, ui_view)
	ui.layout(tree, surface_size)
	cmds := make([dynamic]ui.Render_Command, context.temp_allocator)
	ui.render(tree.root, &cmds)
	ui_host.render_ui(&ui_renderer, font_provider, &cmds)
}
