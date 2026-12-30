extends AudioStreamPlayer
## Música de fondo de las escenas de nivel.
## Asignar el AudioStream en el inspector del nodo "MusicaFondo".
## El script fuerza el bucle en tiempo de ejecución (OGG/MP3/WAV).

func _ready() -> void:
	if stream == null:
		push_warning("MusicaFondo: no hay AudioStream asignado en %s" % get_path())
		return

	_forzar_bucle()

	# Solo suena en el viewport principal. Evita duplicados cuando
	# versus.gd / control.gd instancian la escena dentro de SubViewports.
	if get_viewport() != get_tree().root:
		return

	play()

func _forzar_bucle() -> void:
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	elif stream is AudioStreamMP3:
		stream.loop = true
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		if stream.loop_end <= 0 and stream.data.size() > 0:
			# 16 bits por muestra (formato estándar de importación)
			stream.loop_end = stream.data.size() / 2
