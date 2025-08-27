package main

import "core:fmt"
import "core:os"
import "core:dynlib"

import rl "vendor:raylib"

My_Library :: struct {
	calculate_damage: proc(damage: int) -> int,
	apply_damage    : proc(damage: int),
	get_memory      : proc() -> rawptr,
	set_memory      : proc(memory_ptr: rawptr),
	__handle: dynlib.Library,
}

when ODIN_OS == .Windows {
	OS_SUFFIX :: "dll"
}
else when ODIN_OS == .Darwin {
	OS_SUFFIX :: "dylib"
}
else when ODIN_OS == .Unix {
	OS_SUFFIX :: "so"
}
else {
	#assert(false, "Que porra de plataforma tu tá usando dog?")
}

main :: proc() {
	rl.InitWindow(400, 400, "Hot Reloading com biblioteca dinâmica")
	rl.SetTargetFPS(60)

	my_library: My_Library
	filename := "./biblioteca/my_library."+OS_SUFFIX
	count, ok := dynlib.initialize_symbols(&my_library, filename)
	assert(ok, fmt.tprintfln("Deu esse erro aqui: `%v` tentando inicializar os símbolos dessa lib: `%v`", dynlib.last_error(), filename))
	last_library_modification_time, err := os.last_write_time_by_name(filename)
	assert(err == os.ERROR_NONE)

	for !rl.WindowShouldClose() {
		clicked: bool
		button := rl.Rectangle{
			100, 100,
			110, 50 ,
		}
		mouse := rl.GetMousePosition()
		if rl.IsMouseButtonPressed(.LEFT) {
			if mouse.x >= button.x && mouse.x <= button.x+button.width &&
			   mouse.y >= button.y && mouse.y <= button.y+button.height {
				   // damage := my_library.calculate_damage(1)
				   my_library.apply_damage(1)
				   clicked = true
			   }
		}

		rl.BeginDrawing(); {
			rl.ClearBackground(rl.BLACK)

			if clicked do rl.DrawRectangleRec(button, rl.RED)
			else       do rl.DrawRectangleRec(button, rl.RED-{55,0,0,0})
			PADDING :: 5
			rl.DrawText("Damage", auto_cast button.x+PADDING, auto_cast button.y+PADDING, 28, rl.BLACK)

		}; rl.EndDrawing()

		// Faz mais sentido colocar isso no final do loop porque daí você carrega a versão nova da lib pra usar tudo
		// dela no próximo frame.
		current_library_modification_time, err := os.last_write_time_by_name(filename)
		// Aqui não tem um assert pro erro porque eu não quero crashar o programa caso sei lá, eu delete o arquivo
		// da lib sem querer ou se o sistema operacional tiver fazendo alguma operação no arquivo e, por isso,
		// eu não conseguir ler o tempo dele
		if err == os.ERROR_NONE && last_library_modification_time != current_library_modification_time {
			new_library: My_Library
			count, ok := dynlib.initialize_symbols(&new_library, filename)
			assert(ok, fmt.tprintfln("Deu esse erro aqui: `%v` tentando inicializar os símbolos dessa lib: `%v`", dynlib.last_error(), filename))
			last_library_modification_time = current_library_modification_time
			memory := my_library.get_memory()
			my_library = new_library
			my_library.set_memory(memory)
			fmt.println("RELOADED")

		}
	}
}
