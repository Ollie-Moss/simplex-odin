package perf

import "core:time"

Time_Info :: struct {
	delta_time:          f64,
	fps:                 f64,
	last_frame_start:    time.Time,
	accumulated_time:    f64,
	frame_count:         i32,
	fps_update_interval: i32,
}

make_time_info :: proc() -> Time_Info {
	return Time_Info{last_frame_start = time.now(), fps_update_interval = 1 / 25}
}

tick_time :: proc(time_info: ^Time_Info) {
	frame_start := time.now()
	delta := time.duration_seconds(time.diff(time_info.last_frame_start, frame_start))
	time_info.delta_time = delta
	time_info.last_frame_start = time.now()

	time_info.accumulated_time += delta
	time_info.frame_count += 1

	if time_info.accumulated_time > f64(time_info.fps_update_interval) {
		time_info.fps = f64(time_info.frame_count) / time_info.accumulated_time

		time_info.accumulated_time = 0
		time_info.frame_count = 0
	}
}
