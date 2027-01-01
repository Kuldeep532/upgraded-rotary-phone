class_name MissionController
extends Node
## Scene flow, branching, safety-mastery scoring (skill points, never punishment),
## story log, cinematic consequence cues, and story transitions.

const CinematicEventLibrary = preload("res://scripts/CinematicEventLibrary.gd")

signal scene_shown(info: Dictionary)
signal feedback(text: String, good: bool)
signal story_finished(result: Dictionary)
signal story_failed(result: Dictionary)
signal survival_clock_updated(status: String)

const PRAISE := ["Good thinking.", "Safe and kind.", "A ranger would do the same."]
const SURVIVAL_RUN_LIMIT_SECONDS := 900.0
const SURVIVAL_MISSIONS_PER_LEVEL := 5
const DEFAULT_TIP := "A safer, calmer option was available. No harm done. Every guardian keeps learning."
const REPLAY_SCENE_DETAILS := {
	"jungle": [
		"A fresh breeze moves through the canopy, and the familiar trail sounds slightly different today.",
		"Sunlight slips between the leaves in a new pattern while distant birds call from the upper branches.",
		"Small drops of water sparkle on the ferns beside the marked path.",
		"A soft rustle travels through the undergrowth; the team pauses and observes from the trail."
	],
	"waterfall": [
		"Cool mist drifts across the viewing area, changing the way the waterfall catches the light.",
		"The water echoes differently against the rocks today; the team checks the safe viewing line again.",
		"A passing cloud changes the colour of the pool while the warning markers remain clearly visible."
	],
	"river": [
		"The river surface carries a different pattern of leaves, so the team checks the current from safe ground.",
		"A breeze crosses the water and bends the reeds along the marked bank.",
		"Fresh tracks appear in the damp soil near the path, away from the water's edge."
	],
	"storm": [
		"Wind moves through the shelter trees, and the team listens for the next weather update.",
		"Clouds shift over the ridge; the ranger checks the safest marked route once more."
	],
	"mountain": [
		"Thin cloud moves across the ridge while the team checks the trail markers and the distant peaks.",
		"A cold breeze crosses the rocky path. Niharika checks the map before the team continues.",
		"A Himalayan monal calls from a far ledge as the marked mountain trail opens ahead."
	],
	"dawn": [
		"Early light reveals small details along the trail that were hidden on the last visit.",
		"The forest wakes with a new chorus of birds and a cool morning breeze."
	]
}

var story: Dictionary = {}
var story_index: int = -1
var active: bool = false
var paused: bool = false

var _scenes: Dictionary = {}
var _current: String = ""
var _setting: String = "jungle"
var _earned: int = 0
var _possible: int = 0
var _tips: int = 0
var _scene_count: int = 0
var _visited_scene_ids: Dictionary = {}
var _elapsed: float = 0.0
var _free_adventure: bool = false
var _checkpoint_elapsed: float = 0.0
var _decision_rng := RandomNumberGenerator.new()
var _presented_choice_indices: Array[int] = []
var _last_choice_orders: Dictionary = {}
var _survival_status_elapsed: float = 0.0
var _risk_strikes: int = 0
var _awaiting_extraction: bool = false
var _time_limit_seconds: float = 1800.0
var _required_action_complete: bool = false
var _mission_run_id: String = ""
var _last_cinematic_event: Dictionary = {}


func _ready() -> void:
	_decision_rng.randomize()


func start_story(_index: int) -> void:
	# Compatibility entry point: old callers now receive an independent operation.
	start_free_adventure()


