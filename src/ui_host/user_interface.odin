package ui_host

import "simplex:vmath"
import "simplex:assets"
import "simplex:graphics"
import "simplex:ui"
import "simplex:view"

UserInterface :: struct {
	tree:          ^ui.Tree,
	renderer:      graphics.BatchRenderer2D,
	font_provider: ^Font_Provider,
	// borrowed
	surface:       ^view.Surface,
	cmd_buf:       [dynamic]ui.Render_Command,
}

make_ui :: proc(reg: ^assets.Asset_Registry, surface: ^view.Surface) -> ^UserInterface {
	user_interface := new(UserInterface)

	user_interface.renderer = graphics.make_renderer_2D(reg)

	user_interface.font_provider = make_font_provider(reg)
	store_font(user_interface.font_provider, "Arial", graphics.get_defaults(reg).arial)

	backend := make_backend(user_interface.font_provider)
	user_interface.tree = ui.make_tree(backend)
	user_interface.cmd_buf = make([dynamic]ui.Render_Command)
	user_interface.surface = surface

	return user_interface
}

destroy_ui :: proc(user_interface: ^UserInterface) {
	defer graphics.destroy_renderer_2d(&user_interface.renderer)
	defer delete_font_provider(user_interface.font_provider)
	defer ui.delete_tree(user_interface.tree)
}

layout :: proc(user_interface: ^UserInterface, element: ui.Element) {
	tree := user_interface.tree
	s := user_interface.surface
	ui.reconcile(tree, element)
	ui.layout(tree, {f32(s.width), f32(s.height)})
}

render :: proc(user_interface: ^UserInterface, reg: ^assets.Asset_Registry) {
	ui.render(user_interface.tree.root, &user_interface.cmd_buf)
	render_ui(&user_interface.renderer, user_interface.font_provider, &user_interface.cmd_buf)

	s := user_interface.surface
	graphics.render(
		&user_interface.renderer,
		reg,
		vmath.calculate_projection({f32(s.width), f32(s.height)}),
	)
	clear(&user_interface.cmd_buf)
}
