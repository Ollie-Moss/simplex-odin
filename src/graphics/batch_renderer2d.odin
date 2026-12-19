package graphics

import "simplex:assets"
import "simplex:graphics"

BatchRenderer2D :: struct {
	batch_mesh: Instanced_Mesh,
	buffer:     [dynamic]Quad_Vertex_2D,
	shader:     Shader_Handle,
}

Batch :: struct {
	texture: Texture_Handle,
	start:   int,
	end:     int,
}

make_renderer_2D :: proc(reg: ^assets.Asset_Registry) -> BatchRenderer2D {
	return BatchRenderer2D {
		shader = get_defaults(reg).sprite_shader,
		batch_mesh = create_instanced_quad_mesh(),
		buffer = make([dynamic]Quad_Vertex_2D),
	}
}

destroy_renderer_2d :: proc(renderer: ^BatchRenderer2D) {
	destroy_instanced_mesh(&renderer.batch_mesh)
	delete(renderer.buffer)
}

render :: proc(
	renderer: ^BatchRenderer2D,
	asset_registry: ^assets.Asset_Registry,
	projection: matrix[4, 4]f32,
) {
	shader := assets.get_asset(asset_registry, Shader, renderer.shader)
	use_shader(shader^)

	proj := projection
	shader_set_mat4(shader^, "projection", &proj)

	buffer := renderer.buffer[:]
	if len(buffer) < 1 {
		return
	}

	// slice.sort_by_cmp(
	// 	buffer,
	// 	proc(a, b: Quad_Vertex_2D) -> slice.Ordering {return (slice.Ordering(
	// 					cast(i32)math.sign(a.position.z - b.position.z),
	// 				))},
	// )

	prev_texture := buffer[0].texture
	batch_start := 0

	for vertex, i in buffer {
		if vertex.texture != prev_texture {
			batch := Batch {
				texture = prev_texture,
				start   = batch_start,
				end     = i,
			}
			draw_batch(renderer, asset_registry, batch, shader^)
			prev_texture = vertex.texture
			batch_start = i
		}
	}

	batch := Batch {
		texture = prev_texture,
		start   = batch_start,
		end     = len(buffer),
	}

	draw_batch(renderer, asset_registry, batch, shader^)
	clear(&renderer.buffer)
}

draw_batch :: proc(
	renderer: ^BatchRenderer2D,
	asset_registry: ^assets.Asset_Registry,
	batch: Batch,
	shader: Shader,
) {
	update_instance_data(&renderer.batch_mesh, renderer.buffer[batch.start:batch.end])
	use_texture := batch.texture != assets.NULL_ASSET
	shader_set_bool(shader, "useTexture", use_texture)

	if use_texture {
		texture := assets.get_asset(asset_registry, Texture, batch.texture)
		bind_texture(texture)
	}
	draw_instanced(&renderer.batch_mesh)
	clear_texture()
}