func _restore_checkpoint(saved: Dictionary) -> void:
	if _free_adventure and _shared_mission_seed != 0:
		_decision_rng.seed = _shared_mission_seed
	else:
		_decision_rng.randomize()
	_presented_choice_indices.clear()
	_last_choice_orders.clear()
	var saved_story_value: Variant = saved.get("story", {})
	if typeof(saved_story_value) != TYPE_DICTIONARY:
		active = false
		paused = false
		GameManager.set_clock_running(false)
		GameManager.clear_journey_checkpoint()
		feedback.emit("The saved operation could not be restored. Your completed progress is safe; start a new operation to continue.", false)
		return
	var saved_story: Dictionary = saved_story_value
	if saved_story.is_empty() or typeof(saved_story.get("scenes", null)) != TYPE_ARRAY:
		active = false
		paused = false
		GameManager.set_clock_running(false)
		GameManager.clear_journey_checkpoint()
		feedback.emit("The saved operation could not be restored. Your completed progress is safe; start a new operation to continue.", false)
		return
	story = MissionTaskLibrary.refresh_generated_tasks(saved_story)
	_scenes.clear()
	for item in story.get("scenes", []):
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var scene_id := String(item.get("id", "")).strip_edges()
		if not scene_id.is_empty():
			_scenes[scene_id] = item
	var saved_runtime_scenes: Variant = saved.get("runtime_scenes", [])
	if typeof(saved_runtime_scenes) == TYPE_ARRAY:
		for runtime_item in saved_runtime_scenes:
			if typeof(runtime_item) == TYPE_DICTIONARY:
				var runtime_id := String(runtime_item.get("id", "")).strip_edges()
				if not runtime_id.is_empty():
					_scenes[runtime_id] = runtime_item
	var saved_current := String(saved.get("current", story.get("start", ""))).strip_edges()
	if not _scenes.has(saved_current):
		saved_current = String(story.get("start", "")).strip_edges()
	if not _scenes.has(saved_current):
		active = false
		paused = false
		GameManager.set_clock_running(false)
		GameManager.clear_journey_checkpoint()
		feedback.emit("The saved operation is incomplete and could not be reopened. Your completed progress is safe; start a new operation.", false)
		return
	_earned = int(saved.get("earned", 0))
	_possible = int(saved.get("possible", 0))
	_tips = int(saved.get("tips", 0))
	_risk_strikes = clampi(int(saved.get("risk_strikes", 0)), 0, 4)
	_scene_count = maxi(0, int(saved.get("scene_count", 1)) - 1)
	_visited_scene_ids.clear()
	var saved_visited_scene_ids: Variant = saved.get("visited_scene_ids", [])
	if typeof(saved_visited_scene_ids) == TYPE_ARRAY:
		for visited_id in saved_visited_scene_ids:
			var clean_visited_id := String(visited_id).strip_edges()
			if not clean_visited_id.is_empty():
				_visited_scene_ids[clean_visited_id] = true
	_elapsed = maxf(0.0, float(saved.get("elapsed", 0.0)))
	_awaiting_extraction = bool(saved.get("awaiting_extraction", false))
	_time_limit_seconds = clampf(float(story.get("mission_time_limit_seconds", 1800.0)), 300.0, 3600.0)
	_mission_run_id = String(saved.get("mission_run_id", ""))
	if _mission_run_id.is_empty():
		_mission_run_id = _create_mission_run_id()
	_current = saved_current
	_setting = String(saved.get("setting", story.get("setting", "jungle")))
	paused = false
	active = true
	GameManager.current_story_index = story_index
	GameManager.set_clock_running(true)
	_required_action_complete = bool(saved.get("required_action_complete", false))
	_show(_current, true)
	feedback.emit("Your saved journey has been restored. Continue from where you stopped.", true)


func _create_mission_run_id() -> String:
	return str(Time.get_unix_time_from_system()) + "-" + str(Time.get_ticks_usec())


func _without_companion_name(value: String) -> String:
	# Keep the companion present in the story while leaving her personal name
	# out of all player-facing dialogue, objectives and decision labels.
	return value.replace("Niharika's", "your companion's").replace("Niharika", "your companion")


func _save_checkpoint() -> void:
	if not active or _free_adventure or _current == "":
		return
	GameManager.save_journey_checkpoint({
		"story_index": story_index,
		"mission_run_id": _mission_run_id,
		"story": story.duplicate(true),
		"runtime_scenes": _scenes.values(),
		"current": _current,
		"setting": _setting,
		"earned": _earned,
		"possible": _possible,
		"tips": _tips,
		"risk_strikes": _risk_strikes,
		"scene_count": _scene_count,
		"visited_scene_ids": _visited_scene_ids.keys(),
		"elapsed": _elapsed,
		"awaiting_extraction": _awaiting_extraction,
		"required_action_complete": _required_action_complete,
	})


func start_free_adventure(seed_value: int = 0, region_data: Dictionary = {}, solo_mode: bool = true) -> void:
	_free_adventure = true
	_shared_mission_seed = seed_value
	_survival_status_elapsed = 0.0
	story_index = -1
	var fresh: Dictionary = ProceduralAdventure.create(seed_value, region_data, solo_mode)
	_begin_story_data(fresh)


