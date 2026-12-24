package platformer

import "core:fmt"
import "simplex:assets"
import "simplex:ecs"
import "simplex:graphics"
import "simplex:perf"
import "simplex:ui"
import "simplex:ui_host"
import "simplex:view"
import "simplex:vmath"

GRAVITY :: vmath.vec2{0, -1200}

App_Ctx :: struct {
	asset_reg:   ^assets.Asset_Registry,
	ecs_reg:     ^ecs.Registry,
	input_state: ^view.InputState,
	delta_time:  f32,
}

Character_Controller :: struct {
	move_speed: f32,
	jump_force: f32,
}

Rigid_Body_2D :: struct {
	velocity: vmath.vec2,
}

Renderer_2D :: struct {}

main :: proc() {
	view.init()
	window := view.create_window({windowSize = {1280, 720}, title = "Simplex", vsync = false})
	defer view.close_window(window)

	reg := assets.make_registry()
	defer assets.destroy_registry(&reg)

	ecs_reg := ecs.make_registry()
	defer ecs.destroy_registry(ecs_reg)

	graphics.init()
	graphics.load_defaults(&reg)

	view.init_input(window)

	main_ui := ui_host.make_ui(&reg, &window.surface)

	cam_transform := vmath.Transform {
		position = {0, 360, 0},
	}
	cam2d := graphics.camera_2d(&cam_transform, &window.surface)
	fmt.println(cam2d.projection.transform)

	stats := perf.make_engine_stats()

	physics_view := ecs.create_view(ecs_reg, vmath.Transform, Rigid_Body_2D)
	render_view := ecs.create_view(ecs_reg, vmath.Transform, Renderer_2D)

	player := ecs.create_entity(ecs_reg)
	ecs.emplace_component(ecs_reg, player, vmath.Transform{size = {50, 50, 0}})
	ecs.emplace_component(ecs_reg, player, Rigid_Body_2D{})
	ecs.emplace_component(ecs_reg, player, Renderer_2D{})
	ecs.emplace_component(
		ecs_reg,
		player,
		Character_Controller{move_speed = 200, jump_force = 500},
	)

	for !view.should_quit(window) {
		perf.calculate_fps(&stats)
		graphics.clear_color(ui.hex(0x2C2B2E))
		input_state := view.poll_events(window)

		ctx := App_Ctx {
			asset_reg   = &reg,
			ecs_reg     = ecs_reg,
			input_state = input_state,
			delta_time  = f32(stats.dt),
		}


		handle_movement(&ctx, player)
		ecs.iterate_view(&physics_view, &ctx, physics_system)
		ecs.iterate_view(&render_view, &ctx, render_system)

		graphics.default_render_cam(&reg, cam2d)

		graphics.draw_text(&reg, fmt.tprintf("FPS: %.0f", stats.fps), position = {20, 20})
		graphics.default_render(&reg, &window.surface)

		// ui
		// ui_host.layout(main_ui, create_main_ui(input_state, fps_display))
		// ui_host.render(main_ui, &reg)

		view.swap_buffers(window)
		free_all(context.temp_allocator)
	}
}

physics_system :: proc(
	ctx: ^App_Ctx,
	entity: ecs.Entity,
	transform: ^vmath.Transform,
	rb: ^Rigid_Body_2D,
) {
	acceleration := GRAVITY
	rb.velocity += acceleration * ctx.delta_time

	position_delta := rb.velocity * ctx.delta_time
	transform.position += vmath.vec3{position_delta.x, position_delta.y, 0}

	if (transform.position.y <= 0) {
		rb.velocity = 0
		transform.position.y = 0
	}
}

render_system :: proc(
	ctx: ^App_Ctx,
	entity: ecs.Entity,
	transform: ^vmath.Transform,
	renderer: ^Renderer_2D,
) {
	graphics.draw_rect(
		ctx.asset_reg,
		position = transform.position,
		size = transform.size.xy,
		color = ui.hex(0xFFFFFF),
	)
}

handle_movement :: proc(ctx: ^App_Ctx, player: ecs.Entity) {
	transform := ecs.get_component(ctx.ecs_reg, player, vmath.Transform)
	rb := ecs.get_component(ctx.ecs_reg, player, Rigid_Body_2D)
	character_controller := ecs.get_component(ctx.ecs_reg, player, Character_Controller)

	move_speed := character_controller.move_speed * ctx.delta_time

	if (view.is_pressed(ctx.input_state, .Space) && transform.position.y <= 0) {
		rb.velocity.y = character_controller.jump_force
	}
	if (view.is_held(ctx.input_state, .D)) {
		transform.position.x += move_speed
	}
	if (view.is_held(ctx.input_state, .A)) {
		transform.position.x -= move_speed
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
