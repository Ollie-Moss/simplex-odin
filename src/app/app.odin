package app

import "simplex:assets"
import "simplex:color"
import "simplex:ecs"
import "simplex:graphics"
import "simplex:perf"
import "simplex:view"

App_Ctx :: struct #all_or_none {
	window:      ^view.Window,
	asset_reg:   ^assets.Asset_Registry,
	ecs_reg:     ^ecs.Registry,
	input_state: ^view.Input_State,
	time_info:   perf.Time_Info,
	fixed_step:  perf.Fixed_Step,
}

@(require_results)
init :: proc(window_opts: view.Window_Options) -> App_Ctx {
	view.init()
	window := view.create_window(window_opts)

	asset_reg := assets.make_registry()
	ecs_reg := ecs.make_registry()

	graphics.init()
	graphics.load_defaults(asset_reg)

	view.init_input(window)

	time_info := perf.make_time_info()
	fixed_step := perf.make_fixed_step(60)

	ctx := App_Ctx {
		window      = window,
		asset_reg   = asset_reg,
		ecs_reg     = ecs_reg,
		time_info   = time_info,
		fixed_step  = fixed_step,
		input_state = nil,
	}

	return ctx
}

stop :: proc(ctx: ^App_Ctx) {
	ecs.destroy_registry(ctx.ecs_reg)
	assets.destroy_registry(ctx.asset_reg)
	view.close_window(ctx.window)
}

begin_frame :: proc(ctx: ^App_Ctx) {
	perf.tick_time(&ctx.time_info)
	perf.accumulate(&ctx.fixed_step, ctx.time_info.delta_time)

	ctx.input_state = view.poll_events(ctx.window)
	graphics.clear_color(color.hex(0x2C2B2E))
}

end_frame :: proc(ctx: ^App_Ctx) {
	view.swap_buffers(ctx.window)
	free_all(context.temp_allocator)
}
