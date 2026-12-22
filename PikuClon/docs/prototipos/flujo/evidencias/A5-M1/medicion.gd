extends SceneTree

var prefix: String
var scene: Node
var player: CharacterBody2D
var landscape: Node
var camera: Camera2D
var data: Array[String] = []
var events: Array[Dictionary] = []
var segment := ""
var previous := 0
var first_draw := 0
var requested: Vector2i
var uncapped: bool

func _initialize():
	var args := OS.get_cmdline_user_args()
	prefix = args[0]
	requested = Vector2i(int(args[1]), int(args[2]))
	uncapped = args[3] == "unlimited"
	var file := FileAccess.open(prefix + "-pid.txt", FileAccess.WRITE)
	file.store_line(str(OS.get_process_id()))
	file.close()
	RenderingServer.frame_post_draw.connect(record_frame)
	call_deferred("run")

func record_frame():
	var now := Time.get_ticks_usec()
	if first_draw == 0:
		first_draw = now
		print("FIRST_DRAW_US ", first_draw)
	if not segment.is_empty() and previous > 0:
		data.append("%s,%d,%d" % [segment, now, now - previous])
	previous = now

func mark(label: String):
	var entry := {"event":label, "us":Time.get_ticks_usec(), "position":str(player.position), "floor":player.is_on_floor(), "night":landscape.efectos.noche, "lamp":landscape.piku.lampara.visible, "torch":landscape.piku.antorcha.visible, "lift":scene.viaje42, "flight":scene.vuelo43, "room":scene.sala44, "static_bytes":Performance.get_monitor(Performance.MEMORY_STATIC), "static_peak_bytes":Performance.get_monitor(Performance.MEMORY_STATIC_MAX), "vsync":DisplayServer.window_get_vsync_mode(), "fps_limit":Engine.max_fps, "size":str(root.size), "texture":str(root.get_texture().get_size()), "camera":str(camera.get_screen_center_position()), "cab":scene.cota_cabina_r2, "opened":scene.abierto43, "light_energy":landscape.luz_mano_m36.light_energy, "frozen":player._cd_hielo, "guard":player.escudo_activo, "focused":root.has_focus()}
	events.append(entry)
	print(JSON.stringify(entry))

func wait_seconds(seconds: float):
	var end := Time.get_ticks_usec() + int(seconds * 1000000.0)
	while Time.get_ticks_usec() < end:
		await process_frame

func tap(action: String):
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)

func prepare_position(pos: Vector2):
	player.velocity = Vector2.ZERO
	player.position = pos
	camera.call("cambiar_espacio", scene.sala44 >= 0)
	await wait_seconds(1.5)

func begin(label: String):
	mark(label + ":start")
	previous = 0
	segment = label

func finish():
	var label := segment
	segment = ""
	mark(label + ":end")

func walk(label: String, direction: String, duration: float):
	begin(label)
	Input.action_press(direction)
	await wait_seconds(duration)
	Input.action_release(direction)
	finish()