func _begin_story_data(data: Dictionary) -> void:
	_decision_rng.randomize()
	_presented_choice_indices.clear()
	_last_choice_orders.clear()
	if data.is_empty() or typeof(data.get("scenes", null)) != TYPE_ARRAY:
		active = false
		paused = false
		GameManager.set_clock_running(false)
		feedback.emit("A new operation could not be prepared. Your saved progress is unchanged; please start the operation again.", false)
		return
	# Build the player-facing task list from this exact mission before showing any stage.
	story = MissionTaskLibrary.refresh_generated_tasks(data)
	_scenes.clear()
	for scene_data in story.get("scenes", []):
		if typeof(scene_data) != TYPE_DICTIONARY:
			continue
		var scene_id := String(scene_data.get("id", "")).strip_edges()
		if not scene_id.is_empty():
			_scenes[scene_id] = scene_data
	var start_id := String(story.get("start", "")).strip_edges()
	if not _scenes.has(start_id):
		active = false
		paused = false
		GameManager.set_clock_running(false)
		feedback.emit("The operation route is incomplete and could not be started. Your completed progress is unchanged.", false)
		return
	_earned = 0
	_possible = 0
	_tips = 0
	_risk_strikes = 0
	_awaiting_extraction = false
	_scene_count = 0
	_visited_scene_ids.clear()
	_elapsed = 0.0
	_mission_run_id = _create_mission_run_id()
	_time_limit_seconds = clampf(float(story.get("mission_time_limit_seconds", 900.0 if _free_adventure else 1800.0)), 300.0, 3600.0)
	_setting = String(story["setting"])
	paused = false
	active = true
	if not _free_adventure:
		GameManager.current_story_index = story_index
		GameManager.story_started.emit(story_index)
	GameManager.set_clock_running(true)
	feedback.emit(String(story["summary"]), true)
	_show(String(story["start"]))


func current_scene_id() -> String:
	return _current


func required_action_for_current_scene() -> String:
	if _current.is_empty() or not _scenes.has(_current):
		return ""
	return String(_scenes[_current].get("required_action", "")).to_lower()


func is_required_action_complete() -> bool:
	return required_action_for_current_scene().is_empty() or _required_action_complete


func register_mission_action(action_id: String) -> bool:
	if not active or paused:
		return false
	var required_action := required_action_for_current_scene()
	if not MissionTaskLibrary.action_matches(required_action, action_id):
		return false
	_required_action_complete = true
	var completion_messages := {
		"combat": "Threat secured. Reach the marked objective point to continue.",
		"sprint": "Running route complete. Reach the gold marker to continue.",
		"rescue": "Rescue action complete. Reach the marked hand-off point to continue.",
		"vehicle": "Driving objective complete. Reach the destination marker to continue.",
		"swim": "Water crossing complete. Reach the far-side marker to continue.",
		"flight": "Flight objective complete. Land safely and reach the gold marker.",
		"teleport": "Guardian movement complete. Reach the gold marker to continue.",
		"repair": "Repair objective complete. Check the marked equipment to continue.",
		"delivery": "Supply pickup complete. Take the cargo to the marked hand-over point.",
		"pickup": "Supply collected. Return to the marked objective point and continue the operation.",
		"search": "Search check complete. Follow the verified clue route to continue.",
		"observation": "Observation recorded. Continue to the next marked survey point.",
		"wildlife": "Wildlife observation recorded. Keep your distance and continue along the safe route.",
		"survival": "Survival supply action complete. Continue to the marked safe point.",
		"exploration": "Exploration check complete. Follow the discovery marker to continue.",
		"construction": "Field engineering service complete. Check the marked work area.",
		"evacuation": "Evacuation check complete. Continue to the assembly point and account for the group.",
		"interact": "Field interaction complete. Follow the mission marker to continue.",
		"companion": "Companion check complete. Confirm the safe hand-off and continue.",
		"plant": "Plant-care inspection complete. Record the result and continue.",
		"cave": "Cave inspection complete. Follow the confirmed exit route.",
		"storm": "Storm safety check complete. Confirm the team is safe and continue.",
		"community": "Community assistance check complete. Follow the next field objective.",
		"engineering": "Engineering inspection complete. Verify the work area and continue.",
		"jump": "Obstacle crossed. Continue to the next marked landing point."
	}
	feedback.emit(String(completion_messages.get(required_action, "Objective action complete. Follow the mission marker to continue.")), true)
	_save_checkpoint()
	return true

func mastery() -> int:
	if _possible <= 0:
		return 100
	return int(round(100.0 * float(_earned) / float(_possible)))


func status_text() -> String:
	var mission_number := GameManager.survival_runs + 1
	var time_left := GameManager.format_time(maxf(0.0, _time_limit_seconds - _elapsed))
	return "Endless Operations | Operation %d | Level %d | Score %d | %s | Time remaining %s" % [mission_number, GameManager.get_survival_level(), GameManager.survival_score, GameManager.karma_status(), time_left]


