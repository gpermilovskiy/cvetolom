extends GutTest
## Математика директора волн (M2.1): бюджет, разбиение, состав, детерминизм.

func test_total_budget_floor1() -> void:
	assert_eq(SpawnDirector.total_budget(1), 11)

func test_total_budget_floor3() -> void:
	assert_eq(SpawnDirector.total_budget(3), 17)

func test_split_waves_11() -> void:
	assert_eq(SpawnDirector.split_waves(11, 5), [5, 5, 1])

func test_split_waves_exact() -> void:
	assert_eq(SpawnDirector.split_waves(5, 5), [5])

func test_split_waves_zero() -> void:
	assert_eq(SpawnDirector.split_waves(0, 5), [])

func test_compose_wave_sum_equals_budget() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var total := 0
	for c in SpawnDirector.compose_wave(11, rng, 1, 2):
		total += c
	assert_eq(total, 11)

func test_compose_wave_deterministic() -> void:
	var a := RandomNumberGenerator.new()
	a.seed = 42
	var b := RandomNumberGenerator.new()
	b.seed = 42
	assert_eq(SpawnDirector.compose_wave(11, a, 1, 2), SpawnDirector.compose_wave(11, b, 1, 2))

func test_compose_wave_costs_valid() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for c in SpawnDirector.compose_wave(9, rng, 1, 2):
		assert_true(c == 1 or c == 2)