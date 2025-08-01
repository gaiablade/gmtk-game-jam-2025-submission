class_name LoopingMusicPlayer
extends AudioStreamPlayer

func _on_finished() -> void:
	self.stream_paused = false
	self.play()
