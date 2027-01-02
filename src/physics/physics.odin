package physics

import "simplex:app"
import "simplex:ecs"
import "simplex:vmath"

GRAVITY :: vmath.vec2{0, -1200}


Rigid_Body_2D :: struct {
	velocity: vmath.vec2,
	forces:   [dynamic]vmath.vec2,
	mass:     f32,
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
	drag := -rb.velocity * rb.mass * 4.0
	append(&rb.forces, drag)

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
}
