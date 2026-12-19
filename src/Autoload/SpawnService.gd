extends Node


func spawn(node: Node, parent: Node = null) -> Node:
	var spawn_parent := _resolve_parent(parent)
	if spawn_parent == null:
		push_error("SpawnService.spawn called without a valid parent or current scene.")
		if is_instance_valid(node) and node.get_parent() == null:
			node.free()
		return node

	spawn_parent.add_child(node)
	GameEvents.emit_node_spawned(node, spawn_parent)
	return node


func spawn_at(node: Node2D, global_spawn_position: Vector2, parent: Node = null) -> Node2D:
	node.global_position = global_spawn_position
	spawn(node, parent)
	node.global_position = global_spawn_position
	return node


func _resolve_parent(parent: Node) -> Node:
	if parent != null:
		return parent

	var tree := get_tree()
	if tree == null:
		return null
	if tree.current_scene != null:
		return tree.current_scene

	for child in tree.root.get_children():
		if child == self:
			continue
		if child is Window:
			continue
		if str(child.name) in ["SaveFile", "Main", "GameEvents", "SpawnService", "DamageService", "RunState"]:
			continue
		return child

	return null
