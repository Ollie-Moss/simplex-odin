package perf

Fixed_Step :: struct {
	step:        f64,
	accumulator: f64,
	max_accum:   f64,
}

make_fixed_step :: proc(hz: int, max_accum: f64 = 0.25) -> Fixed_Step {
	return {step = 1.0 / f64(hz), max_accum = max_accum}
}

accumulate :: proc(fs: ^Fixed_Step, dt: f64) {
	fs.accumulator = min(fs.accumulator + dt, fs.max_accum)
}

// Usage in main loop:
// ```
// phys_step := make_fixed_step(60)
// for tick(&phys_step) {
//     simulate(&world)
// }
// ```
tick_step :: proc(fs: ^Fixed_Step) -> bool {
	if fs.accumulator < fs.step do return false
	fs.accumulator -= fs.step
	return true
}