func _show(id: String, restore_action_state: bool = false) -> void:
	var resolved_id := id.strip_edges()
	if not _scenes.has(resolved_id) or typeof(_scenes.get(resolved_id)) != TYPE_DICTIONARY:
		active = false
		paused = false
		_current = ""
		GameManager.set_clock_running(false)
		GameManager.clear_journey_checkpoint()
		feedback.emit("This operation route is incomplete. The operation has been safely stopped; your completed progress remains saved.", false)
		return
	var s: Dictionary = _scenes[resolved_id]
	var scene_choices: Variant = s.get("c", null)
	if not s.has("text") or typeof(scene_choices) != TYPE_ARRAY or scene_choices.is_empty():
		active = false
		paused = false
		_current = ""
		GameManager.set_clock_running(false)
		GameManager.clear_journey_checkpoint()
		feedback.emit("This mission stage is incomplete. The operation has been safely stopped; your completed progress remains saved.", false)
		return
	_current = resolved_id
	if not restore_action_state:
		_required_action_complete = false
	if s.has("set"):
		_setting = String(s["set"])
	_scene_count += 1
	_visited_scene_ids[resolved_id] = true
	var opts: Array = []
	var replay_detail_line := ""
	var scene_details: Array = REPLAY_SCENE_DETAILS.get(_setting, REPLAY_SCENE_DETAILS["jungle"])
	if not scene_details.is_empty():
		replay_detail_line = String(scene_details[_decision_rng.randi_range(0, scene_details.size() - 1)])
	var scene_text: String = String(s["text"]).replace("{PLAYER}", GameManager.get_player_name())
	scene_text = _without_companion_name(scene_text)
	if not replay_detail_line.is_empty():
		scene_text += "\n\n" + replay_detail_line
	if _scene_count == 1:
		var role_detail := "You plan routes, coordinate the team and protect people and wildlife."
		scene_text += "\n\nYour role: " + GameManager.get_player_role() + ". " + role_detail
		var task_template_value: Variant = story.get("task_template", {})
		if typeof(task_template_value) == TYPE_DICTIONARY:
			var task_template: Dictionary = task_template_value
			var task_steps: Array = task_template.get("steps", [])
			if not task_steps.is_empty():
				var plan_lines: Array[String] = []
				for step_index in range(task_steps.size()):
					plan_lines.append("%d. %s" % [step_index + 1, String(task_steps[step_index])])
				scene_text += "\n\nOperation plan:\n" + "\n".join(PackedStringArray(plan_lines))
	var required_action := String(s.get("required_action", "")).to_lower()
	var required_travel_mode := String(s.get("travel_mode", "walk")).to_lower()
	if required_travel_mode not in ["walk", "vehicle", "teleport", "aircraft"]:
		required_travel_mode = "walk"
	var objective := String(s.get("objective", "")).replace("{PLAYER}", GameManager.get_player_name()).strip_edges()
	var generated_variation := String(s.get("task_variation_guidance", "")).strip_edges()
	if not generated_variation.is_empty():
		objective += "\n" + generated_variation
	if required_action == "combat":
		objective += " Engage the hostile group using the approved defensive combat tools and available cover. Keep civilians, rescued people and wildlife outside the encounter."
	objective = _without_companion_name(objective)
	if objective.is_empty():
		objective = "Reach the marked location and check the area for the next task."
	# Keep the complete authored objective. Truncating at the first full stop
	# used to remove important route or safety instructions from multi-sentence tasks.
	var guidance := "Follow the mission marker and complete the task described in the briefing. Use the movement, vehicle or action controls only when the objective calls for them. Reaching the marker is not a substitute for completing the task."
	scene_text = "Your task: " + objective + "\n\n" + guidance + "\n\n" + scene_text
	scene_text = _without_companion_name(scene_text)
	var ch: Array = s["c"]
	var order: Array[int] = []
	for choice_index in range(ch.size()):
		var choice_data: Variant = ch[choice_index]
		if typeof(choice_data) == TYPE_ARRAY and choice_data.size() >= 3:
			order.append(choice_index)
	if order.is_empty():
		active = false
		paused = false
		_current = ""
		GameManager.set_clock_running(false)
		GameManager.clear_journey_checkpoint()
		feedback.emit("This mission stage has no usable choices. The operation has been safely stopped; your completed progress remains saved.", false)
		return
	for i in range(order.size() - 1, 0, -1):
		var j := _decision_rng.randi_range(0, i)
		var swap_value := order[i]
		order[i] = order[j]
		order[j] = swap_value
	var previous_order: Array = _last_choice_orders.get(id, [])
	if order.size() > 1 and order == previous_order:
		order.push_back(order.pop_front())
	_last_choice_orders[id] = order.duplicate()
	_presented_choice_indices.clear()
	for display_index in range(order.size()):
		var original_index: int = order[display_index]
		_presented_choice_indices.append(original_index)
		var ca: Array = ch[original_index]
		var choice_text := _without_companion_name(String(ca[0]).replace("{PLAYER}", GameManager.get_player_name()))
		if ch.size() > 1:
			opts.append("Option %d — %s" % [display_index + 1, choice_text])
		else:
			opts.append(choice_text)
	# Infer only safe, story-relevant actions from the current scene.
	var context_text := (scene_text + " " + objective + " " + " ".join(PackedStringArray(opts))).to_lower()
	var available_actions: Array[String] = ["interact", "power"]
	if id in ["p3", "p4", "p8"] or context_text.contains("jump") or context_text.contains("leap"):
		available_actions.append("jump")
	if id in ["c20", "s_rescue_plan"] or context_text.contains("rescue the volunteer") or context_text.contains("rescue line"):
		available_actions.append("rescue")
	var bandit_context := context_text.contains("iron veil") or context_text.contains("bandit") or context_text.contains("gang") or context_text.contains("raider") or context_text.contains("poacher") or context_text.contains("smuggler") or context_text.contains("robber") or context_text.contains("stolen supplies") or context_text.contains("hostile outpost") or context_text.contains("armed intruder") or context_text.contains("convoy interception") or context_text.contains("hostile patrol") or context_text.contains("hostile fire")
	if required_action == "combat" or bandit_context:
		available_actions.append("combat")
	if not required_action.is_empty() and not available_actions.has(required_action):
		available_actions.append(required_action)
	# Dangerous wildlife is handled through distance, cover and non-harmful
	# deterrence. Never advertise a firearm action against an animal.
	if ch.size() > 1:
		available_actions.append("decide")
	var active_task: Dictionary = {}
	var generated_tasks: Array = story.get("generated_tasks", [])
	var mission_task_index := 0
	for task_index in range(generated_tasks.size()):
		var task_value: Variant = generated_tasks[task_index]
		if typeof(task_value) == TYPE_DICTIONARY and String(task_value.get("scene_id", "")) == resolved_id:
			active_task = task_value.duplicate(true)
			mission_task_index = task_index + 1
			break
	scene_shown.emit({
		"text": scene_text,
		"active_task": active_task,
		"mission_task_index": mission_task_index,
		"mission_task_count": generated_tasks.size(),
		"objective": objective,
		"choices": opts,
		"calm": bool(s.get("calm", false)),
		"setting": _setting,
		"header": _without_companion_name(String(story["title"])),
		"status": _without_companion_name(status_text()),
		"scene_id": id,
		"required_travel_mode": required_travel_mode,
		"required_action": required_action,
		"required_action_complete": _required_action_complete,
		"time_limit_seconds": _time_limit_seconds,
		"available_actions": available_actions,
		"mission_stage": _scene_count,
		"mission_stage_count": story.get("scenes", []).size(),
		"mission_interface": story.get("mission_interface", {}),
		"cinematic_event": _last_cinematic_event.duplicate(true),
		"mission_kind": "COMBAT OPERATION" if required_action == "combat" else ("RESCUE OPERATION" if context_text.contains("rescue") or context_text.contains("evacuation") else ("SURVIVAL OPERATION" if context_text.contains("survival") or context_text.contains("storm") or context_text.contains("shelter") else "FIELD OPERATION")),
		"mission_run_id": _mission_run_id,
		"fresh_adventure": _free_adventure,
		"field_challenge": _without_companion_name(String(story.get("field_challenge", ""))),
		"learning_card": _without_companion_name(String(story.get("learning_card", ""))),
		"completion_prompt": _without_companion_name(String(story.get("completion_prompt", ""))),
		"estimated_minutes": int(story.get("estimated_minutes", 0)),
		"child_line": _without_companion_name(String(s.get("child_line", ""))),
		"female_line": _without_companion_name(String(s.get("female_line", ""))),
		"male_line": _without_companion_name(String(s.get("male_line", ""))),
	})
	_last_cinematic_event.clear()
	_save_checkpoint()


