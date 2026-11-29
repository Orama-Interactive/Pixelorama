class_name Canvas
extends Node2D

const CURSOR_SPEED_RATE := 6.0

var current_pixel := Vector2.ZERO
var sprite_changed_this_frame := false  ## For optimization purposes
var update_all_layers := false
## For optimization purposes. A kind of override to force include a layer during canvas update.
## Used in Undo/Redo for FX and visibility changes
var mandatory_update_layers := PackedInt32Array()
var project_changed := false
var move_preview_location := Vector2i.ZERO
var layer_texture_array := Texture2DArray.new()
var layer_metadata_image := Image.new()
var layer_metadata_texture := ImageTexture.new()

@onready var currently_visible_frame := $CurrentlyVisibleFrame as SubViewport
@onready var current_frame_drawer := $CurrentlyVisibleFrame/CurrentFrameDrawer as Node2D
@onready var tile_mode := $TileMode as Node2D
@onready var color_index := $ColorIndex as Node2D
@onready var selection := $Selection as SelectionNode
@onready var onion_past := $OnionPast as Node2D
@onready var onion_future := $OnionFuture as Node2D
@onready var crop_rect := $CropRect as CropRect
@onready var indicators := $Indicators as Node2D
@onready var previews := $Previews as Node2D
@onready var previews_sprite := $PreviewsSprite as Sprite2D
@onready var mouse_guide_container := $MouseGuideContainer as Node2D
@onready var gizmos_3d := $Gizmos3D as Node2D
@onready var measurements := $Measurements as Node2D
@onready var reference_image_container := $ReferenceImages as Node2D
@onready var tilemap_property_drawing := $TilemapPropertyDrawing as Node2D


func _ready() -> void:
	material.set_shader_parameter("layers", layer_texture_array)
	material.set_shader_parameter("metadata", layer_metadata_texture)
	Global.project_created.connect(camera_zoom)
	Global.project_about_to_switch.connect(_on_project_about_to_switch)
	Global.project_switched.connect(_on_project_switched)
	Global.cel_switched.connect(queue_redraw_all_layers)
	TouchGestures.multi_tap.connect(_on_multi_tap)
	onion_past.type = onion_past.PAST
	onion_past.blue_red_color = Global.onion_skinning_past_color
	onion_future.type = onion_future.FUTURE
	onion_future.blue_red_color = Global.onion_skinning_future_color
	await get_tree().process_frame
	camera_zoom()


func _draw() -> void:
	var project := Global.current_project
	var position_tmp := position
	var scale_tmp := scale
	if Global.mirror_view:
		position_tmp.x = position_tmp.x + project.size.x
		scale_tmp.x = -1
	draw_set_transform(position_tmp, rotation, scale_tmp)
	# Placeholder so we can have a material here
	var image_to_draw := project.empty_image_texture
	draw_texture(image_to_draw, Vector2.ZERO)
	draw_layers(project_changed)
	project_changed = false
	if Global.onion_skinning:
		refresh_onion()
	currently_visible_frame.size = project.size
	current_frame_drawer.queue_redraw()
	tile_mode.queue_redraw()
	draw_set_transform(position, rotation, scale)
	color_index.queue_redraw()


func _input(event: InputEvent) -> void:
	# Move the cursor with the keyboard (numpad keys by default)
	var mouse_movement := Input.get_vector(
		&"move_mouse_left", &"move_mouse_right", &"move_mouse_up", &"move_mouse_down"
	)
	# Don't process anything below if the input isn't a mouse event, a tool activation shortcut,
	# or the numpad keys that move the cursor.
	# This decreases CPU/GPU usage slightly.
	if event is not InputEventMouseMotion and event is not InputEventGesture:
		if (
			mouse_movement == Vector2.ZERO
			and not (
				event.is_action(&"activate_left_tool") or event.is_action(&"activate_right_tool")
			)
		):
			return
	if mouse_movement != Vector2.ZERO:
		var tmp_position := get_viewport().get_mouse_position()
		tmp_position += mouse_movement * CURSOR_SPEED_RATE
		get_viewport().warp_mouse(tmp_position)
	current_pixel = get_local_mouse_position()

	sprite_changed_this_frame = false
	Tools.handle_draw(Vector2i(current_pixel.floor()), event)

	if sprite_changed_this_frame:
		queue_redraw()
		update_selected_cels_textures()


func queue_redraw_all_layers() -> void:
	project_changed = true
	var project := Global.current_project
	var current_cel := project.get_current_cel()
	if current_cel is Cel3D:
		var layer_3d := project.layers[project.current_layer] as Layer3D
		layer_3d.animation_player.speed_scale = project.fps
		layer_3d.animation.length = project.frames.size()
		layer_3d.animation_player.seek(project.current_frame, true)
		current_cel.update_texture()
	else:
		queue_redraw()


func camera_zoom(project := Global.current_project) -> void:
	await get_tree().process_frame
	for camera: CanvasCamera in get_tree().get_nodes_in_group("CanvasCameras"):
		camera.fit_to_frame(project.size)
	Global.transparent_checker.update_rect()


static func get_canvas_cel_image(cel: BaseCel, layer: BaseLayer, image: Image) -> void:
	var project := layer.project
	if layer.is_blender():
		var frame := project.frames[project.current_frame]
		var blended: Image = layer.blend_children(frame, false, Global.display_layer_effects)
		image.copy_from(blended)
	else:
		if Global.display_layer_effects:
			var animate_params := layer.index != project.current_layer
			image.copy_from(layer.display_effects(cel, animate_params))
			if layer.use_cel_image_for_effects:
				image.copy_from(project.crop_image_to_project_size(image, cel.offset))
		else:
			image.copy_from(project.crop_image_to_project_size(cel.get_image(), cel.offset))


