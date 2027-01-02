package vmath

ivec2 :: [2]i32
ivec3 :: [3]i32
ivec4 :: [4]i32

uvec2 :: [2]u32
uvec3 :: [3]u32
uvec4 :: [4]u32

u16vec2 :: [2]u16
u16vec3 :: [3]u16
u16vec4 :: [4]u16

vec2 :: [2]f32
vec3 :: [3]f32
vec4 :: [4]f32

Transform :: struct {
	position: vec3,
	size:     vec3,
}

dot :: proc {
	dot_vec2,
}

dot_vec2 :: proc(v1: vec2, v2: vec2) -> f32 {
	return v1.x * v2.x + v2.y * v2.y
}