func _is_wildlife_harm_choice(choice_text: String) -> bool:
	var value := choice_text.to_lower()
	return value.contains("chase the animal") or value.contains("hurt the animal") or value.contains("harm wildlife") or value.contains("kill the animal") or value.contains("attack the animal") or value.contains("hunt") or value.contains("poach") or value.contains("eat the fish") or value.contains("catch the fish") or value.contains("eat the chicken") or value.contains("disturb the nest")


func choose(index: int) -> void:
	if not active or paused or _current == "":
		return
	var s: Dictionary = _scenes[_current]
	if not is_required_action_complete():
		feedback.emit("This objective is not complete yet. Use the action control announced for this mission, then return to the gold marker.", false)
		return
	var ch: Array = s["c"]
	if index < 0 or index >= _presented_choice_indices.size():
		return
	var original_index: int = _presented_choice_indices[index]
	if original_index < 0 or original_index >= ch.size():
		return
	var selected_choice: Variant = ch[original_index]
	if typeof(selected_choice) != TYPE_ARRAY or selected_choice.size() < 3:
		feedback.emit("That mission choice is unavailable. Please choose one of the options currently announced.", false)
		return
	var c: Array = selected_choice
	var best := 0
	for x in ch:
		if typeof(x) != TYPE_ARRAY or x.size() < 3:
			continue
		best = maxi(best, int(x[2]))
	var pts: int = int(c[2])
	if _current == "s_world_event" and original_index == 0 and pts >= 3:
		var event_data: Dictionary = story.get("world_event", {})
		var activity_id := String(event_data.get("id", ""))
		var activity_title := String(event_data.get("name", "World Activity"))
		if GameManager.record_world_activity(activity_id):
			feedback.emit("World activity completed: " + activity_title + ". Exploration score increased by 30. Your achievement progress has been updated.", true)
	var wildlife_harm_choice := _is_wildlife_harm_choice(String(c[0]))
	_last_cinematic_event = CinematicEventLibrary.consequence_for_choice(String(c[0]), {
		"mission_variable_id": String(story.get("mission_variable_id", "")),
		"mission_template_id": String(story.get("mission_template_id", "")),
		"scene_id": _current,
		"choice_text": String(c[0]),
		"karma_change": -3 if wildlife_harm_choice and pts <= 1 else 0
	})
	if pts <= 1 and wildlife_harm_choice:
		# Keep player freedom, but make harm a small, teachable consequence rather than a mission-ending punishment.
		_tips += 1
		GameManager.add_karma(-3, "Wildlife care learning moment")
		feedback.emit("Learning point: wild animals, fish and birds are living beings. Choose plant-based supplies such as fruit, nuts and stored provisions, and observe wildlife without harming it. You can continue the mission.", false)
	elif pts <= 1:
		if _fail_decision(s, c, pts):
			return
	else:
		_risk_strikes = maxi(0, _risk_strikes - 1)
	if ch.size() > 1:
		_earned += pts
		if pts > 1:
			if pts >= best:
				GameManager.add_karma(12, "Helpful, protective or honest mission choice")
			elif pts == 2:
				GameManager.add_karma(3, "Considerate but imperfect mission choice")
			else:
				GameManager.add_karma(-8, "Risky mission choice")
		_possible += best
		if pts >= best:
			feedback.emit("Learning point: " + String(s.get("tip", "Good decisions are based on careful observation and clear communication.")), true)
		elif pts == 2:
			_tips += 1
			feedback.emit("A balanced choice. You can continue, but remember this lesson: " + String(s.get("tip", DEFAULT_TIP)), false)
	var nxt: String = String(c[1])
	if nxt == "END" and not _awaiting_extraction:
		# A decision is not the same as completing the field operation. Give the
		# player one final physical objective: reach the extraction marker and
		# confirm the hand-off there.
		_awaiting_extraction = true
		var extraction_id := "mission_extraction"
		var extraction_scene := {
			"id": extraction_id,
			"set": _setting,
			"text": "The main task is complete, but the operation is not over. The field team still needs you at the marked extraction point. Check that every rescued person, animal and team member is accounted for, then report in.",
			"objective": "Travel to the glowing gold extraction marker. Inspect the team and supplies, then confirm the safe hand-off.",
			"required_action": "interact",
			"travel_mode": "walk",
			"c": [["Confirm the safe hand-off and close the operation", "END", 3]],
			"tip": "A mission is complete only after the team and its responsibilities are safely handed over."
		}
		_scenes[extraction_id] = extraction_scene
		# Keep the generated-task list, scene map and mission stage count in sync
		# with the final extraction stage so it appears in the same live HUD flow.
		var runtime_scenes: Array = story.get("scenes", [])
		runtime_scenes.append(extraction_scene.duplicate(true))
		story["scenes"] = runtime_scenes
		var runtime_tasks: Array = story.get("generated_tasks", [])
		var extraction_task_id := "task_" + str(runtime_tasks.size() + 1)
		var extraction_task := {
			"id": extraction_task_id,
			"scene_id": extraction_id,
			"kind": "extraction",
			"objective": String(extraction_scene["objective"]),
			"location": _setting,
			"required_action": "interact",
			"completion_route": "gameplay_action",
			"action_binding": "interact",
			"mapping_status": "mapped_action",
			"mapping_reason": "physical_extraction_site_inspection",
			"auto_connected": true,
			"travel_mode": "walk",
			"required_travel_mode": "walk",
			"optional": false
		}
		runtime_tasks.append(extraction_task)
		story["generated_tasks"] = runtime_tasks
		var runtime_scene_map: Dictionary = story.get("scene_task_map", {})
		runtime_scene_map[extraction_id] = extraction_task_id
		story["scene_task_map"] = runtime_scene_map
		var generation_audit: Dictionary = story.get("task_generation", {})
		generation_audit["task_count"] = runtime_tasks.size()
		generation_audit["scene_count"] = runtime_scenes.size()
		generation_audit["action_bound_task_count"] = int(generation_audit.get("action_bound_task_count", 0)) + 1
		generation_audit["mapping_audit_complete"] = runtime_tasks.size() == runtime_scenes.size()
		generation_audit["auto_connection_complete"] = runtime_tasks.size() == runtime_scenes.size()
		generation_audit["scene_mapping_complete"] = runtime_tasks.size() == runtime_scenes.size()
		story["task_generation"] = generation_audit
		_scenes[extraction_id] = extraction_scene
		_show(extraction_id)
		feedback.emit("Main objective complete. New objective: reach the extraction marker and complete the safe hand-off.", true)
		return
	if nxt == "END":
		_finish()
	else:
		_show(nxt)
		var next_scene: Dictionary = _scenes.get(nxt, {})
		var next_task := String(next_scene.get("objective", next_scene.get("text", "Continue the field operation."))).replace("{PLAYER}", GameManager.get_player_name()).strip_edges()
		if next_task.is_empty():
			next_task = "Continue the field operation."
		feedback.emit("Objective complete. Next objective: " + next_task, true)


