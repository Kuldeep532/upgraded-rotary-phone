extends Node
## Private, non-recording push-to-talk audio for members of one online team.
## Uses short-lived PCM broadcasts; audio packets are never persisted.

signal voice_ready
signal voice_status_changed(message: String, ready: bool, transmitting: bool)

const PROJECT_REF := "cpbwiarqlvtlnwbkmpws"
const PUBLISHABLE_KEY := "sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3"
const OUTPUT_RATE := 8000
const PACKET_SAMPLES := 1120 # 140 ms; keeps a four-player team under the Free Realtime fan-out ceiling.
const CAPTURE_BUS := "TeamVoiceInput"

var _socket: WebSocketPeer
var _topic := ""
var _join_ref := "1"
var _ref_counter := 1
var _access_token := ""
var _player_name := "Player"
var _team_joined := false
var _join_sent := false
var _transmitting := false
var _heartbeat_elapsed := 0.0
var _capture_player: AudioStreamPlayer
var _capture_effect: AudioEffectCapture
var _capture_bus_index := -1
var _output_player: AudioStreamPlayer
var _output_playback: AudioStreamGeneratorPlayback
var _capture_input_rate := 48000.0
var _last_status := ""


func _ready() -> void:
	_setup_output_audio()


func connect_to_team(team_id: String, access_token: String, player_name: String) -> void:
	leave_team()
	if team_id.strip_edges().is_empty() or access_token.strip_edges().is_empty():
		_emit_status("Team voice is available only to signed-in team members.", false, false)
		return
	_topic = "team-" + team_id.strip_edges()
	_access_token = access_token
	_player_name = player_name.strip_edges() if not player_name.strip_edges().is_empty() else "Player"
	_socket = WebSocketPeer.new()
	var url := "wss://" + PROJECT_REF + ".supabase.co/realtime/v1/websocket?apikey=" + PUBLISHABLE_KEY.uri_encode() + "&vsn=1.0.0"
	var error := _socket.connect_to_url(url)
	if error != OK:
		_emit_status("Team voice could not connect. You can continue the mission without it.", false, false)
		_socket = null
		return
	_heartbeat_elapsed = 0.0
	_join_sent = false
	_emit_status("Connecting to your team's private voice room…", false, false)


func _process(delta: float) -> void:
	if _socket == null:
		return
	_socket.poll()
	var state := _socket.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		if not _team_joined:
			_send_join()
		while _socket != null and _socket.get_available_packet_count() > 0:
			var packet := _socket.get_packet()
			_handle_server_message(packet.get_string_from_utf8())
		if _team_joined:
			_heartbeat_elapsed += delta
			if _heartbeat_elapsed >= 20.0:
				_heartbeat_elapsed = 0.0
				_send_frame("phoenix", "heartbeat", {}, str(_next_ref()), "")
			if _transmitting:
				_capture_and_send()
	elif state == WebSocketPeer.STATE_CLOSED:
		_transmitting = false
		_team_joined = false
		_stop_microphone()
		_emit_status("Team voice connection was lost. Reopen the team voice control to reconnect.", false, false)
		_socket = null


func begin_transmitting() -> void:
	if not _team_joined:
		_emit_status("Team voice is still connecting. Please wait for the connected message.", false, false)
		return
	if _transmitting:
		return
	if OS.has_feature("android"):
		var permission_name := "android.permission.RECORD_AUDIO"
		if not OS.get_granted_permissions().has(permission_name):
			OS.request_permission(permission_name)
			if not OS.get_granted_permissions().has(permission_name):
				_emit_status("Allow microphone access in the phone's permission message, then press and hold the microphone again.", true, false)
				return
	if not _setup_microphone():
		_emit_status("The microphone is not available on this device. The mission can continue without voice chat.", true, false)
		return
	_transmitting = true
	_emit_status("You are transmitting. Release the microphone to mute.", true, true)


func stop_transmitting() -> void:
	if not _transmitting:
		return
	_transmitting = false
	_stop_microphone()
	_emit_status("Microphone muted. Your team can still hear other members.", true, false)


func leave_team() -> void:
	stop_transmitting()
	if _socket != null:
		if _socket.get_ready_state() == WebSocketPeer.STATE_OPEN and _team_joined:
			_send_frame("realtime:" + _topic, "phx_leave", {}, str(_next_ref()), _join_ref)
		_socket.close(1000, "Team voice ended")
	_socket = null
	_team_joined = false
	_join_sent = false
	_topic = ""
	_access_token = ""
	_stop_microphone()
	if is_instance_valid(_output_playback):
		_output_playback.clear_buffer()


func _send_join() -> void:
	if _join_sent:
		return
	_join_sent = true
	var payload := {
		"config": {
			"broadcast": {"ack": false, "self": false},
			"presence": {"enabled": false},
			"private": true
		},
		"access_token": _access_token
	}
	_send_frame("realtime:" + _topic, "phx_join", payload, _join_ref, _join_ref)


func _send_frame(topic: String, event_name: String, payload: Dictionary, ref: String, join_ref: String) -> void:
	if _socket == null or _socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	var message := {
		"topic": topic,
		"event": event_name,
		"payload": payload,
		"ref": ref
	}
	if not join_ref.is_empty():
		message["join_ref"] = join_ref
	_socket.send_text(JSON.stringify(message))


func _next_ref() -> int:
	_ref_counter += 1
	return _ref_counter


