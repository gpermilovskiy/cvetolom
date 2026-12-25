extends GutTest
## Граф комнат: детерминизм, направленность рёбер, состав, скейлинг.

func _load_templates() -> Array[RoomTemplate]:
	var out: Array[RoomTemplate] = []
	for file in ["arena_basic.tres", "corridor_narrow.tres", "elite_chamber.tres", "service_hall.tres"]:
		var t := load("res://balance/rooms/" + file) as RoomTemplate
		if t != null:
			out.append(t)
	return out

func test_same_seed_same_hash() -> void:
	var templates := _load_templates()
	var g1 := RoomGraph.generate(templates, 42)
	var g2 := RoomGraph.generate(templates, 42)
	assert_eq(RoomGraph.hash_graph(g1), RoomGraph.hash_graph(g2))

func test_edges_go_forward() -> void:
	var g := RoomGraph.generate(_load_templates(), 7)
	for e in g.edges:
		assert_true(e.to_room > e.from_room)

func test_options_from_are_reachable() -> void:
	var g := RoomGraph.generate(_load_templates(), 11)
	for o in g.options_from(0):
		assert_true(o > 0 and o < g.nodes.size())

func test_nodes_in_range() -> void:
	var g := RoomGraph.generate(_load_templates(), 123)
	assert_true(g.nodes.size() >= 4 and g.nodes.size() <= 6)

func test_room_scaling() -> void:
	var t := _load_templates()[0]
	var r := Room.new()
	r.template = t
	r.floor_index = 1
	var b1 := r.scaled_budget()
	r.floor_index = 3
	var b3 := r.scaled_budget()
	assert_eq(b1, t.enemy_budget_base + t.enemy_budget_per_floor * 0)
	assert_true(b3 > b1)
