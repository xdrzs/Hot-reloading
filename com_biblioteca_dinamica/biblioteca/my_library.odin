package biblioteca

@export
calculate_damage :: proc "c" (damage: int) -> int {
	return clamp(0, (damage+2)*2, 100)
}
