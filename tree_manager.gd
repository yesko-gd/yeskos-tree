extends Node

signal swapped(to: RootChild)

var current_child: RootChild

@onready var root: Window = get_tree().root

# override

func _ready() -> void:
	current_child = root.get_child(root.get_child_count() - 1)
	setup_current_child()

# other

func swap(to: PackedScene) -> void:
	var swap_deferred := func() -> void:
		var scene_tree: SceneTree = get_tree()

		current_child.queue_free()

		var err: Error = scene_tree.change_scene_to_packed(to)
		if err != Error.OK:
			push_error("Failed to instantiate packed scene from '%s' (Error %d: '%s')" % [to.resource_path, err, error_string(err)])
			return

		await scene_tree.scene_changed

		var to_node: Node = scene_tree.current_scene
		if not to_node is RootChild:
			push_error("Parameter 'to' has to instantiate to type 'RootChild'")
			return
		var to_root_child := to_node as RootChild
		current_child = to_root_child

		setup_current_child()

		swapped.emit(to_root_child)

	swap_deferred.call_deferred()


func swap_to_node(node: RootChild) -> void:
	var swap_deferred := func() -> void:
		current_child.queue_free()
		$/root.add_child(node)
		current_child = node

		setup_current_child()

		swapped.emit(node)

	swap_deferred.call_deferred()


func setup_current_child() -> void:
	if not current_child:
		return
	(func() -> void:
		if current_child.get_parent() != root:
			return
		root.move_child(current_child, 0)
	).call_deferred()

	current_child.show_behind_parent = true

	current_child.setup_root()
