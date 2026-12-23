@tool
extends EditorPlugin

func _enter_tree() -> void:
	if "--bb-play" in OS.get_cmdline_user_args():
		_play.call_deferred()

func _play() -> void:
	var fs := EditorInterface.get_resource_filesystem()
	while fs.is_scanning() or EditorInterface.get_edited_scene_root() == null:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	if not EditorInterface.is_playing_scene():
		print("Backstreet Band: Play")
		EditorInterface.play_main_scene()
