extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	await process_frame
	print("ARGS ",OS.get_cmdline_args()," roots ",root.get_children()," scene ",current_scene)
	if current_scene == null:
		var err=change_scene_to_file("res://escenas/prototipos/a4_m5/valle.tscn")
		print("change ",err)
		await scene_changed
	print("LOADED ",current_scene," ",Time.get_ticks_msec())
	await RenderingServer.frame_post_draw
	print("DRAW ",Time.get_ticks_msec()," ",root.size," ", root.get_texture().get_size()," ",root.msaa_3d)
	await create_timer(2).timeout
	quit()
