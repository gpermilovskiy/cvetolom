class_name Sfx
extends Node

var muted: bool = false
var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _idx: int = 0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.seed = 1337
	_streams["shot"] = _wav(_shot_samples())
	_streams["crit"] = _wav(_crit_samples())
	_streams["hit"] = _wav(_hit_samples())
	_streams["reload"] = _wav(_reload_samples())
	_streams["loot"] = _wav(_loot_samples())
	_streams["dry"] = _wav(_dry_samples())
	_streams["hurt"] = _wav(_hurt_samples())
	_streams["scream"] = _wav(_scream_samples())
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

func play(sname: String, volume_db: float = -6.0, pitch: float = 1.0) -> void:
	if muted or not _streams.has(sname):
		return
	var p := _players[_idx % _players.size()]
	_idx += 1
	p.stream = _streams[sname] as AudioStreamWAV
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()

func apply_mute() -> void:
	AudioServer.set_bus_mute(0, muted)

func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	w.data = bytes
	return w

func _shot_samples() -> PackedFloat32Array:
	var n := int(0.14 * 22050.0)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var env := exp(-t * 28.0)
		out[i] = (_rng.randf_range(-1.0, 1.0) * 0.7 + sin(t * TAU * 95.0) * 0.5) * env
	return out

func _crit_samples() -> PackedFloat32Array:
	var n := int(0.16 * 22050.0)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var env := exp(-t * 16.0)
		out[i] = (sin(t * TAU * (600.0 + t * 2400.0)) * 0.5 + _rng.randf_range(-1.0, 1.0) * 0.08) * env
	return out

func _hit_samples() -> PackedFloat32Array:
	var n := int(0.06 * 22050.0)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		out[i] = _rng.randf_range(-1.0, 1.0) * exp(-t * 70.0) * 0.5
	return out

func _reload_samples() -> PackedFloat32Array:
	var n := int(0.22 * 22050.0)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		out[i] = _rng.randf_range(-1.0, 1.0) * exp(-fmod(t, 0.11) * 90.0) * 0.4
	return out

func _loot_samples() -> PackedFloat32Array:
	var n := int(0.30 * 22050.0)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var seg := 0.0 if t < 0.12 else 0.12
		var freq := 520.0 if t < 0.12 else 780.0
		out[i] = sin((t - seg) * TAU * freq) * exp(-(t - seg) * 14.0) * 0.4
	return out

func _dry_samples() -> PackedFloat32Array:
	var n := int(0.05 * 22050.0)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		out[i] = _rng.randf_range(-1.0, 1.0) * exp(-t * 100.0) * 0.35
	return out

func _hurt_samples() -> PackedFloat32Array:
	var n := int(0.18 * 22050.0)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var env := exp(-t * 22.0)
		out[i] = (sin(t * TAU * 70.0) * 0.6 + _rng.randf_range(-1.0, 1.0) * 0.3) * env
	return out

func _scream_samples() -> PackedFloat32Array:
	var n := int(0.5 * 22050.0)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var env := exp(-t * 6.0)
		out[i] = (sin(t * TAU * (900.0 - t * 1200.0)) * 0.4 + _rng.randf_range(-1.0, 1.0) * 0.15) * env
	return out