func choose_safest_option() -> void:
	if not active or paused or _current == "":
		return
	var choices: Array = _scenes[_current].get("c", [])
	var best_display_index := -1
	var best_points := -1
	for display_index in range(_presented_choice_indices.size()):
		var original_index := int(_presented_choice_indices[display_index])
		if original_index < 0 or original_index >= choices.size():
			continue
		var option: Array = choices[original_index]
		var points := int(option[2])
		if points > best_points:
			best_points = points
			best_display_index = display_index
	if best_display_index >= 0:
		choose(best_display_index)


func _fail_decision(scene: Dictionary, choice: Array, points: int) -> bool:
	# A poor decision is not automatically fatal. Small mistakes add one risk
	# strike; reckless choices add two. Good decisions later reduce the risk.
	var decision := String(choice[0])
	var lesson := String(scene.get("tip", DEFAULT_TIP))
	_risk_strikes = mini(4, _risk_strikes + (2 if points == 0 else 1))
	_tips += 1
	GameManager.add_karma(-15 if points == 0 else -8, "A risky mission decision")
	var scene_text := String(scene.get("text", "")).to_lower()
	var decision_text := decision.to_lower()
	var explicit_critical := bool(scene.get("critical_failure", false))
	var life_threatening := (
		(scene_text.contains("raging current") or scene_text.contains("floodwater") or scene_text.contains("fast-moving water"))
		and (decision_text.contains("enter the water") or decision_text.contains("jump into") or decision_text.contains("swim across"))
	)
	var exhausted_risk := _risk_strikes >= 4
	if explicit_critical or life_threatening or exhausted_risk:
		active = false
		paused = false
		_current = ""
		GameManager.set_clock_running(false)
		GameManager.clear_journey_checkpoint()
		var consequence := "The situation has become too dangerous to continue. The operation ends here. Your progress and lesson record are kept."
		if life_threatening:
			consequence += " In dangerous moving water, call trained rescuers and use a safe reach-or-throw aid. Do not enter the current yourself."
		elif exhausted_risk and not explicit_critical:
			consequence += " Several serious risks were ignored without correcting course. The team withdraws before anyone else is hurt."
		story_failed.emit({
			"title": String(story.get("title", "NIGHTRIFT Operation")),
			"decision": decision,
			"lesson": lesson,
			"consequence": consequence,
			"failure_kind": "critical",
			"level_number": story_index + 1,
			"time": _elapsed,
			"score": mastery(),
			"tips": _tips,
			"risk_strikes": _risk_strikes
		})
		return true
	var setback := "This was a risky decision, but the team can still recover. "
	if points == 0:
		setback += "You lost time and supplies, and the team is taking a safer route now. "
	else:
		setback += "The team has slowed down to correct the mistake. "
	setback += "Lesson: " + lesson
	feedback.emit(setback, false)
	return false