func update_texture(
	layer_i: int, frame_i := -1, project := Global.current_project, undo := false
) -> void:
	if frame_i == -1:
		frame_i = project.current_frame

	if frame_i < project.frames.size() and layer_i < project.layers.size():
		var current_cel := project.frames[frame_i].cels[layer_i]
		current_cel.update_texture(undo)
		# Needed so that changes happening to the non-selected layer(s) are also visible
		# e.g. when undoing/redoing, when applying image effects to the entire frame, etc
		if frame_i != project.current_frame:
			# Don't update if the cel is on a different frame (can happen with undo/redo)
			return
		var layer := project.layers[layer_i].get_blender_ancestor()
		var cel_image := Image.new()
		get_canvas_cel_image(current_cel, layer, cel_image)
		var l_tx_size := Vector2i(layer_texture_array.get_width(), layer_texture_array.get_height())
		if cel_image.get_size() == l_tx_size:
			layer_texture_array.update_layer(cel_image, project.ordered_layers.find(layer.index))


func update_selected_cels_textures(project := Global.current_project) -> void:
	for cel_index in project.selected_cels:
		var frame_index: int = cel_index[0]
		var layer_index: int = cel_index[1]
		if frame_index < project.frames.size() and layer_index < project.layers.size():
			var current_cel := project.frames[frame_index].cels[layer_index]
			current_cel.update_texture()


func draw_layers(force_recreate := false) -> void:
	var project := Global.current_project
	var recreate_texture_array := (
		layer_texture_array.get_layers() != project.layers.size()
		or layer_texture_array.get_width() != project.size.x
		or layer_texture_array.get_height() != project.size.y
		or force_recreate
	)
	if recreate_texture_array:
		var textures: Array[Image] = []
		textures.resize(project.layers.size())
		# Nx4 texture, where N is the number of layers and the first row are the blend modes,
		# the second are the opacities, the third are the clipping mask booleans.
		layer_metadata_image = Image.create(project.layers.size(), 4, false, Image.FORMAT_R8)
		# Draw current frame layers
		for i in project.layers.size():
			var layer := project.layers[i]
			var ordered_index := project.ordered_layers.find(layer.index)
			var cel_image := Image.new()
			_update_texture_array_layer(project, layer, cel_image, false)
			textures[ordered_index] = cel_image

		layer_texture_array.create_from_images(textures)
		layer_metadata_texture.set_image(layer_metadata_image)
	else:  # Update the TextureArray
		if layer_texture_array.get_layers() > 0:
			for i in project.layers.size():
				var layer := project.layers[i]
				if not update_all_layers:
					var test_array := [project.current_frame, i]
					if not test_array in project.selected_cels:
						var include := false
						# Some layers are required for mandatory update because they are part of
						# an undo/redo action that is being performed right now. The may not be
						# currently selected but still require an update
						if i in mandatory_update_layers:
							include = true
						else:
							var parents := layer.get_ancestors()
							# Even if the layer itself is not changed, if it is part of a group layer
							# with passthrough mode, it will still need an update if it's group cel is
							# selected.
							for parent in parents:
								if parent.blend_mode == BaseLayer.BlendModes.PASS_THROUGH:
									var test_array_parent := [project.current_frame, parent.index]
									if test_array_parent in project.selected_cels:
										include = true
						if not include:
							continue
				var cel_image := Image.new()
				_update_texture_array_layer(project, layer, cel_image, true)
				var parent_layer := layer.get_blender_ancestor()
				if layer != parent_layer:
					# True when the layer has parents. In that case, update its top-most parent.
					_update_texture_array_layer(project, parent_layer, Image.new(), true)
			layer_metadata_texture.update(layer_metadata_image)

	mandatory_update_layers = []
	update_all_layers = false


func _update_texture_array_layer(
	project: Project, layer: BaseLayer, cel_image: Image, update_layer: bool
) -> void:
	var ordered_index := project.ordered_layers.find(layer.index)
	var cel := project.frames[project.current_frame].cels[layer.index]
	var include := true
	get_canvas_cel_image(cel, layer, cel_image)
	if layer.is_blended_by_ancestor():
		include = false
	if update_layer:
		layer_texture_array.update_layer(cel_image, ordered_index)
	DrawingAlgos.set_layer_metadata_image(
		layer, cel, layer_metadata_image, ordered_index, include, false
	)


func refresh_onion() -> void:
	onion_past.queue_redraw()
	onion_future.queue_redraw()


func _on_project_about_to_switch() -> void:
	var project := Global.current_project
	if project.resized.is_connected(camera_zoom):
		project.resized.disconnect(camera_zoom)


func _on_project_switched() -> void:
	var project := Global.current_project
	if not project.resized.is_connected(camera_zoom):
		project.resized.connect(camera_zoom.bind(project))


func _on_multi_tap(fingers: int, event_pos: Vector2):
	if not get_viewport_rect().has_point(event_pos):
		return
	if fingers == 2 and Global.undo_with_tap:
		Global.current_project.commit_undo()
	elif fingers == 3 and Global.redo_with_tap:
		Global.current_project.commit_redo()
	elif fingers == 4 and Global.zen_with_tap:
		Global.zen_mode_toggled.emit()