func _handle_server_message(raw_message: String) -> void:
	var parsed: Variant = JSON.parse_string(raw_message)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var message: Dictionary = parsed
	var event_name := String(message.get("event", ""))
	var payload: Dictionary = message.get("payload", {}) if typeof(message.get("payload", {})) == TYPE_DICTIONARY else {}
	if event_name == "phx_reply" and String(message.get("topic", "")) == "realtime:" + _topic:
		if String(payload.get("status", "")) == "ok":
			_team_joined = true
			_emit_status("Connected to your team's private voice room. Hold the microphone to speak.", true, false)
			voice_ready.emit()
		else:
			_emit_status("Your team voice room could not be opened. Check that you are still a member of this team.", false, false)
			leave_team()
	elif event_name == "phx_error" or event_name == "phx_close":
		_emit_status("Team voice is unavailable right now. The mission will continue normally.", false, false)
		leave_team()
	elif event_name == "broadcast":
		var voice_event := String(payload.get("event", ""))
		var voice_payload: Variant = payload.get("payload", {})
		if voice_event == "team_voice" and typeof(voice_payload) == TYPE_DICTIONARY:
			var sender := String(voice_payload.get("sender", ""))
			if sender != _player_name:
				_play_received_audio(String(voice_payload.get("audio", "")))


func _setup_microphone() -> bool:
	if _capture_bus_index < 0:
		_capture_bus_index = AudioServer.get_bus_index(CAPTURE_BUS)
		if _capture_bus_index < 0:
			AudioServer.add_bus()
			_capture_bus_index = AudioServer.bus_count - 1
			AudioServer.set_bus_name(_capture_bus_index, CAPTURE_BUS)
			AudioServer.set_bus_volume_db(_capture_bus_index, -80.0)
			_capture_effect = AudioEffectCapture.new()
			_capture_effect.buffer_length = 0.45
			AudioServer.add_bus_effect(_capture_bus_index, _capture_effect)
		else:
			for effect_index in range(AudioServer.get_bus_effect_count(_capture_bus_index)):
				var effect := AudioServer.get_bus_effect(_capture_bus_index, effect_index)
				if effect is AudioEffectCapture:
					_capture_effect = effect
					break
			if _capture_effect == null:
				_capture_effect = AudioEffectCapture.new()
				_capture_effect.buffer_length = 0.45
				AudioServer.add_bus_effect(_capture_bus_index, _capture_effect)
	if _capture_player == null:
		_capture_player = AudioStreamPlayer.new()
		_capture_player.name = "TeamMicrophoneInput"
		_capture_player.bus = CAPTURE_BUS
		_capture_player.stream = AudioStreamMicrophone.new()
		add_child(_capture_player)
	_capture_input_rate = maxf(8000.0, AudioServer.get_mix_rate())
	_capture_effect.clear_buffer()
	_capture_player.play()
	return _capture_player.playing


func _stop_microphone() -> void:
	if is_instance_valid(_capture_player) and _capture_player.playing:
		_capture_player.stop()
	if _capture_effect != null:
		_capture_effect.clear_buffer()


func _capture_and_send() -> void:
	if _capture_effect == null or _socket == null or _socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	var input_frames := ceili(float(PACKET_SAMPLES) * _capture_input_rate / float(OUTPUT_RATE))
	if _capture_effect.get_frames_available() < input_frames:
		return
	var frames := _capture_effect.get_buffer(input_frames)
	if frames.size() < input_frames:
		return
	var bytes := PackedByteArray()
	bytes.resize(PACKET_SAMPLES * 2)
	for sample_index in range(PACKET_SAMPLES):
		var source_index := mini(frames.size() - 1, int(floor(float(sample_index) * _capture_input_rate / float(OUTPUT_RATE))))
		var stereo: Vector2 = frames[source_index]
		var mono := clampf((stereo.x + stereo.y) * 0.5, -1.0, 1.0)
		var signed_sample := int(round(mono * 32767.0))
		var unsigned_sample := signed_sample & 0xFFFF
		bytes[sample_index * 2] = unsigned_sample & 0xFF
		bytes[sample_index * 2 + 1] = (unsigned_sample >> 8) & 0xFF
	var voice_payload := {
		"sender": _player_name,
		"audio": Marshalls.raw_to_base64(bytes)
	}
	_send_frame("realtime:" + _topic, "broadcast", {
		"type": "broadcast",
		"event": "team_voice",
		"payload": voice_payload
	}, str(_next_ref()), _join_ref)


func _setup_output_audio() -> void:
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = float(OUTPUT_RATE)
	generator.mix_rate_mode = AudioStreamGenerator.MIX_RATE_CUSTOM
	generator.buffer_length = 0.55
	_output_player = AudioStreamPlayer.new()
	_output_player.name = "TeamVoiceOutput"
	_output_player.stream = generator
	add_child(_output_player)
	_output_player.play()
	_output_playback = _output_player.get_stream_playback() as AudioStreamGeneratorPlayback


func _play_received_audio(encoded_audio: String) -> void:
	if encoded_audio.is_empty() or _output_playback == null:
		return
	var bytes := Marshalls.base64_to_raw(encoded_audio)
	var sample_count := int(bytes.size() / 2)
	for sample_index in range(sample_count):
		if _output_playback.get_frames_available() <= 0:
			break
		var raw_value := int(bytes[sample_index * 2]) | (int(bytes[sample_index * 2 + 1]) << 8)
		if raw_value >= 32768:
			raw_value -= 65536
		var sample := float(raw_value) / 32768.0
		_output_playback.push_frame(Vector2(sample, sample))


func _emit_status(message: String, ready: bool, transmitting: bool) -> void:
	if message == _last_status and ready == _team_joined and transmitting == _transmitting:
		return
	_last_status = message
	voice_status_changed.emit(message, ready, transmitting)