func _fail_time_limit() -> void:
	if not active:
		return
	active = false
	paused = false
	_current = ""
	GameManager.set_clock_running(false)
	GameManager.clear_journey_checkpoint()
	story_failed.emit({
		"title": String(story.get("title", "NIGHTRIFT Operation")),
		"decision": "The mission time limit expired.",
		"lesson": "Plan the route, choose the correct transport and keep moving toward the active objective.",
		"consequence": "The operation window has closed. Your previously completed missions remain saved; you can start this mission again and take a different route.",
		"failure_kind": "time_limit",
		"level_number": story_index + 1,
		"time": _elapsed,
		"score": mastery(),
		"tips": _tips,
		"risk_strikes": _risk_strikes
	})


func fail_survival_run() -> void:
	if not active or not _free_adventure:
		return
	active = false
	paused = false
	_current = ""
	GameManager.set_clock_running(false)
	GameManager.clear_journey_checkpoint()
	story_failed.emit({
		"title": String(story.get("title", "NIGHTRIFT Operation")),
		"decision": "The Guardian's health reached zero.",
		"lesson": "Use cover, create distance and use a defensive response only when a dangerous animal or attacker leaves no safe escape.",
		"consequence": "A dangerous animal reached the field Guardian. The mission has ended, but your survival score and unlocked level remain saved.",
		"failure_kind": "survival",
		"level_number": GameManager.get_survival_level(),
		"time": _elapsed,
		"score": mastery(),
		"tips": _tips
	})


