class_name RoomGraph
extends RefCounted
## Граф комнат этажа: критический путь + петли. Детерминированный по seed.

class Edge extends RefCounted:
	var from_room: int = -1
	var to_room: int = -1

class RoomNode extends RefCounted:
	var template: RoomTemplate
	var index: int = -1
	var edges: Array[Edge] = []

var nodes: Array[RoomNode] = []
var edges: Array[Edge] = []

static func generate(templates: Array[RoomTemplate], seed_value: int, min_rooms: int = 4, max_rooms: int = 6) -> RoomGraph:
	var graph := RoomGraph.new()
	if templates.is_empty():
		return graph
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var count := rng.randi_range(min_rooms, max_rooms)
	for i in count:
		var node := RoomNode.new()
		node.template = templates[rng.randi() % templates.size()]
		node.index = i
		graph.nodes.append(node)
	for i in range(1, graph.nodes.size()):
		graph._add_edge(i - 1, i)
	var loops := rng.randi_range(0, 2)
	for _i in loops:
		if graph.nodes.size() < 4:
			break
		var from := rng.randi_range(0, graph.nodes.size() - 3)
		var to := rng.randi_range(from + 2, graph.nodes.size() - 1)
		graph._add_edge(from, to)
	return graph

func _add_edge(from: int, to: int) -> void:
	var e := Edge.new()
	e.from_room = from
	e.to_room = to
	edges.append(e)
	nodes[from].edges.append(e)
	nodes[to].edges.append(e)

func options_from(index: int) -> Array[int]:
	var out: Array[int] = []
	for e in edges:
		if e.from_room == index and not out.has(e.to_room):
			out.append(e.to_room)
	out.sort()
	return out

static func hash_graph(graph: RoomGraph) -> int:
	var h := hash(graph.nodes.size())
	for n in graph.nodes:
		h = hash(h ^ hash(n.template.id))
		h = hash(h ^ n.index)
	for e in graph.edges:
		h = hash(h ^ (e.from_room * 131 + e.to_room))
	return h
