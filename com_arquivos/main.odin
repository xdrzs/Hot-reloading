package main

import "core:fmt"
import "core:encoding/json"
import "core:os"
import "core:log"

import  rl "vendor:raylib"

Json_Data :: map[string][]cstring

main :: proc() {
	context.logger = log.create_console_logger()

	data, ok := os.read_entire_file_from_filename("dados.json", context.temp_allocator)
	assert(ok)

	json_data: Json_Data

	err := json.unmarshal(data, &json_data, allocator=context.temp_allocator)
	assert(err == nil)
	fmt.println(json_data)

	hot_reloading: Hot_Reloading
	hot_reloading_init(&hot_reloading)
	hot_reloading_track_data(&hot_reloading, &json_data, "dados.json")
	rl.InitWindow(400, 400, "Hot Reloading com arquivo")
	rl.SetTargetFPS(60)
	for !rl.WindowShouldClose() { // while ...
		hot_reloading_check(&hot_reloading)

		rl.BeginDrawing(); {
			rl.ClearBackground(rl.BLACK)
			ycurr: i32 = 20
			for nome in json_data["nomes"] {
				font_size :: 32
				rl.DrawText(nome, 50, ycurr, font_size, rl.GREEN)
				ycurr += font_size + 10
			}
		}; rl.EndDrawing()
	}
}

Hot_Reloading :: struct {
	data_to_track: [dynamic]^Json_Data,
	times_tracked: [dynamic]os.File_Time,
	filepaths_tracked: [dynamic]string,
}
hot_reloading_init :: proc(hot_reloading: ^Hot_Reloading) {
	hot_reloading.data_to_track     = make_dynamic_array([dynamic]^Json_Data)
	hot_reloading.times_tracked     = make_dynamic_array([dynamic]os.File_Time)
	hot_reloading.filepaths_tracked = make_dynamic_array([dynamic]string)
}

hot_reloading_track_data :: proc(hot_reloading: ^Hot_Reloading, json_data: ^Json_Data, filepath: string) {
	append(&hot_reloading.data_to_track, json_data)

	file_time, err := os.last_write_time_by_name(filepath)
	assert(err == nil, fmt.tprintfln("path: %v; err: %v", filepath, err))
	append(&hot_reloading.times_tracked, file_time)

	append(&hot_reloading.filepaths_tracked, filepath)
}

hot_reloading_check :: proc(hot_reloading: ^Hot_Reloading) {
	for &json_data, index in hot_reloading.data_to_track {
		filepath := hot_reloading.filepaths_tracked[index]
		file_time, err := os.last_write_time_by_name(filepath)
		for err == .ENOENT {
			file_time, err = os.last_write_time_by_name(filepath)
		}
		assert(err == nil, fmt.tprintfln("path: %v; err: %v", filepath, err))
		stored_file_time := &hot_reloading.times_tracked[index]

		reload: bool
		if file_time > stored_file_time^ {
			stored_file_time^ =file_time 
			reload = true
			log.debug("Chegou dados novos :)))))", filepath)
		}

		if reload {
			// Pode inicializar processar filtrar ou seja lá o que você quiser esse é um país livre!!!!!
			data, ok := os.read_entire_file_from_filename(filepath, context.temp_allocator)
			assert(ok)

			err := json.unmarshal(data, json_data, allocator=context.temp_allocator)
			if err != nil {
				log.errorf("Slá deu merda dog: %v", err)
			}
		}

	}
}

