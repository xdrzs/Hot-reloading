package biblioteca

import "core:fmt"

Monster :: struct {
	hp: int,
}

Memory :: struct {
	monsters: [2]Monster,
}
memory: ^Memory = new(Memory)

@export
apply_damage :: proc(damage: int) {
	actual_damage := calculate_damage(damage)
	memory.monsters[0].hp -= actual_damage
	fmt.println("memory.monsters[0].hp:", memory.monsters[0].hp)
}

@export
calculate_damage :: proc "c" (damage: int) -> int {
	return damage
}

@export
get_memory :: proc() -> rawptr {
	return memory
}

@(export)
set_memory :: proc(memory_ptr: rawptr) {
	memory = cast(^Memory)memory_ptr
}
