extends Label

var elapsed_time := 320.0

func _process(delta):
	elapsed_time -= delta

	var minutes = int(elapsed_time / 60)
	var seconds = int(elapsed_time) % 60
	var milliseconds = int((elapsed_time - floor(elapsed_time)) * 100)

	text = "%02d:%02d.%02d" % [
		minutes,
		seconds,
		milliseconds
	]
