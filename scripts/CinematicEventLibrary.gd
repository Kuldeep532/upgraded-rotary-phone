class_name CinematicEventLibrary
extends RefCounted
## Reusable cinematic beat descriptors for 3D presentation. The scene renderer
## can consume these descriptors to stage camera, animation, sound and HUD cues.

const EVENT_TEMPLATES := {
	"wildlife_harm": {"id":"wildlife_consequence","camera":"slow_push_in_then_cutaway","visual":"animal_reacts_and_moves_to_safety; player lowers hands; habitat ambience returns","sound":"short_muted_impact_then_forest_ambience","hud":"small_world_consequence_card","duration":4.5,"tone":"reflective_not_shaming"},
	"fish_food": {"id":"river_food_choice","camera":"waterline_closeup_to_wide_riverside","visual":"caught_fish is shown as a brief non-graphic choice beat; river life and habitat are shown; player can choose to release or keep the food item","sound":"water_splash_and_soft_river_ambience","hud":"choice_consequence_card","duration":5.0,"tone":"player_agency"},
	"reckless_city": {"id":"city_reckless_consequence","camera":"wide_establishing_then_impact_reaction","visual":"nearby traffic brakes; pedestrians step back; emergency lights reflect across the street","sound":"tyre_brake_city_reaction","hud":"world_reputation_card","duration":4.0,"tone":"consequential"},
	"temple_respect": {"id":"temple_respect_moment","camera":"gentle_dolly_and_warm_wide","visual":"crowd gives space; lamps and architecture remain in view; respectful path opens","sound":"soft_bells_and_crowd_ambience","hud":"subtle_reputation_card","duration":3.5,"tone":"respectful"},
	"mission_success": {"id":"cinematic_objective_success","camera":"dynamic_follow_to_hero_wide","visual":"objective prop changes state; team reacts; environment opens toward next marker","sound":"layered_success_stinger_and_environment","hud":"minimal_objective_confirmation","duration":3.0,"tone":"triumphant"}
}

static func event_for(event_kind: String, context: Dictionary = {}) -> Dictionary:
	var key := event_kind.to_lower().strip_edges()
	var event: Dictionary = EVENT_TEMPLATES.get(key, EVENT_TEMPLATES["mission_success"]).duplicate(true)
	event["context"] = context.duplicate(true)
	event["event_seed"] = hash([key, context.get("mission_variable_id",""), context.get("scene_id","")])
	event["requires_3d_renderer"] = true
	event["fallback"] = "use_existing_scene_and_accessible_caption"
	return event

static func consequence_for_choice(choice_text: String, context: Dictionary = {}) -> Dictionary:
	var value := choice_text.to_lower()
	if value.contains("eat the fish") or value.contains("catch the fish") or value.contains("eat fish"):
		return event_for("fish_food", context)
	if value.contains("hunt") or value.contains("poach") or value.contains("kill the animal") or value.contains("hurt the animal") or value.contains("harm wildlife"):
		return event_for("wildlife_harm", context)
	if value.contains("temple") and (value.contains("damage") or value.contains("disturb") or value.contains("break")):
		return event_for("temple_respect", context)
	if value.contains("reckless") or value.contains("crash") or value.contains("ignore the signal"):
		return event_for("reckless_city", context)
	return event_for("mission_success", context)
