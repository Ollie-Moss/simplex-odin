package platformer

import "core:fmt"
import "core:math"
import "simplex:app"
import "simplex:assets"
import "simplex:color"
import "simplex:ecs"
import "simplex:graphics"
import "simplex:perf"
import "simplex:ui"
import "simplex:ui_host"
import "simplex:view"
import "simplex:vmath"

GRAVITY :: vmath.vec2{0, -1200}

Character_Controller :: struct {
	move_speed: f32,
	jump_force: f32,
}

Rigid_Body_2D :: struct {
	velocity: vmath.vec2,
	forces:   [dynamic]vmath.vec2,
	mass:     f32,
}


Renderer_2D :: struct {}

ease_out :: proc(from, to, duration, dt: f32) -> f32 {
	return math.lerp(from, to, 1 - math.pow(f32(0.01), dt / duration))
}

main :: proc() {
	ctx := app.init({windowSize = {1280, 720}, title = "Simplex", vsync = false})
	defer app.stop(&ctx)

	main_ui := ui_host.make_ui(ctx.asset_reg, &ctx.window.surface)

	cam_transform := vmath.Transform {
		position = {0, 360, 0},
	}
	cam2d := graphics.camera_2d(&cam_transform, &ctx.window.surface)

	player := create_player(ctx.ecs_reg)

	physics_view := ecs.create_view(ctx.ecs_reg, vmath.Transform, Rigid_Body_2D)
	render_view := ecs.create_view(ctx.ecs_reg, vmath.Transform, Renderer_2D)

	for !view.should_quit(ctx.window) {
		app.begin_frame(&ctx)

		handle_movement(&ctx, player)

		for perf.tick_step(&ctx.fixed_step) {
			ecs.iterate_view(&physics_view, &ctx, physics_system)
		}
		ecs.iterate_view(&render_view, &ctx, render_system)

		cam2d.target_zoom += ctx.input_state.scroll_delta * (0.5 * cam2d.zoom / 5.0)
		cam2d.zoom = ease_out(cam2d.zoom, cam2d.target_zoom, 0.25, f32(ctx.time_info.delta_time))

		graphics.default_render_cam(ctx.asset_reg, cam2d)

		// ui
		ui_host.layout(
			main_ui,
			create_main_ui(ctx.input_state, fmt.tprintf("FPS: %.0f", ctx.time_info.fps)),
		)

		ui_host.render(main_ui, ctx.asset_reg)

		app.end_frame(&ctx)
	}
}

create_player :: proc(ecs_reg: ^ecs.Registry) -> ecs.Entity {
	player := ecs.create_entity(ecs_reg)
	ecs.emplace_component(ecs_reg, player, vmath.Transform{size = {50, 50, 0}})
	ecs.emplace_component(ecs_reg, player, Rigid_Body_2D{mass = 10})
	ecs.emplace_component(ecs_reg, player, Renderer_2D{})
	ecs.emplace_component(
		ecs_reg,
		player,
		Character_Controller{move_speed = 700, jump_force = 750},
	)
	return player
}

inverse_mass :: proc(rb: ^Rigid_Body_2D) -> f32 {
	return 1.0 / rb.mass
}

physics_system :: proc(
	ctx: ^app.App_Ctx,
	entity: ecs.Entity,
	transform: ^vmath.Transform,
	rb: ^Rigid_Body_2D,
) {
	// drag
	append(&rb.forces, -rb.velocity * rb.mass)

	force_sum := vmath.vec2{0, 0}
	for force in rb.forces {
		force_sum += force
	}
	clear(&rb.forces)

	acceleration := vmath.vec2{0, 0}
	acceleration += force_sum * inverse_mass(rb)
	acceleration += GRAVITY

	rb.velocity += acceleration * f32(ctx.fixed_step.step)

	position_delta := rb.velocity * f32(ctx.fixed_step.step)
	transform.position += vmath.vec3{position_delta.x, position_delta.y, 0}

	if (transform.position.y <= 0) {
		rb.velocity.y = 0
		transform.position.y = 0
	}
}

render_system :: proc(
	ctx: ^app.App_Ctx,
	entity: ecs.Entity,
	transform: ^vmath.Transform,
	renderer: ^Renderer_2D,
) {
	graphics.draw_rect(
		ctx.asset_reg,
		position = transform.position,
		size = transform.size.xy,
		color = color.hex(0xFFFFFF),
	)
}

handle_movement :: proc(ctx: ^app.App_Ctx, player: ecs.Entity) {
	transform := ecs.get_component(ctx.ecs_reg, player, vmath.Transform)
	rb := ecs.get_component(ctx.ecs_reg, player, Rigid_Body_2D)
	character_controller := ecs.get_component(ctx.ecs_reg, player, Character_Controller)

	move_speed := character_controller.move_speed

	if (view.is_pressed(ctx.input_state, .Space) && transform.position.y <= 0) {
		rb.velocity.y = character_controller.jump_force
	}
	if (view.is_held(ctx.input_state, .D)) {
		rb.velocity.x += move_speed * 10 * f32(ctx.time_info.delta_time)
		rb.velocity.x = math.min(move_speed, rb.velocity.x)
	}
	if (view.is_held(ctx.input_state, .A)) {
		rb.velocity.x += -move_speed * 10 * f32(ctx.time_info.delta_time)
		rb.velocity.x = math.max(-move_speed, rb.velocity.x)
	}
}

create_main_ui :: proc(state: ^view.Input_State, fps_display: string) -> ui.Element {
	return ui.column(
		ui.Style {
			width_mode = .Fixed,
			height_mode = .Grow,
			width = ui.pixels(200),
			color = color.hex(0x121211),
			padding = {10, 10, 10, 10},
			gap = 12,
		},
		ui.column(
			ui.Style {
				main_align = .Start,
				width_mode = .Grow,
				height_mode = .Grow,
				color = color.hex(0x262624),
				padding = {top = 10, left = 20},
			}, // header
			ui.label(fps_display, {height_mode = .Hug, color = {0, 0, 0, 0}}),
		),
	)
}