func _finish() -> void:
	active = false
	_current = ""
	var pct: int = mastery()
	var stars: int = 3 if pct >= 85 else (2 if pct >= 65 else 1)
	var experience_reward := pct + stars * 40 + _visited_scene_ids.size() * 15
	var completed_task_count := _visited_scene_ids.size()
	var result := {"score": pct, "stars": stars, "time": _elapsed, "tips": _tips, "tasks_completed": completed_task_count, "experience_reward": experience_reward, "title": String(story.get("title", "Forest journey")), "outcome": "victory", "risk_strikes": _risk_strikes, "mission_run_id": _mission_run_id, "size": "large" if _scene_count >= 6 else "small"}
	var unlocked: Array = []
	var wallet_before := GameManager.wallet_cash
	if _free_adventure:
		var survival_progress: Dictionary = GameManager.record_survival_run(pct, completed_task_count, _mission_run_id, String(story.get("size", story.get("difficulty", "large" if completed_task_count >= 6 else "small"))))
		result["survival_progress"] = survival_progress
		result["cash_reward"] = int(survival_progress.get("cash_reward", 0))
		result["experience_reward"] = int(survival_progress.get("experience_earned", experience_reward))
		result["experience_total"] = int(survival_progress.get("experience_total", GameManager.experience_points))
		if bool(survival_progress.get("level_up", false)):
			unlocked.append("Survival Level %d unlocked." % int(survival_progress.get("level", 1)))
	else:
		unlocked = GameManager.record_story_result(String(story["id"]), result)
		result["cash_reward"] = maxi(0, GameManager.wallet_cash - wallet_before)
		result["experience_total"] = GameManager.experience_points
	result["new_achievements"] = unlocked
	GameManager.clear_journey_checkpoint()
	var nxt: int = -1
	GameManager.current_story_index = 0
	GameManager.set_clock_running(false)
	GameManager.save_game()
	if not _free_adventure:
		GameManager.story_completed.emit(story_index, result)
	var out: Dictionary = result.duplicate()
	out["title"] = story["title"]
	out["fact"] = story["fact"]
	out["learning_card"] = String(story.get("learning_card", ""))
	out["completion_prompt"] = String(story.get("completion_prompt", ""))
	out["target_seconds"] = story["target_seconds"]
	out["next_index"] = nxt
	out["all_done"] = false
	out["fresh_adventure"] = _free_adventure
	story_finished.emit(out)


func _process(delta: float) -> void:
	if active and not paused:
		_elapsed += delta
		_survival_status_elapsed += delta
		if _survival_status_elapsed >= 1.0:
			_survival_status_elapsed = 0.0
			survival_clock_updated.emit(status_text())
		if _elapsed >= _time_limit_seconds:
			_fail_time_limit()
			return
		_checkpoint_elapsed += delta
		if _checkpoint_elapsed >= 15.0:
			_checkpoint_elapsed = 0.0
			_save_checkpoint()


