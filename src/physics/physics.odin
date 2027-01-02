package physics

import "simplex:app"
import "simplex:ecs"
import "simplex:vmath"

GRAVITY :: vmath.vec2{0, -1200}

Rigid_Body_2D :: struct {
	velocity: vmath.vec2,
	forces:   [dynamic]vmath.vec2,
	mass:     f32,
	gravity:  bool,
}

Box_Collider_2D :: struct {
	size:   vmath.vec2,
	offset: vmath.vec2,
}

inverse_mass :: proc(rb: ^Rigid_Body_2D) -> f32 {
	return 1.0 / rb.mass
}

// integration - integrate forces, vel, etc
// -- collision
// broad phase - find potential pairs
// narrow phase - check pairs (aabb)
// resolution - resolve collisions

// The plan:
// # Broad phase
// Take in a list of entity ids and aabb's and produce pairs that are
// likely to be colliding. To start aabb overlap test every entity against every other entity.

// # Narrow Phase:
// https://code.tutsplus.com/how-to-create-a-custom-2d-physics-engine-the-basics-and-impulse-resolution--gamedev-6331t
// Check that broadphase pairs are actually intersecting (in this case they will all be as we are only working with axis aligned rects)
// Use this article to calculate the penetration depth and collision normals for actual colliding objects
// - I think this is where we calc it, if not it just goes into the collision resolution

// # Resolution:
// Apply impulses to separate intersecting objects and pray it all works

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

	if (rb.gravity) {
		acceleration += GRAVITY
	}

	rb.velocity += acceleration * f32(ctx.fixed_step.step)

	position_delta := rb.velocity * f32(ctx.fixed_step.step)
	transform.position += vmath.vec3{position_delta.x, position_delta.y, 0}
}