func run():
	await process_frame
	root.mode = Window.MODE_WINDOWED
	root.borderless = true
	root.size = requested
	root.position = (DisplayServer.screen_get_size() - requested) / 2
	root.grab_focus()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if uncapped else DisplayServer.VSYNC_ENABLED)
	Engine.max_fps = 0 if uncapped else 60
	scene = current_scene
	player = scene.get_node("Jugador")
	landscape = scene.get_node("Pradera")
	camera = player.get_node("Camera2D")
	await RenderingServer.frame_post_draw
	var meta := {"pid":OS.get_process_id(), "first_draw_us":first_draw, "engine":Engine.get_version_info(), "debug":OS.is_debug_build(), "display":DisplayServer.get_name(), "renderer":RenderingServer.get_current_rendering_method(), "device":RenderingServer.get_video_adapter_name(), "screen":str(DisplayServer.screen_get_size()), "refresh":DisplayServer.screen_get_refresh_rate(), "window":str(root.size), "window_mode":root.mode, "borderless":root.borderless, "focused":root.has_focus(), "viewport":str(root.get_visible_rect()), "texture":str(root.get_texture().get_size()), "scale":root.content_scale_factor, "content_scale_size":str(root.content_scale_size), "msaa_3d":root.msaa_3d, "scaling_3d":root.scaling_3d_scale, "vsync":DisplayServer.window_get_vsync_mode(), "max_fps":Engine.max_fps, "physics_ticks":Engine.physics_ticks_per_second, "scene":scene.scene_file_path}
	print("META ",JSON.stringify(meta))
	var file := FileAccess.open(prefix + "-metadata.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(meta,"  "))
	file.close()
	mark("first_draw")
	await wait_seconds(3.0)
	await wait_seconds(2.0)
	await walk("01_obrador_ribera", "mover_derecha", 3.0)
	await prepare_position(Vector2(815, landscape.alta(815) - 48))
	await walk("01b_puente", "mover_derecha", 3.0)
	if uncapped:
		await prepare_position(Vector2(6070, 265))
		begin("02_lago_noria")
		await wait_seconds(5.0)
		finish()
		await prepare_position(Vector2(11780, -875))
		begin("07_observatorio")
		await wait_seconds(5.0)
		finish()
	else:
		await prepare_position(Vector2(5760, 258))
		begin("02_lago_noria")
		Input.action_press("mover_derecha")
		await wait_seconds(0.65)
		await tap("patada")
		await wait_seconds(3.35)
		Input.action_release("mover_derecha")
		finish()
		await prepare_position(Vector2(landscape.eje_lago42, 260))
		begin("03_montacargas_noche")
		landscape.efectos.nocturno = true
		await tap("alternar_luz")
		await wait_seconds(0.7)
		await tap("interactuar")
		await wait_seconds(4.0)
		finish()
		await prepare_position(Vector2(4750, 1560))
		begin("04_taller_enemigos_noche")
		Input.action_press("mover_izquierda")
		await wait_seconds(1.0)
		await tap("hielo")
		await tap("talisman")
		await wait_seconds(0.5)
		await tap("patada")
		await wait_seconds(2.5)
		Input.action_release("mover_izquierda")
		finish()
		await prepare_position(Vector2(6880, 260))
		scene.accesos44[0] = true
		await tap("interactuar")
		if scene.sala44 != 0:
			scene.call("_paso44", 0)
		await wait_seconds(1.5)
		begin("05_sala_oculta_noche")
		Input.action_press("mover_derecha")
		await wait_seconds(1.3)
		await tap("saltar")
		await wait_seconds(1.5)
		await tap("saltar")
		await wait_seconds(1.2)
		Input.action_release("mover_derecha")
		finish()
		scene.call("_paso44", 0)
		landscape.efectos.nocturno = false
		await prepare_position(Vector2(8060, 476))
		begin("06_geiseres")
		for i in 3:
			await tap("interactuar")
			await wait_seconds(1.8)
		finish()
		await prepare_position(Vector2(11610, -875))
		scene.hablado_m41 = true
		scene.hallazgos42[0] = true
		scene.hallazgos42[1] = true
		begin("07_observatorio")
		Input.action_press("mover_derecha")
		await wait_seconds(0.25)
		Input.action_release("mover_derecha")
		await tap("interactuar")
		await tap("talisman")
		await wait_seconds(3.0)
		finish()
	file = FileAccess.open(prefix + "-frames.csv", FileAccess.WRITE)
	file.store_line("segment,timestamp_us,interval_us")
	file.store_string("\n".join(data) + "\n")
	file.close()
	file = FileAccess.open(prefix + "-events.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(events,"  "))
	file.close()
	# Readback outside measured intervals and memory scope.
	print("CAPTURE_START ", Time.get_ticks_usec())
	var img := root.get_texture().get_image()
	print("IMAGE_SIZE ", img.get_size())
	img.save_png(prefix + "-frame.png")
	quit()


