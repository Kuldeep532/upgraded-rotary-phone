func show_start_game_screen() -> void:
	var box := _open_modal("operation_select")
	box.add_child(_head("CHOOSE YOUR ADVENTURE", 44, ACCENT))
	var intro := _label(25, Color.WHITE)
	intro.text = "Start Game follows the main story and its action missions. Explore the World opens the larger living world: travel between forests, rivers, mountains and the city, discover places, and take on optional rescue, supply and safety missions to earn progress."
	box.add_child(intro)
	var story_button := _button("START GAME — STORY CAMPAIGN", _continue_campaign, 29, 108.0)
	story_button.accessibility_name = "Start Game, Story Campaign"
	story_button.accessibility_description = "Begin or resume the main action story. Missions and story objectives guide your progress."
	box.add_child(story_button)
	var explore_button := _button("EXPLORE THE WORLD", func():
		close_modal()
		story_chosen.emit(-3)
	, 30, 108.0)
	explore_button.accessibility_name = "Explore the World"
	explore_button.accessibility_description = "Explore the jungle, river, mountains and city. Optional world missions provide objectives, rewards and progress when you choose to accept them."
	box.add_child(explore_button)
	var survival_button := _button("ENDLESS SURVIVAL CHALLENGE", func():
		close_modal()
		story_chosen.emit(-1)
	, 27, 100.0)
	survival_button.accessibility_name = "Endless Survival Challenge"
	survival_button.accessibility_description = "Enter the continuing survival mode where a generated survival mission is active from the beginning."
	box.add_child(survival_button)
	box.add_child(_button("BACK TO MAIN LOBBY", func(): show_menu(_in_story), 24, 82.0))
	call_deferred("_announce_screen_content")


func _continue_campaign() -> void:
	var checkpoint: Dictionary = GameManager.get_journey_checkpoint()
	var saved_index := int(checkpoint.get("story_index", -1))
	if saved_index >= 0 and saved_index < StoryData.count():
		_resume_saved_journey()
		return
	for i in StoryData.count():
		if GameManager.is_story_unlocked(i) and not GameManager.is_story_completed(i):
			close_modal()
			story_chosen.emit(i)
			return
	var box := _open_modal("campaign_complete")
	box.add_child(_head("THE LIVING STORY CONTINUES", 42, GOOD))
	var finished := _label(28, Color.WHITE)
	finished.text = "All eight original story chapters are complete. Your journey now continues through an evolving wilderness story, with new rescues, changing routes and fresh decisions."
	box.add_child(finished)
	box.add_child(_button("Enter Living Story", func():
		close_modal()
		story_chosen.emit(-2)
	, 28, 92.0))
	box.add_child(_button("Replay Chapter One", func():
		close_modal()
		story_chosen.emit(0)
	, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_achievements() -> void:
	var box := _open_modal("achievements")
	box.add_child(_head("ACHIEVEMENTS", 44, ACCENT))
	var entries: Array = GameManager.get_achievement_entries()
	var unlocked := 0
	for entry in entries:
		if bool(entry.get("unlocked", false)):
			unlocked += 1
	var summary := _label(25, GOOD)
	summary.text = "Achievements unlocked: %d of %d" % [unlocked, entries.size()]
	box.add_child(summary)
	var intro := _label(21, Color(0.82, 0.9, 0.86))
	intro.text = "This is your personal progress. Completed achievements are marked Unlocked; the others show what remains."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(intro)
	for entry in entries:
		var unlocked_now := bool(entry.get("unlocked", false))
		var title := _label(24, GOOD if unlocked_now else Color(0.76, 0.8, 0.82))
		title.text = String(entry.get("name", "Achievement")) + " — " + ("Unlocked" if unlocked_now else "Locked")
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(title)
		var description := _label(20, Color.WHITE)
		description.text = String(entry.get("description", "")) + " Progress: " + String(entry.get("progress", ""))
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(description)
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_profile() -> void:
	var box := _open_modal("profile")
	box.add_child(_head("PROFILE", 44, ACCENT))
	var account_mode := String(GameManager.settings.get("account_mode", "guest"))
	var username := String(GameManager.settings.get("account_username", GameManager.get_player_name()))
	var full_name := String(GameManager.settings.get("account_full_name", ""))
	if account_mode != "online":
		var guest_note := _label(24, Color.WHITE)
		guest_note.text = "You are playing as a guest. Sign in to see your player profile, connections and online progress."
		box.add_child(guest_note)
		box.add_child(_button("Settings", show_settings, 28, 88.0))
		box.add_child(_button("Privacy Policy", _show_privacy_policy, 26, 84.0))
		box.add_child(_button("Terms and Conditions", _show_terms, 26, 84.0))
		box.add_child(_button("Celebration Hall", show_celebration_options, 25, 82.0))
		box.add_child(_button("Back to Main Menu", func(): show_menu(_in_story), 26, 84.0))
		call_deferred("_announce_screen_content")
		return
	var status := _label(25, Color.WHITE)
	status.text = "Player: " + (full_name if not full_name.is_empty() else username if not username.is_empty() else "Guest")
	status.text += "\nUsername: " + (username if not username.is_empty() else "Guest")
	status.text += "\nAccount: " + ("Invited online account" if account_mode == "online" else "Guest — basic local play")
	if account_mode == "online":
		var recovery_email := String(GameManager.settings.get("account_email", ""))
		status.text += "\nRecovery email: " + (recovery_email if not recovery_email.is_empty() else "Not added")
	status.text += "\nCharacter: " + String(GameManager.get_avatar_data().get("name", "Explorer"))
	box.add_child(status)
	box.add_child(_button("EDIT PROFILE", func(): profile_completion_requested.emit(), 26, 84.0))
	box.add_child(_button("PLAYER CONNECTIONS", func(): show_connections_screen(), 26, 86.0))
	box.add_child(_button("CEREMONY HALL", func(): marriage_requested.emit(), 25, 82.0))
	box.add_child(_button("CELEBRATION HALL", show_celebration_options, 25, 82.0))
	var bio_heading := _label(23, ACCENT)
	bio_heading.text = "ABOUT ME"
	box.add_child(bio_heading)
	var bio_editor_label := _label(22, Color.WHITE)
	bio_editor_label.text = "Your introduction"
	box.add_child(bio_editor_label)
	var bio_editor := TextEdit.new()
	bio_editor.text = GameManager.get_profile_bio()
	bio_editor.placeholder_text = "Write a few lines about yourself"
	bio_editor.accessibility_name = "Your profile introduction"
	bio_editor.custom_minimum_size = Vector2(0, 150)
	bio_editor.add_theme_font_size_override("font_size", 23)
	box.add_child(bio_editor)
	box.add_child(_button("SAVE MY INTRODUCTION", func():
		var value := bio_editor.text.strip_edges().substr(0, 240)
		GameManager.set_profile_bio(value)
		if not _marriage_token.is_empty():
			_marriage_request("update_bio", {"bio": value})
		show_feedback("Your introduction has been saved.", true, 3.0)
		show_profile()
	, 24, 78.0))
	box.add_child(_button("ADD CONNECTIONS", func(): show_connections_screen(), 26, 90.0))
	box.add_child(_button("FOLLOWERS", func(): show_connections_screen_for_tab("followers"), 25, 78.0))
	box.add_child(_button("FOLLOWING", func(): show_connections_screen_for_tab("following"), 25, 78.0))
	var story_partner: Dictionary = GameManager.get_story_partner_profile()
	var partner_heading := _label(24, ACCENT)
	partner_heading.text = "MAIN STORY CHARACTER"
	box.add_child(partner_heading)
	var partner_info := _label(21, Color.WHITE)
	partner_info.text = "Niharika\nFictional Game Character — not a real player.\nNo username or password.\nFollows you: Yes. You follow her: Yes.\nLevel: %d — %s (mirrors your level).\n\n%s" % [int(story_partner.get("level", 1)), String(story_partner.get("rank", "Trail Scout")), String(story_partner.get("bio", ""))]
	box.add_child(partner_info)
	if GameManager.has_niharika_companion():
		_add_guardian_profile_preview(box)
	var achievement_entries: Array = GameManager.get_achievement_entries()
	var achievements_unlocked := 0
	for achievement in achievement_entries:
		if bool(achievement.get("unlocked", false)):
			achievements_unlocked += 1
	var achievement_summary := _label(23, GOOD)
	achievement_summary.text = "Achievements unlocked: %d of %d" % [achievements_unlocked, achievement_entries.size()]
	box.add_child(achievement_summary)
	var name_label := _label(25, Color.WHITE)
	name_label.text = "Your name"
	box.add_child(name_label)
	var profile_name := LineEdit.new()
	profile_name.placeholder_text = "Enter your name"
	profile_name.accessibility_name = "Your name"
	profile_name.accessibility_description = "Enter or edit your player name."
	profile_name.text = String(GameManager.settings.get("player_name", ""))
	profile_name.custom_minimum_size = Vector2(0, 76)
	profile_name.add_theme_font_size_override("font_size", 28)
	profile_name.focus_mode = Control.FOCUS_ALL
	box.add_child(profile_name)
	box.add_child(_button("Save Name", func():
		GameManager.set_setting("player_name", profile_name.text.strip_edges())
		announce_action("Name saved")
		show_profile()
	, 26, 84.0))
	var animal_label := _label(25, Color.WHITE)
	animal_label.text = "Animal companion (optional)"
	box.add_child(animal_label)
	var animal_choice := OptionButton.new()
	var animal_ids := ["", "aira", "kavyanshu_german_shepherd", "labrador", "golden_retriever", "red_fox", "owl", "pony", "wolf", "red_panda", "deer", "falcon", "camel"]
	var animal_labels := ["No animal companion", "Arrow — Cat", "German Shepherd", "Labrador Retriever", "Golden Retriever", "Red Fox Scout", "Owl Scout", "Pony", "Wolf Scout", "Red Panda Scout", "Deer Companion", "Falcon Scout", "Camel — owner not assigned yet"]
	for animal_index in range(animal_ids.size()):
		animal_choice.add_item(animal_labels[animal_index], animal_index)
	animal_choice.custom_minimum_size = Vector2(0, 76)
	animal_choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	animal_choice.accessibility_name = "Choose animal companion"
	animal_choice.accessibility_description = "Animal companions are optional. Choose no animal, Arrow the cat, a German Shepherd, a Labrador, a Golden Retriever, a fox, an owl, a pony, a wolf, a red panda, a deer, or a falcon. The camel is visible in the companion store but cannot be assigned until its owner is decided."
	var camel_index := animal_ids.find("camel")
	if camel_index >= 0:
		animal_choice.set_item_disabled(camel_index, true)
	var current_animal := String(GameManager.settings.get("animal_companion", ""))
	var current_animal_index := animal_ids.find(current_animal)
	animal_choice.select(current_animal_index if current_animal_index >= 0 else 0)
	var is_kuldeep_account := String(GameManager.settings.get("account_username", "")).to_lower() == "kuldeep"
	if is_kuldeep_account:
		for animal_index in range(1, animal_ids.size()):
			animal_choice.set_item_disabled(animal_index, true)
		animal_choice.select(0)
	box.add_child(animal_choice)
	if not is_kuldeep_account:
		box.add_child(_button("Save Animal Choice", func():
			var selected_animal := String(animal_ids[animal_choice.selected])
			GameManager.set_setting("animal_companion", selected_animal, false)
			GameManager.set_setting("animal_owner", String(GameManager.settings.get("account_username", "Guest")).to_lower(), false)
			GameManager.set_setting("animal_choice_set", true, false)
			GameManager.save_game()
			animal_companion_changed.emit()
			announce_action("Animal choice saved")
			show_profile()
		, 26, 84.0))
	else:
		var no_animal_note := _label(21, Color(0.72, 0.88, 0.8))
		no_animal_note.text = "Your character has a permanent guardian companion. No animal is assigned to this character."
		box.add_child(no_animal_note)
	if account_mode != "online":
		box.add_child(_button("Sign in to an invited account", func(): login_requested.emit(), 27, 88.0))
	else:
		box.add_child(_button("Edit profile information", func(): profile_completion_requested.emit(), 26, 84.0))
		box.add_child(_button("Change Password", func(): password_change_requested.emit(), 26, 84.0))
		var granted_options := GameManager.get_granted_power_options()
		if not granted_options.is_empty():
			var power_label := _label(22, Color(0.82, 0.94, 0.9))
			power_label.text = "Assigned Guardian Power"
			box.add_child(power_label)
			var power_picker := OptionButton.new()
			power_picker.custom_minimum_size = Vector2(0, 72)
			power_picker.accessibility_name = "Choose assigned guardian power"
			for option_index in range(granted_options.size()):
				var power_data: Dictionary = granted_options[option_index]
				power_picker.add_item(String(power_data.get("name", power_data.get("id", "Guardian Power"))))
				power_picker.set_item_metadata(option_index, String(power_data.get("id", "")))
				if String(power_data.get("id", "")) == GameManager.get_selected_power():
					power_picker.select(option_index)
			power_picker.item_selected.connect(func(index: int):
					GameManager.select_power(String(power_picker.get_item_metadata(index)))
					announce_action("Selected " + power_picker.get_item_text(index))
			)
			box.add_child(power_picker)
		if bool(GameManager.settings.get("is_admin", false)):
			box.add_child(_button("Manage Guardian Powers", show_power_admin_panel, 25, 84.0))
		else:
			box.add_child(_button("Request a Guardian Power", show_power_application_panel, 25, 84.0))
	if bool(GameManager.settings.get("is_admin", false)):
		box.add_child(_button("Admin Control Dashboard", show_admin_dashboard, 27, 88.0))
	elif bool(GameManager.settings.get("is_account_manager", false)):
		box.add_child(_button("Create Invited Player Account", show_admin_panel, 25, 84.0))
	box.add_child(_button("Settings", show_settings, 28, 88.0))
	box.add_child(_button("Achievements", show_achievements, 28, 88.0))
	box.add_child(_button("Privacy Policy", _show_privacy_policy, 26, 84.0))
	box.add_child(_button("Terms and Conditions", _show_terms, 26, 84.0))
	box.add_child(_button("About Us", _show_about, 26, 84.0))
	box.add_child(_button("Back to Main Menu", func(): show_menu(_in_story), 26, 84.0))
	call_deferred("_announce_screen_content")




func show_celebration_options() -> void:
	var box := _open_modal("celebration_options")
	box.add_child(_head("CHOOSE A CELEBRATION", 38, ACCENT))
	var intro := _label(21, Color.WHITE)
	intro.text = "Choose an occasion to prepare the hall. You can celebrate with friends and family in the game."
	box.add_child(intro)
	var occasions := [
		["Birthday Celebration", "birthday"],
		["Wedding Reception", "wedding"],
		["Engagement Celebration", "engagement"],
		["Anniversary", "anniversary"],
		["Graduation", "graduation"],
		["Baby Shower", "baby_shower"],
		["Family Reunion", "family_reunion"],
		["Festival Gathering", "festival"],
		["Housewarming", "housewarming"],
		["Farewell Celebration", "farewell"]
	]
	for occasion in occasions:
		var kind := String(occasion[1])
		box.add_child(_button(String(occasion[0]), func(): ceremony_hall_requested.emit(kind), 23, 76.0))
	box.add_child(_button("Back to Profile", show_profile, 24, 78.0))
	call_deferred("_announce_screen_content")


func show_ceremony_hall_controls(hall: Node) -> void:
	var box := _open_modal("ceremony_hall_controls")
	box.add_child(_head("CELEBRATION HALL", 38, ACCENT))
	var info := _label(21, Color.WHITE)
	info.text = "The hall is ready. Enjoy the celebration food, cake and refreshments."
	box.add_child(info)
	box.add_child(_button("Enjoy a Slice of Cake", func():
		if is_instance_valid(hall): show_feedback(String(hall.enjoy_cake()), true, 4.0)
	, 23, 76.0))
	box.add_child(_button("Enjoy Celebration Meal", func():
		if is_instance_valid(hall): show_feedback(String(hall.enjoy_food()), true, 4.0)
	, 23, 76.0))
	box.add_child(_button("Enjoy a Refreshing Drink", func():
		if is_instance_valid(hall): show_feedback(String(hall.enjoy_drink()), true, 4.0)
	, 23, 76.0))
	box.add_child(_button("Leave Hall", func():
		if is_instance_valid(hall): hall.finish_ceremony()
	, 24, 82.0))
	call_deferred("_announce_screen_content")


func _add_guardian_profile_preview(parent: Control) -> void:
	var heading := _label(24, Color(0.82, 0.94, 0.9))
	heading.text = "Your characters"
	parent.add_child(heading)
	var character_row := HBoxContainer.new()
	character_row.add_theme_constant_override("separation", 18)
	character_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(character_row)
	var character_ids := ["kuldeep", "niharika"]
	var character_labels := ["PLAYER", "GUARDIAN COMPANION"]
	for index in range(character_ids.size()):
		var character_card := VBoxContainer.new()
		character_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		character_card.custom_minimum_size = Vector2(0, 230)
		var portrait_container := SubViewportContainer.new()
		portrait_container.custom_minimum_size = Vector2(0, 210)
		portrait_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		portrait_container.stretch = true
		portrait_container.accessibility_name = character_labels[index]
		portrait_container.accessibility_description = "Three-dimensional character preview for the " + character_labels[index].to_lower() + "."
		var portrait_viewport := SubViewport.new()
		portrait_viewport.size = Vector2i(240, 240)
		portrait_viewport.transparent_bg = true
		portrait_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		portrait_container.add_child(portrait_viewport)
		var portrait_stage := Node3D.new()
		portrait_viewport.add_child(portrait_stage)
		var portrait_light := DirectionalLight3D.new()
		portrait_light.rotation_degrees = Vector3(-32.0, -28.0, 0.0)
		portrait_light.light_energy = 1.25
		portrait_stage.add_child(portrait_light)
		var portrait_camera := Camera3D.new()
		portrait_camera.position = Vector3(0.0, 1.12, 4.8)
		portrait_camera.look_at(Vector3(0.0, 1.05, 0.0), Vector3.UP)
		portrait_camera.current = true
		portrait_stage.add_child(portrait_camera)
		var portrait_model := ProceduralRanger.new()
		portrait_model.name = "ProfileCharacterModel"
		portrait_stage.add_child(portrait_model)
		portrait_model.build(String(character_ids[index]))
		portrait_model.position = Vector3(0.0, 0.0, 0.0)
		var character_label := _label(20, Color.WHITE)
		character_label.text = character_labels[index]
		character_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		character_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		character_card.add_child(portrait_container)
		character_card.add_child(character_label)
		character_row.add_child(character_card)


func show_admin_dashboard() -> void:
	if not bool(GameManager.settings.get("is_admin", false)):
		show_profile()
		return
	var box := _open_modal("admin_dashboard")
	box.add_child(_head("ADMIN CONTROL DASHBOARD", 40, ACCENT))
	var note := _label(22, Color.WHITE)
	note.text = "Owner controls are available only to Kuldeep's administrator account. Kavya can create invited player accounts but cannot ban players or change administrator settings."
	box.add_child(note)
	box.add_child(_button("Create New Player Account", show_admin_panel, 26, 86.0))
	box.add_child(_button("Manage Player Access", show_admin_account_controls, 26, 86.0))
	box.add_child(_button("Manage Guardian Powers", show_power_admin_panel, 26, 86.0))
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_admin_account_controls() -> void:
	if not bool(GameManager.settings.get("is_admin", false)):
		show_profile()
		return
	var box := _open_modal("admin_account_controls")
	box.add_child(_head("PLAYER ACCOUNT ACCESS", 40, ACCENT))
	var note := _label(22, Color.WHITE)
	note.text = "Enter a player's username to suspend or restore access. Kuldeep's owner account is protected."
	box.add_child(note)
	var username := LineEdit.new()
	username.placeholder_text = "Player username"
	username.accessibility_name = "Player username"
	username.custom_minimum_size = Vector2(0, 72)
	box.add_child(username)
	box.add_child(_button("Suspend Player", func():
		if username.text.strip_edges().is_empty():
			show_feedback("Enter a player username first.", false)
			return
		admin_account_status_requested.emit(username.text.strip_edges(), true)
	, 25, 82.0))
	box.add_child(_button("Restore Player Access", func():
		if username.text.strip_edges().is_empty():
			show_feedback("Enter a player username first.", false)
			return
		admin_account_status_requested.emit(username.text.strip_edges(), false)
	, 25, 82.0))
	box.add_child(_button("View All Player Accounts", func(): admin_account_list_requested.emit(), 25, 82.0))
	box.add_child(_button("Back to Admin Dashboard", show_admin_dashboard, 25, 82.0))
	call_deferred("_announce_screen_content")


func show_admin_account_list(result: Dictionary) -> void:
	if not bool(GameManager.settings.get("is_admin", false)):
		return
	var box := _open_modal("admin_account_list")
	box.add_child(_head("PLAYER ACCOUNTS", 40, ACCENT))
	if result.has("error"):
		var error_note := _label(22, Color.WHITE)
		error_note.text = "The account list could not be loaded. Check your connection and try again."
		box.add_child(error_note)
	else:
		var accounts: Array = result.get("accounts", [])
		var summary := _label(22, Color(0.82, 0.94, 0.9))
		summary.text = "Registered invited accounts: " + str(accounts.size())
		box.add_child(summary)
		for account in accounts:
			var entry := _label(21, Color.WHITE)
			entry.text = String(account.get("username", "Player")) + " — " + ("Suspended" if bool(account.get("disabled", false)) else "Active") + " — " + String(account.get("role", "player"))
			box.add_child(entry)
	box.add_child(_button("Back to Player Access", show_admin_account_controls, 25, 82.0))
	call_deferred("_announce_screen_content")


func show_admin_panel() -> void:
	var box := _open_modal("admin_panel")
	box.add_child(_head("ADD PLAYER ACCOUNT", 42, ACCENT))
	var intro := _label(22, Color.WHITE)
	intro.text = "Only authorised game account managers can create accounts for invited players. Public account creation is closed. Share the username and temporary password privately."
	box.add_child(intro)
	var username := LineEdit.new()
	username.placeholder_text = "Username"
	username.accessibility_name = "New member username"
	username.custom_minimum_size = Vector2(0, 72)
	box.add_child(username)
	var full_name := LineEdit.new()
	full_name.placeholder_text = "Full name (optional)"
	full_name.accessibility_name = "New member full name"
	full_name.custom_minimum_size = Vector2(0, 72)
	box.add_child(full_name)
	var password := LineEdit.new()
	password.placeholder_text = "Temporary password (at least 8 characters)"
	password.secret = true
	password.accessibility_name = "Temporary password"
	password.custom_minimum_size = Vector2(0, 72)
	box.add_child(password)
	var gender := OptionButton.new()
	gender.add_item("Male", 0)
	gender.add_item("Female", 1)
	gender.custom_minimum_size = Vector2(0, 72)
	gender.accessibility_name = "Member character type"
	box.add_child(gender)
	box.add_child(_button("Create Player Account", func():
		if username.text.strip_edges().length() < 3 or password.text.length() < 8:
			show_feedback("Enter a username with at least 3 characters and a password with at least 8 characters.", false)
			return
		admin_account_create_requested.emit(username.text.strip_edges(), password.text, "female" if gender.selected == 1 else "male", full_name.text.strip_edges())
	, 26, 84.0))
	box.add_child(_button("Back", func(): show_admin_dashboard() if bool(GameManager.settings.get("is_admin", false)) else show_profile(), 26, 84.0))
	call_deferred("_announce_screen_content")


func show_power_application_panel() -> void:
	var box := _open_modal("power_application")
	box.add_child(_head("REQUEST A SUPER POWER", 40, ACCENT))
	var note := _label(21, Color.WHITE)
	note.text = "Creating an account does not grant powers. Your profile must complete at least one finished team mission with another signed-in player. Kuldeep then reviews every request."
	box.add_child(note)
	var picker := OptionButton.new()
	picker.custom_minimum_size = Vector2(0, 72)
	picker.accessibility_name = "Choose a power to request"
	for power_id in GameManager.POWER_CATALOG:
		if power_id in ["aegis_link", "nexus_surge"]:
			continue
		var data: Dictionary = GameManager.POWER_CATALOG[power_id]
		picker.add_item(String(data.get("name", power_id)))
		picker.set_item_metadata(picker.item_count - 1, power_id)
	box.add_child(picker)
	box.add_child(_button("Submit Power Request", func():
		power_application_requested.emit(String(picker.get_item_metadata(picker.selected)))
	, 26, 84.0))
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_power_admin_panel() -> void:
	var box := _open_modal("power_admin")
	box.add_child(_head("SUPER POWER CONTROL", 40, ACCENT))
	var note := _label(20, Color.WHITE)
	note.text = "Only Kuldeep's administrator profile can assign or remove powers. Kavya can create invited player accounts but cannot change powers."
	box.add_child(note)
	var username := LineEdit.new()
	username.placeholder_text = "Player username"
	username.accessibility_name = "Player username for power assignment"
	username.custom_minimum_size = Vector2(0, 72)
	box.add_child(username)
	var picker := OptionButton.new()
	picker.custom_minimum_size = Vector2(0, 72)
	picker.accessibility_name = "Choose a super power"
	for power_id in GameManager.POWER_CATALOG:
		var data: Dictionary = GameManager.POWER_CATALOG[power_id]
		picker.add_item(String(data.get("name", power_id)))
		picker.set_item_metadata(picker.item_count - 1, power_id)
	box.add_child(picker)
	box.add_child(_button("Assign Power", func():
		if username.text.strip_edges().is_empty():
			show_feedback("Enter the player's username first.", false)
			return
		power_assignment_requested.emit(username.text.strip_edges(), String(picker.get_item_metadata(picker.selected)), true)
	, 26, 84.0))
	box.add_child(_button("Remove Power", func():
		if username.text.strip_edges().is_empty():
			show_feedback("Enter the player's username first.", false)
			return
		power_assignment_requested.emit(username.text.strip_edges(), String(picker.get_item_metadata(picker.selected)), false)
	, 26, 84.0))
	box.add_child(_button("Review Power Requests", func(): power_admin_list_requested.emit(), 26, 84.0))
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_power_admin_results(result: Dictionary) -> void:
	var box := _open_modal("power_admin_results")
	box.add_child(_head("POWER REQUESTS", 40, ACCENT))
	var profiles_by_id: Dictionary = {}
	for profile in result.get("profiles", []):
		if typeof(profile) == TYPE_DICTIONARY:
			profiles_by_id[String(profile.get("user_id", ""))] = String(profile.get("username", "Player"))
	var applications: Array = result.get("applications", [])
	if applications.is_empty():
		var empty_note := _label(21, Color.WHITE)
		empty_note.text = "There are no power requests yet."
		box.add_child(empty_note)
	for application in applications:
		if typeof(application) != TYPE_DICTIONARY:
			continue
		var app_id := String(application.get("id", ""))
		var user_id := String(application.get("user_id", ""))
		var username := String(profiles_by_id.get(user_id, "Player"))
		var power_id := String(application.get("power_id", ""))
		var power_data: Dictionary = GameManager.POWER_CATALOG.get(power_id, {})
		var app_note := _label(20, Color.WHITE)
		app_note.text = username + " — " + String(power_data.get("name", power_id)) + "\nStatus: " + String(application.get("status", "pending")) + "\n" + String(application.get("review_note", ""))
		box.add_child(app_note)
		if String(application.get("status", "")) == "eligible":
			box.add_child(_button("Approve " + username, func():
				power_review_requested.emit(app_id, username, power_id, "approve")
			, 23, 76.0))
		if String(application.get("status", "")) in ["eligible", "needs_team", "pending"]:
			box.add_child(_button("Decline " + username, func():
				power_review_requested.emit(app_id, username, power_id, "decline")
			, 23, 76.0))
	box.add_child(_button("Back to Power Control", show_power_admin_panel, 24, 80.0))
	call_deferred("_announce_screen_content")


func show_settings() -> void:
	var box := _open_modal("settings")
	box.add_child(_head("SETTINGS", 44, ACCENT))
	var intro := _label(24, Color(0.82, 0.94, 0.9))
	intro.text = "Choose a settings area. Each area has its own screen and a clear way back."
	box.add_child(intro)
	if String(GameManager.settings.get("account_mode", "guest")) != "online":
		box.add_child(_button("Login to an invited account", func(): login_requested.emit(), 27, 88.0))
	box.add_child(_button("Accessibility", show_accessibility_settings, 27, 88.0))
	box.add_child(_button("Gameplay Controls", show_gameplay_controls_settings, 27, 88.0))
	box.add_child(_button("Audio and Comfort", show_audio_settings, 27, 88.0))
	box.add_child(_button("Awards and Achievements", _open_awards, 26, 84.0))
	box.add_child(_button("Credits", _show_game_credits, 26, 84.0))
	box.add_child(_button("Contact Support", _show_contact, 26, 84.0))
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_accessibility_settings() -> void:
	var box := _open_modal("accessibility_settings")
	box.add_child(_head("ACCESSIBILITY", 42, ACCENT))
	var reader_on := _screen_reader_active()
	box.add_child(_button("Turn Game Screen Reader " + ("OFF" if reader_on else "ON"), func():
		GameManager.complete_accessibility_setup(true, not reader_on)
		show_accessibility_settings()
		if not reader_on:
			speak("Game Screen Reader is on. Accessibility settings.", true)
		else:
			DisplayServer.tts_stop()
	, 27, 88.0))
	var reader_note := _label(23, Color.WHITE)
	reader_note.text = "The game reader provides spoken control names and guidance. Android TalkBack remains separate and is never changed by the game."
	box.add_child(reader_note)
	_add_toggle(box, "Keep gameplay in portrait orientation", "gameplay_portrait_mode")
	var orientation_note := _label(20, Color(0.82, 0.9, 0.86))
	orientation_note.text = "Menus always use portrait. Gameplay uses landscape by default, but stays in portrait when the Game Screen Reader is on or when you enable this option."
	box.add_child(orientation_note)
	if bool(GameManager.settings.get("accessibility_enabled", false)):
		var text_label := _label(25, Color.WHITE)
		text_label.text = "Text size"
		box.add_child(text_label)
		var text_slider := HSlider.new()
		text_slider.min_value = 26.0
		text_slider.max_value = 60.0
		text_slider.step = 2.0
		text_slider.value = float(GameManager.settings["text_size"])
		text_slider.custom_minimum_size = Vector2(0, 56)
		text_slider.accessibility_name = "Text size"
		text_slider.value_changed.connect(func(value: float): GameManager.set_setting("text_size", int(value), false))
		text_slider.drag_ended.connect(func(_changed: bool): GameManager.save_game())
		box.add_child(text_slider)
	box.add_child(_button("Screen Reader Tutorial", _open_tutorial_from_menu, 25, 84.0))
	box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_gameplay_controls_settings() -> void:
	var box := _open_modal("gameplay_controls_settings")
	box.add_child(_head("GAMEPLAY CONTROLS", 42, ACCENT))
	var normal := _label(24, Color.WHITE)
	normal.text = "Normal Mode: hold and move the joystick on the left to travel. Tap an action button on the right once to use it."
	box.add_child(normal)
	var reader := _label(24, Color.WHITE)
	reader.text = "Game Screen Reader Mode: the left side has four movement buttons. Single tap Forward, Back, Left or Right. Up moves forward on the vertical Y direction; down moves backward. Repeat single taps for quick steps. The right side has action buttons: tap once to hear the action name, then double tap the same button to activate it."
	box.add_child(reader)
	var navigation := _label(23, Color(0.82, 0.94, 0.9))
	navigation.text = "Menus: swipe up or down to move through controls, then double tap the selected control. During a mission decision, swipe up or down to browse choices and double tap to confirm."
	box.add_child(navigation)
	box.add_child(_button("Open Full Gameplay Tutorial", _open_gameplay_tutorial_from_menu, 25, 84.0))
	box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_audio_settings() -> void:
	var box := _open_modal("audio_settings")
	box.add_child(_head("AUDIO AND COMFORT", 42, ACCENT))
	_add_toggle(box, "Reduce movement and visual effects", "reduce_motion")
	_add_toggle(box, "Optional 3D story scenes", "view_3d")
	_add_toggle(box, "Gentle rest reminders", "rest_cues")
	_add_toggle(box, "Sound and background music", "sound")
	_add_toggle(box, "Vibration feedback", "vibration")
	_add_toggle(box, "Action button vibration", "action_vibration")
	_add_toggle(box, "Warning vibration", "warning_vibration")
	_add_toggle(box, "Story spoken audio", "live_narration_enabled")
	var volume_label := _label(25, Color.WHITE)
	volume_label.text = "Sound volume"
	box.add_child(volume_label)
	var volume_slider := HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.05
	volume_slider.value = float(GameManager.settings["volume"])
	volume_slider.custom_minimum_size = Vector2(0, 56)
	volume_slider.accessibility_name = "Sound volume"
	volume_slider.value_changed.connect(func(value: float): GameManager.set_setting("volume", value, false))
	volume_slider.drag_ended.connect(func(_changed: bool): GameManager.save_game())
	box.add_child(volume_slider)
	var comfort_note := _label(22, Color(0.8, 0.95, 1.0))
	comfort_note.text = "Take regular breaks and stop playing if your eyes or body feel uncomfortable. These options can reduce visual activity but cannot guarantee that screen use will never cause discomfort."
	box.add_child(comfort_note)
	box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	call_deferred("_announce_screen_content")


func _show_information_page(page: String, heading: String, content: String) -> void:
	var box := _open_modal(page)
	box.add_child(_head(heading, 42, ACCENT))
	var body := _label(27, Color.WHITE)
	body.text = content
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(body)
	if page == "contact":
		box.add_child(_button("Email support", func(): OS.shell_open("mailto:kuldeepky538@gmail.com?subject=Jungle%20Survival%20Support"), 26, 84.0))
		box.add_child(_button("Open GitHub support page", func(): OS.shell_open("https://github.com/Kuldeep532/upgraded-rotary-phone/issues"), 26, 84.0))
		box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	else:
		box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func _show_social_media() -> void:
	_show_about()




func _open_awards() -> void:
	var box := _open_modal("awards")
	box.add_child(_head("AWARDS AND ACHIEVEMENTS", 42, ACCENT))
	var intro := _label(25, Color(0.8, 0.95, 1.0))
	intro.text = "Earn these awards by completing journeys and making thoughtful choices."
	box.add_child(intro)
	var names := {
		"first_journey": "First Guardian — complete your first journey",
		"three_star": "Careful Guardian — earn three stars",
		"halfway_guardian": "Forest Friend — complete three journeys",
		"all_journeys": "Guardian of the Forest — complete every journey"
	}
	var unlocked_count := 0
	for key in names:
		var unlocked := bool(GameManager.achievements.get(key, false))
		if unlocked:
			unlocked_count += 1
		var item := _label(26, GOOD if unlocked else Color(0.72, 0.76, 0.78))
		item.text = ("Unlocked: " if unlocked else "Locked: ") + String(names[key])
		box.add_child(item)
	var progress := _label(24, Color.WHITE)
	progress.text = "Awards unlocked: %d of %d" % [unlocked_count, names.size()]
	box.add_child(progress)
	box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	call_deferred("_announce_screen_content")



func _show_game_credits() -> void:
	var box := _open_modal("credits")
	box.add_child(_head("GAME CREDITS", 42, ACCENT))

	var developer := _label(30, GOOD)
	developer.text = "Developer\nKuldeep Kumar Yadav"
	box.add_child(developer)

	box.add_child(HSeparator.new())
	box.add_child(_head("ART AND 3D ASSETS", 30, ACCENT))
	var tree_credit := _label(25, Color.WHITE)
	tree_credit.text = "This work is based on \"Gravel Rally tree pack (27 trees, 3 seasons)\" by deni_spa (Deni S.). Used under the Creative Commons Attribution 4.0 International licence (CC BY 4.0)."
	tree_credit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(tree_credit)
	box.add_child(_button("Open tree pack source and licence", func():
		OS.shell_open("https://sketchfab.com/3d-models/gravel-rally-tree-pack-27-trees-3-seasons-65da19fc1a4449a988f8dbaf2513ae59")
	, 24, 84.0))
	box.add_child(_button("Open creator profile: deni_spa", func():
		OS.shell_open("https://sketchfab.com/deni_spa")
	, 24, 76.0))
	box.add_child(_button("Open CC BY 4.0 licence", func():
		OS.shell_open("https://creativecommons.org/licenses/by/4.0/")
	, 24, 76.0))

	var old_tree_credit := _label(25, Color.WHITE)
	old_tree_credit.text = "Big Old Tree model by iGauravRajput. Sketchfab lists this model under Creative Commons Attribution (CC BY). Credit the creator and link to the original model."
	old_tree_credit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(old_tree_credit)
	box.add_child(_button("Open Big Old Tree source and licence", func():
		OS.shell_open("https://sketchfab.com/3d-models/low-poly-big-old-tree-3d-model-free-0fa336169ce544cd9125cb8103cc228c")
	, 24, 84.0))
	box.add_child(_button("Open creator profile: iGauravRajput", func():
		OS.shell_open("https://sketchfab.com/iGauravRajput")
	, 24, 76.0))
	box.add_child(_button("Open Creative Commons Attribution licence", func():
		OS.shell_open("https://creativecommons.org/licenses/by/4.0/")
	, 24, 76.0))

	var terrain_credit := _label(25, Color.WHITE)
	terrain_credit.text = "This work is based on \"Low Poly Terrain Pack | 750+ Modular Assets\" by Mister Cheese. Used under the Creative Commons Attribution 4.0 International licence (CC BY 4.0)."
	terrain_credit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(terrain_credit)
	box.add_child(_button("Open 750+ Terrain Pack source and licence", func():
		OS.shell_open("https://sketchfab.com/3d-models/low-poly-terrain-pack-750-modular-assets-5628e41aaedf4355bec30fb2f13d8354")
	, 24, 84.0))
	box.add_child(_button("Open creator profile: Mister Cheese", func():
		OS.shell_open("https://sketchfab.com/Mister-Cheese")
	, 24, 76.0))
	box.add_child(_button("Open CC BY 4.0 licence", func():
		OS.shell_open("https://creativecommons.org/licenses/by/4.0/")
	, 24, 76.0))

	var bark_credit := _label(24, Color(0.8, 0.95, 1.0))
	bark_credit.text = "Bark texture scans: Poly Haven — CC0."
	box.add_child(bark_credit)
	box.add_child(_button("Open Poly Haven", func():
		OS.shell_open("https://polyhaven.com/")
	, 24, 76.0))

	box.add_child(HSeparator.new())
	var note := _label(22, Color(0.8, 0.95, 1.0))
	note.text = "Third-party artwork and environment resources are acknowledged here with their creators and licence details."
	box.add_child(note)
	box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	call_deferred("_announce_screen_content")


func _show_privacy_policy() -> void:
	_show_information_page("privacy", "PRIVACY POLICY",
		"Last updated: 27 December 2026\n\nJungle Survival works offline for its main story, local progress and settings. This information stays in the app's storage on your device unless you choose to use an online feature. Clearing app storage or uninstalling the game can permanently remove local progress.\n\nWhen you use an invited online account, the game processes your username, account identifier, assigned character and access status. Your password is handled by Supabase Authentication. If you choose to add them, your full name and recovery email are stored with your private account profile. Online team features also process team membership, invitations, readiness and mission-completion records. Power requests and approved power assignments are linked to the relevant account. Public registration is disabled.\n\nOnline account, team and power services are hosted through Supabase. The connected project is hosted in the Asia-Pacific region. Supabase processes information needed to provide authentication, database and real-time services under its own service terms and privacy practices. The game does not need your contacts or camera for normal play.\n\nMicrophone access is optional and is requested only when you choose push-to-talk in an online team mission. While you hold the microphone control, short live audio packets are sent to your current private team room through Supabase Realtime. The game does not intentionally record or store voice messages. Other team members can hear the live audio and may independently record what they hear. Releasing the control stops transmission; leaving the team closes the voice connection.\n\nLocation access is optional. If you request your current location, the game displays the device-provided location on your phone. The game does not add those coordinates to your online player profile or send them to your team. You can deny location permission and continue playing.\n\nThe game may open external websites or social media services. Those services are operated by others and follow their own privacy policies. The game does not control their data practices.\n\nLocal data can be removed by clearing app storage or uninstalling the game. To request deletion of an online game account and its associated profile or team information, contact support from the Contact Us page. Some records may need to be retained where required for security or legal reasons.\n\nFor privacy questions or data requests, contact kuldeepky538@gmail.com.")


func _show_terms() -> void:
	_show_information_page("terms", "TERMS AND CONDITIONS",
		"Last updated: 27 December 2026\n\nJungle Survival is a fictional adventure game for entertainment, exploration and general learning. Its characters, missions, wildlife encounters and action scenes are fictional. The game is not professional training, and its guidance is not a substitute for emergency services, medical advice, wildlife experts or instructions from local authorities. Never copy a risky action from a game scene. In a real emergency, move to safety and contact the appropriate trained responders.\n\nGuest Mode provides the basic story experience and local progress. Advanced missions, online teams and account-linked powers require an invited account and any required approval or entitlement. Public registration is disabled. Keep your password private and do not use another player's account without permission. Access to advanced features may be suspended if account security or fair play is compromised.\n\nCombat is designed as stylised defensive action to protect people, companions and the environment. Do not use the game to encourage real-world violence, harassment, threats or harm to peaceful wildlife. Treat other players respectfully. Do not share passwords, private addresses or sensitive information in team chat.\n\nPush-to-talk voice chat is optional. You control when your microphone transmits, but other team members can hear and may independently record live audio. Do not transmit private or sensitive information. You are responsible for having permission to use the microphone and for following applicable laws.\n\nDo not attempt to break into accounts, bypass access controls, exploit online services, disrupt other players or misuse the game. The developer may restrict online access where needed to protect players, accounts or the service.\n\nYour local progress and settings are stored on your device. Online account, team and power information is processed by the game's service providers when you use those features. Clearing app storage or uninstalling the game may remove local progress. External links are provided for convenience; their content and availability are controlled by their owners.\n\nThe game is provided as available. Features may change, be unavailable on some devices or require an internet connection. You are responsible for using the game in a way that is appropriate for your age, health and surroundings. Do not play while driving, crossing roads or doing anything that requires your full attention. Take breaks and stop if you feel discomfort.\n\nThese terms apply subject to applicable law. For questions, contact kuldeepky538@gmail.com.")


func _show_about() -> void:
	var box := _open_modal("about")
	box.add_child(_head("ABOUT US", 42, ACCENT))
	var intro := _label(26, Color.WHITE)
	intro.text = "Jungle Survival is a story-led, open-ended nature adventure. Explore a living world, discover changing environments, protect wildlife, help people and make thoughtful choices. The original story campaign and Endless Adventure are designed to reward curiosity, teamwork and careful decisions."
	box.add_child(intro)
	var features := _label(24, Color(0.82, 0.94, 0.9))
	features.text = "Explore forests and new regions. Meet animals and discover habitats. Complete story journeys and evolving survival missions. Play alone or join invited friends in team adventures. Use spoken guidance, clear controls, adjustable text and reduced-motion options."
	box.add_child(features)
	var creator := _label(25, GOOD)
	creator.text = "Created by Kuldeep Kumar Yadav\nIndependent game developer"
	box.add_child(creator)
	box.add_child(HSeparator.new())
	box.add_child(_head("CONNECT", 30, ACCENT))
	var links := [
		["Instagram", "https://www.instagram.com/_kuldeep_kumar_yadav?gwpx=bG83bDFlazllYXZn"],
		["LinkedIn", "https://www.linkedin.com/in/kuldeep-kumar-yadav-36042421b?utm_source=share_via&utm_content=profile&utm_medium=member_android"],
		["Discord Community", "https://discord.gg/8yNMps5g"],
		["Reddit", "https://www.reddit.com/u/kuldeep839/s/GotxpSJeCa"],
		["Facebook", "https://www.facebook.com/share/1GD7x52DNn/"]
	]
	for item in links:
		var link_title: String = String(item[0])
		var link_url: String = String(item[1])
		box.add_child(_button("Open " + link_title, _open_social_link.bind(link_url), 25, 78.0))
	box.add_child(_button("Contact Support", _show_contact, 25, 80.0))
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func _open_social_link(url: String) -> void:
	OS.shell_open(url)


func _show_contact() -> void:
	_show_information_page("contact", "CONTACT US",
		"Need help, want to report a problem or share a suggestion? Contact the game support address or open the project's support page. Please do not include passwords or private personal information in a support message.")

func show_accessibility_setup() -> void:
	var box := _open_modal("welcome")
	box.add_child(_head("WELCOME TO JUNGLE SURVIVAL", 42, ACCENT))
	var intro := _label(28, Color.WHITE)
	intro.text = "Welcome. Choose Keep Screen Reader ON for spoken controls and guided movement. Android TalkBack remains independent and is never switched off by the game. You can change this setting later in Profile."
	box.add_child(intro)
	var keep_reader := _button("Keep Screen Reader ON", _enable_screen_reader_from_welcome, 28, 104.0)
	keep_reader.accessibility_name = "Keep Screen Reader On"
	keep_reader.accessibility_description = "Enable spoken game controls and movement guidance. Android TalkBack remains independent."
	box.add_child(keep_reader)
	var disable_reader := _button("Disable Screen Reader", _continue_in_normal_mode, 28, 104.0)
	disable_reader.accessibility_name = "Disable Screen Reader"
	disable_reader.accessibility_description = "Turn off the game's built-in spoken screen reader. Android TalkBack will not be changed."
	box.add_child(disable_reader)
	box.add_child(_button("Enter Name", _enter_name_from_welcome, 30, 104.0))
	# Focus the spoken-guidance choice first; players can still select normal mode.
	call_deferred("_focus_setup_reader_choice", keep_reader)
	call_deferred("_announce_welcome_screen")


func _focus_setup_reader_choice(control: Control) -> void:
	if control != null and control.is_visible_in_tree():
		control.grab_focus()


func _announce_welcome_screen() -> void:
	_speak_system_voice("Welcome to Jungle Survival. The game's built-in screen reader can be enabled for spoken controls. Choose Keep Screen Reader On for spoken gameplay guidance, Disable Screen Reader for normal touch controls, or Enter Name to continue setup.", 0.82)


func _continue_in_normal_mode() -> void:
	GameManager.complete_accessibility_setup(false, false)
	close_modal()
	if not GameManager.has_selected_avatar():
		show_avatar_setup(true)
	else:
		show_menu(false)


func _enable_screen_reader_from_welcome() -> void:
	GameManager.complete_accessibility_setup(true, true)
	close_modal()
	if not GameManager.has_selected_avatar():
		show_avatar_setup(true)
	else:
		show_menu(false)
	call_deferred("_announce_screen_content")


func _enter_name_from_welcome() -> void:
	GameManager.set_setting("setup_completed", true)
	close_modal()
	show_avatar_setup(true)


func _finish_accessibility_setup(accessibility_on: bool, voice_on: bool) -> void:
	GameManager.complete_accessibility_setup(accessibility_on, voice_on)
	close_modal()
	if not GameManager.has_selected_avatar():
		show_avatar_setup(true)
	else:
		show_menu(_in_story)



func _open_tutorial_from_menu() -> void:
	_tutorial_return_to_setup = false
	_tutorial_step = 0
	show_screen_reader_tutorial()


func _open_tutorial_from_setup() -> void:
	_tutorial_return_to_setup = true
	_tutorial_step = 0
	show_screen_reader_tutorial()


func show_screen_reader_tutorial() -> void:
	var box := _open_modal("screen_reader_tutorial")
	var page: Dictionary = SCREEN_READER_TUTORIAL[_tutorial_step]
	box.add_child(_head("SCREEN READER TUTORIAL", 40, ACCENT))
	var progress := _label(24, Color(0.8, 0.95, 1.0))
	progress.text = "Lesson %d of %d" % [_tutorial_step + 1, SCREEN_READER_TUTORIAL.size()]
	box.add_child(progress)
	box.add_child(_head(String(page["title"]), 34, GOOD))
	var body := _label(28, Color.WHITE)
	body.text = String(page["body"])
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(body)
	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 10)
	box.add_child(navigation)
	var previous := _button("Previous lesson", _tutorial_previous, 24, 88.0)
	previous.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	previous.disabled = _tutorial_step == 0
	navigation.add_child(previous)
	var next := _button("Next lesson", _tutorial_next, 24, 88.0)
	next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next.disabled = _tutorial_step >= SCREEN_READER_TUTORIAL.size() - 1
	navigation.add_child(next)
	box.add_child(_button("Close tutorial", _tutorial_back, 26, 84.0))
	call_deferred("_announce_screen_content")


func _tutorial_previous() -> void:
	_tutorial_step = maxi(0, _tutorial_step - 1)
	show_screen_reader_tutorial()


func _tutorial_next() -> void:
	_tutorial_step = mini(SCREEN_READER_TUTORIAL.size() - 1, _tutorial_step + 1)
	show_screen_reader_tutorial()


func _tutorial_back() -> void:
	GameManager.set_setting("screen_reader_intro_seen", true)
	if _tutorial_return_to_setup:
		show_accessibility_setup()
	else:
		show_menu(_in_story)


func show_gameplay_tutorial(story_index: int) -> void:
	var box := _open_modal("gameplay_tutorial")
	box.add_child(_head("GAMEPLAY CONTROLS", 42, ACCENT))
	var body := _label(30, Color.WHITE)
	body.text = "Explore the full-screen 3D world. In normal mode, hold and move the joystick on the left to travel, then tap an action on the right once. In Game Screen Reader Mode, the left side shows four movement buttons: single tap Move Forward, Move Back, Move Left or Move Right. Up moves forward on the vertical Y direction; down moves backward. Repeat single taps quickly to take consecutive steps. On the right side, tap an action once to hear its name, then double tap that same action to activate it. Mission choices also use double tap. Walk toward the glowing gold mission marker; choices open automatically when you arrive. Movement and action controls stay in separate areas to prevent accidental actions. Android TalkBack remains available independently. For reliable gameplay gestures, use either Android TalkBack or the built-in Game Screen Reader at a time. Four-finger left turns the built-in reader off, right opens exit confirmation, down opens Quick Actions, and up reads the Mission Guide. The Android hardware Back button opens the game's back confirmation."
	box.add_child(body)
	if story_index >= 0:
		box.add_child(_button("Start game", func():
			close_modal()
			gameplay_tutorial_start_requested.emit(story_index)
		, 28, 96.0))
		box.add_child(_button("Close tutorial and start game", func():
			close_modal()
			gameplay_tutorial_start_requested.emit(story_index)
		, 26, 84.0))
	else:
		box.add_child(_button("Close tutorial", func(): show_menu(_in_story), 26, 84.0))
	call_deferred("_announce_screen_content")


func _open_after_game_tutorial() -> void:
	_open_tutorial_from_menu()


func _resume_saved_journey() -> void:
	var checkpoint: Dictionary = GameManager.get_journey_checkpoint()
	var index: int = int(checkpoint.get("story_index", -1))
	if index >= 0 and index < StoryData.count():
		close_modal()
		story_chosen.emit(index)


func _open_gameplay_tutorial_from_menu() -> void:
	show_gameplay_tutorial(-1)

func show_avatar_setup(_first_time: bool = false) -> void:
	show_name_setup()


func _select_setup_avatar(value: String, status: Label) -> void:
	var avatar_id := GameManager.normalize_avatar_id(value)
	if avatar_id.is_empty():
		announce_action("Please choose one of the available characters.")
		return
	GameManager.set_setting("avatar", avatar_id, false)
	var data := GameManager.get_avatar_data(avatar_id)
	if status != null:
		status.text = "Selected: " + String(data.get("name", "Character")) + " — " + String(data.get("role", ""))
	_refresh_avatar_preview(avatar_id)
	announce_action(status.text if status != null else "Character selected.")


func _build_avatar_preview(parent: VBoxContainer, avatar_id: String) -> void:
	_avatar_preview_heading = _label(22, Color(0.8, 0.95, 1.0))
	var data := GameManager.get_avatar_data(avatar_id)
	_avatar_preview_heading.text = "3D character preview: " + String(data.get("name", "Arjun"))
	parent.add_child(_avatar_preview_heading)
	var preview_container := SubViewportContainer.new()
	preview_container.name = "AvatarPreviewContainer"
	preview_container.stretch = true
	preview_container.custom_minimum_size = Vector2(0, 280)
	preview_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(preview_container)
	_avatar_preview_viewport = SubViewport.new()
	_avatar_preview_viewport.name = "AvatarPreviewViewport"
	_avatar_preview_viewport.size = Vector2i(720, 420)
	_avatar_preview_viewport.own_world_3d = true
	_avatar_preview_viewport.transparent_bg = false
	_avatar_preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	preview_container.add_child(_avatar_preview_viewport)
	var environment := WorldEnvironment.new()
	var world_environment := Environment.new()
	world_environment.background_mode = Environment.BG_COLOR
	world_environment.background_color = Color(0.025, 0.07, 0.06)
	world_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world_environment.ambient_light_color = Color(0.78, 0.84, 0.9)
	world_environment.ambient_light_energy = 0.85
	environment.environment = world_environment
	_avatar_preview_viewport.add_child(environment)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-32.0, -28.0, 0.0)
	key_light.light_energy = 1.25
	_avatar_preview_viewport.add_child(key_light)
	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(2.0, 2.4, 2.2)
	fill_light.light_energy = 0.55
	fill_light.omni_range = 8.0
	_avatar_preview_viewport.add_child(fill_light)
	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 1.35, 4.7)
	camera.fov = 34.0
	camera.current = true
	camera.look_at(Vector3(0.0, 1.05, 0.0), Vector3.UP)
	_avatar_preview_viewport.add_child(camera)
	_refresh_avatar_preview(avatar_id)


func _refresh_avatar_preview(avatar_id: String) -> void:
	if _avatar_preview_viewport == null or not is_instance_valid(_avatar_preview_viewport):
		return
	var preview_data := GameManager.get_avatar_data(avatar_id)
	if is_instance_valid(_avatar_preview_heading):
		_avatar_preview_heading.text = "3D character preview: " + String(preview_data.get("name", "Character"))
	if is_instance_valid(_avatar_preview):
		_avatar_preview.queue_free()
	_avatar_preview = ProceduralRanger.new()
	_avatar_preview.name = "SelectedAvatarPreview"
	_avatar_preview_viewport.add_child(_avatar_preview)
	_avatar_preview.build(avatar_id)
	_avatar_preview.position = Vector3(0.0, 0.0, 0.0)
	_avatar_preview.rotation.y = 0.12


func _continue_to_name_setup() -> void:
	if not GameManager.has_selected_avatar():
		announce_action("Please select a character first.")
		return
	show_name_setup()


func show_name_setup() -> void:
	var box := _open_modal("profile_name")
	box.add_child(_head("YOUR PLAYER NAME", 44, ACCENT))
	var intro := _label(26, Color.WHITE)
	intro.text = "Choose the player name that will appear in mission briefings and story dialogue."
	box.add_child(intro)
	var name_input := LineEdit.new()
	name_input.placeholder_text = "Enter your name"
	name_input.accessibility_name = "Your player name"
	name_input.accessibility_description = "Enter the name you want your selected character to use."
	name_input.text = String(GameManager.settings.get("player_name", ""))
	name_input.custom_minimum_size = Vector2(0, 76)
	name_input.add_theme_font_size_override("font_size", 28)
	name_input.focus_mode = Control.FOCUS_ALL
	box.add_child(name_input)
	if bool(GameManager.settings.get("setup_completed", false)):
		box.add_child(_button("Back to menu", func(): show_menu(false), 26, 88.0))
	box.add_child(_button("Save profile and continue", _continue_profile_setup.bind(name_input), 30, 100.0))
	call_deferred("_announce_screen_content")


func _continue_profile_setup(name_input: LineEdit) -> void:
	GameManager.set_setting("player_name", name_input.text.strip_edges(), false)
	GameManager.set_setting("setup_completed", true, false)
	GameManager.save_game()
	var selected_avatar := String(GameManager.settings.get("avatar", "arjun"))
	close_modal()
	avatar_selected.emit(selected_avatar)
	show_menu(false)


func _choose_avatar(value: String, name_input: LineEdit = null, screen_reader_option: CheckBox = null) -> void:
	var avatar_id := GameManager.normalize_avatar_id(value)
	if avatar_id.is_empty():
		avatar_id = "arjun"
	GameManager.set_setting("avatar", avatar_id, false)
	if name_input != null:
		GameManager.set_setting("player_name", name_input.text.strip_edges(), false)
	if screen_reader_option != null:
		GameManager.complete_accessibility_setup(screen_reader_option.button_pressed, screen_reader_option.button_pressed)
	GameManager.save_game()
	close_modal()
	avatar_selected.emit(avatar_id)
	show_menu(_in_story)


func _on_story_button(index: int) -> void:
	close_modal()
	story_chosen.emit(index)


func _on_erase(btn: Button) -> void:
	if not _erase_armed:
		_erase_armed = true
		btn.text = "Tap again to erase saved progress"
		return
	GameManager.reset_progress()
	show_menu(_in_story)


func show_failure(result: Dictionary) -> void:
	_in_story = false
	var box := _open_modal("decision_failure")
	var setback := String(result.get("failure_kind", "critical")) == "setback"
	var heading := "DEFEAT — OPERATION ENDED" if not setback else "MISSION SETBACK — RECOVER AND RETRY"
	box.add_child(_head(heading, 44, ACCENT))
	box.add_child(_head(String(result.get("title", "Forest journey")), 32, GOOD))
	var decision := _label(27, Color.WHITE)
	decision.text = "Your decision: " + String(result.get("decision", ""))
	box.add_child(decision)
	var consequence := _label(27, Color.WHITE)
	consequence.text = String(result.get("consequence", "The team returns to a safe point. You can retry this level or return to the main menu."))
	box.add_child(consequence)
	var lesson := _label(28, Color(0.8, 0.95, 1.0))
	lesson.text = "REAL-LIFE LESSON\n" + String(result.get("lesson", "Pause, check the situation and ask trained people for help."))
	box.add_child(lesson)
	if String(result.get("failure_kind", "")) == "survival":
		box.add_child(_button("Retry Survival Mission", _on_next, 28, 96.0))
	else:
		var retry_level := clampi(int(result.get("level_number", 1)) - 1, 0, StoryData.count() - 1)
		box.add_child(_button("Retry this level from the beginning", func():
			close_modal()
			story_chosen.emit(retry_level)
		, 28, 96.0))
	box.add_child(_button("Return to main menu", func(): show_menu(false), 26, 84.0))
	call_deferred("_announce_screen_content")


func show_summary(r: Dictionary) -> void:
	_in_story = false
	var box := _open_modal("summary")
	box.add_child(_head("VICTORY — SURVIVAL COMPLETE" if bool(r.get("fresh_adventure", false)) else "VICTORY — STORY COMPLETE", 46, GOOD))
	box.add_child(_head(String(r.get("title", "")), 34, ACCENT))
	var stars: int = int(r.get("stars", 1))
	var body := _label(30, Color.WHITE)
	body.text = ("Mission performance: %d%%  (%s%s)\nMission time: %s\nHelpful hints used: %d" if bool(r.get("fresh_adventure", false)) else "Safety skills learned: %d%%  (%s%s)\nJourney time: %s\nHelpful hints used: %d") % [
		int(r.get("score", 0)), "*".repeat(stars), "-".repeat(3 - stars),
		GameManager.format_time(float(r.get("time", 0.0))),
		int(r.get("tips", 0))]
	if bool(r.get("fresh_adventure", false)):
		var progress: Dictionary = r.get("survival_progress", {})
		body.text += "\nSurvival points earned: %d\nTotal survival score: %d\nSurvival Level: %d\nMissions to next level: %d" % [int(progress.get("earned", 0)), GameManager.survival_score, GameManager.get_survival_level(), GameManager.get_survival_score_to_next_level()]
	box.add_child(body)
	var fact := _label(28, Color(0.8, 0.95, 1.0))
	fact.text = "Nature note: " + String(r.get("fact", ""))
	box.add_child(fact)
	var learning_card := String(r.get("learning_card", "")).strip_edges()
	if not learning_card.is_empty():
		var lesson := _label(30, GOOD)
		lesson.text = "What you learned: " + learning_card
		box.add_child(lesson)
	var completion_prompt := String(r.get("completion_prompt", "")).strip_edges()
	if not completion_prompt.is_empty():
		var next_step := _label(27, Color(0.8, 0.95, 1.0))
		next_step.text = completion_prompt
		box.add_child(next_step)
	var unlocked: Array = r.get("new_achievements", [])
	if not unlocked.is_empty():
		var award := _label(28, GOOD)
		award.text = "New achievement unlocked:\n" + "\n".join(PackedStringArray(unlocked))
		box.add_child(award)
	if bool(r.get("all_done", false)):
		var fin := _label(32, GOOD)
		fin.text = "You finished all eight original stories. Endless survival missions remain available."
		box.add_child(fin)
		box.add_child(_button("Continue to Endless Survival", _on_next, 28, 96.0))
	elif bool(r.get("fresh_adventure", false)):
		box.add_child(_button("Next Survival Mission", _on_next, 28, 96.0))
	if not bool(r.get("fresh_adventure", false)) and int(r.get("next_index", -1)) >= 0:
		var next_note := _label(25, Color(0.8, 0.95, 1.0))
		next_note.text = "The next level will start automatically in 20 seconds. You can continue sooner."
		box.add_child(next_note)
		box.add_child(_button("Continue now", _on_next, 28, 100.0))
		_summary_auto_advance = create_tween()
		_summary_auto_advance.tween_interval(20.0)
		_summary_auto_advance.tween_callback(func():
			if _modal_kind == "summary":
				_on_next()
		)
	box.add_child(_button("Replay this level", _on_replay, 24, 84.0))

	call_deferred("_announce_screen_content")

func _on_next() -> void:
	close_modal()
	next_story_requested.emit()


func _on_replay() -> void:
	close_modal()
	replay_requested.emit()



func _on_choice(index: int) -> void:
	if _blocked:
		return
	_decision_active = false
	action_prompt_changed.emit(false)
	_choices.visible = false
	_choices_panel.visible = false
	_movement_controls.visible = _in_story
	choice_selected.emit(index)


# ------------------------------------------------------------ keyboard fallback

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var k: InputEventKey = event
	if not k.pressed or k.echo:
		return
	match k.keycode:
		KEY_M, KEY_ESCAPE:
			toggle_menu()

func get_current_team_id() -> String:
	return _team_current_id


func set_team_voice_available(value: bool) -> void:
	_team_voice_available = value
	if not value:
		_team_voice_transmitting = false
	if _team_voice_button != null:
		_team_voice_button.visible = value and _in_story and not _decision_active
		_team_voice_button.text = "HOLD TO TALK"
		_team_voice_button.accessibility_name = "Team microphone, muted"
		_team_voice_button.accessibility_description = "Press and hold to speak to your online team. Release to mute. In screen reader mode, double tap to turn the microphone on or off."


func set_team_voice_status(message: String, ready: bool, transmitting: bool) -> void:
	_team_voice_transmitting = transmitting
	if _team_voice_button == null:
		return
	_team_voice_button.text = "MIC: LIVE" if transmitting else ("HOLD TO TALK" if ready else "MIC: CONNECTING")
	_team_voice_button.accessibility_name = "Team microphone, transmitting" if transmitting else ("Team microphone, muted" if ready else "Team microphone, connecting")
	_team_voice_button.accessibility_description = message


func set_team_access_token(token: String) -> void:
	_team_access_token = token
	_marriage_token = token
	if _team_access_token.is_empty():
		_team_poll_timer.stop()
		return
	_team_poll_timer.start()
	_poll_team_status()
	_send_marriage_presence()


func show_connections_screen_for_tab(tab_name: String) -> void:
	_connections_tab = "following" if tab_name == "following" else "followers"
	show_connections_screen()
	_render_connections_tab()


func show_connections_screen() -> void:
	var box := _open_modal("connections")
	box.add_child(_head("ADD CONNECTIONS", 38, ACCENT))
	var note := _label(21, Color.WHITE)
	note.text = "Choose a player, choose how you know each other, then tap Add Connection. You can follow back separately. Basic solo play stays open to everyone."
	box.add_child(note)
	_connection_status_label = _label(20, GOOD)
	_connection_status_label.text = "Search for a player's game name."
	box.add_child(_connection_status_label)
	_connection_search_input = LineEdit.new()
	_connection_search_input.placeholder_text = "Type a player's game name"
	_connection_search_input.accessibility_name = "Search for a player by game name"
	_connection_search_input.custom_minimum_size = Vector2(0, 76)
	_connection_search_input.add_theme_font_size_override("font_size", 24)
	box.add_child(_connection_search_input)
	box.add_child(_button("FIND PLAYER", func():
		var query := _connection_search_input.text.strip_edges()
		if query.length() < 2:
			_connection_status_label.text = "Type at least two letters of the player's game name."
			return
		_marriage_request("search_players", {"query": query})
	, 24, 78.0))
	var choose_label := _label(21, Color.WHITE)
	choose_label.text = "Choose the player"
	box.add_child(choose_label)
	_connection_name_picker = OptionButton.new()
	_connection_name_picker.custom_minimum_size = Vector2(0, 76)
	_connection_name_picker.accessibility_name = "Choose a player"
	_connection_name_picker.add_item("Search for a player first")
	box.add_child(_connection_name_picker)
	var relation_label := _label(21, Color.WHITE)
	relation_label.text = "Choose your relationship"
	box.add_child(relation_label)
	var relation := OptionButton.new()
	var relation_names := ["Friend", "Brother", "Sister", "Father", "Mother", "Son", "Daughter", "Parent", "Child", "Spouse", "Grandfather", "Grandmother", "Grandchild", "Other"]
	for item in relation_names:
		relation.add_item(item)
	relation.custom_minimum_size = Vector2(0, 76)
	relation.accessibility_name = "Choose your relationship"
	box.add_child(relation)
	box.add_child(_button("ADD CONNECTION", func():
		if _connection_name_picker.item_count == 0 or _connection_name_picker.selected < 0 or _connection_name_picker.get_item_text(_connection_name_picker.selected) == "Search for a player first" or _connection_name_picker.get_item_text(_connection_name_picker.selected) == "No players found":
			_connection_status_label.text = "Find and choose a player first."
			return
		var selected_name := _connection_name_picker.get_item_text(_connection_name_picker.selected)
		_marriage_request("follow_player", {"username": selected_name, "relationship_type": relation.get_item_text(relation.selected)})
	, 25, 88.0))
	var tabs := HBoxContainer.new()
	var followers_tab := _button("FOLLOWERS", func(): _connections_tab = "followers"; _render_connections_tab(), 22, 76.0)
	var following_tab := _button("FOLLOWING", func(): _connections_tab = "following"; _render_connections_tab(), 22, 76.0)
	tabs.add_child(followers_tab)
	tabs.add_child(following_tab)
	box.add_child(tabs)
	box.add_child(_button("REFRESH LIST", func(): _marriage_request("connections"), 23, 78.0))
	_marriage_results = VBoxContainer.new()
	_marriage_results.add_theme_constant_override("separation", 10)
	box.add_child(_marriage_results)
	box.add_child(_button("BACK TO PROFILE", show_profile, 24, 78.0))
	if _marriage_token.is_empty():
		_connection_status_label.text = "Sign in to find and add online players. Guest play remains available."
	else:
		_marriage_request("connections")
	call_deferred("_announce_screen_content")


func _render_connections_tab() -> void:
	if not is_instance_valid(_marriage_results):
		return
	for child in _marriage_results.get_children():
		child.queue_free()
	var is_following_tab := _connections_tab == "following"
	var heading := _label(24, ACCENT)
	heading.text = "FOLLOWING" if is_following_tab else "FOLLOWERS"
	_marriage_results.add_child(heading)
	var count := 0
	for connection in _connections_data.get("connections", []):
		var visible := bool(connection.get("following", false)) if is_following_tab else bool(connection.get("followed_by", false))
		if visible:
			count += 1
			var item := _label(22, Color.WHITE)
			item.text = String(connection.get("username", "Player")) + " — " + String(connection.get("relationship_type", "Connection"))
			_marriage_results.add_child(item)
	if count == 0:
		var empty := _label(21, Color(0.8, 0.85, 0.9))
		empty.text = "You are not following anyone yet." if is_following_tab else "You do not have followers yet."
		_marriage_results.add_child(empty)


func show_marriage_screen(access_token: String = "") -> void:
	_marriage_token = access_token
	var box := _open_modal("marriage")
	box.add_child(_head("MARRIAGE AND WEDDING", 42, ACCENT))
	var intro := _label(22, Color.WHITE)
	intro.text = "An optional, family-friendly Hindu wedding ceremony for two players. Both players must agree independently. This is an in-game celebration, not a legal marriage or a real-world commitment. No private contact details are needed."
	box.add_child(intro)
	_marriage_status_label = _label(22, GOOD)
	_marriage_status_label.text = "Checking your wedding invitations…"
	box.add_child(_marriage_status_label)
	if _marriage_token.is_empty():
		_marriage_status_label.text = "Sign in with an invited online account to send or accept a wedding proposal. Guest mode can still enjoy every other part of the game."
		box.add_child(_button("Back to Profile", show_profile, 25, 82.0))
		call_deferred("_announce_screen_content")
		return
	var username_label := _label(22, Color.WHITE)
	username_label.text = "Player username"
	box.add_child(username_label)
	var target := LineEdit.new()
	target.placeholder_text = "Enter the other player's username"
	target.accessibility_name = "Other player's username"
	target.custom_minimum_size = Vector2(0, 72)
	target.add_theme_font_size_override("font_size", 25)
	box.add_child(target)
	box.add_child(_button("FIRST STORY WEDDING WITH NIHARIKA", func(): _marriage_request("story_marriage_status"), 24, 84.0))
	box.add_child(_button("CREATE OUR STORY WEDDING", func(): _marriage_request("story_marriage_start"), 23, 78.0))
	box.add_child(_button("SEND WEDDING PROPOSAL", func():
		var name := target.text.strip_edges()
		if name.length() < 3:
			_marriage_status_label.text = "Enter a valid player username first."
			return
		_marriage_request("propose", {"username": name})
	, 24, 82.0))
	box.add_child(_button("REFRESH WEDDING INVITATIONS", func(): _marriage_request("status"), 23, 76.0))
	_marriage_results = VBoxContainer.new()
	_marriage_results.add_theme_constant_override("separation", 12)
	box.add_child(_marriage_results)
	box.add_child(_button("Back to Profile", show_profile, 24, 78.0))
	_marriage_request("status")
	call_deferred("_announce_screen_content")


func _send_marriage_presence() -> void:
	if not _marriage_token.is_empty() and not _marriage_busy:
		_marriage_request("presence")


func _marriage_request(action: String, payload: Dictionary = {}) -> void:
	if _marriage_busy or _marriage_token.is_empty() or not is_instance_valid(_marriage_http):
		return
	_marriage_busy = true
	_marriage_action = action
	var data := payload.duplicate(true)
	data["action"] = action
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"apikey: sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3",
		"Authorization: Bearer " + _marriage_token
	])
	var error := _marriage_http.request("https://cpbwiarqlvtlnwbkmpws.supabase.co/functions/v1/jungle-marriage", headers, HTTPClient.METHOD_POST, JSON.stringify(data))
	if error != OK:
		_marriage_busy = false
		if is_instance_valid(_marriage_status_label):
			_marriage_status_label.text = "Could not connect to the wedding service. Check your internet connection and try again."


func _on_marriage_request_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_marriage_busy = false
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if response_code < 200 or response_code >= 300 or typeof(parsed) != TYPE_DICTIONARY:
		if is_instance_valid(_marriage_status_label) and _modal_kind == "marriage":
			var error_key := String(parsed.get("error", "")) if typeof(parsed) == TYPE_DICTIONARY else ""
			var friendly := {
				"PLAYER_NOT_FOUND": "That player could not be found. Check the username and try again.",
				"PLAYER_ALREADY_MARRIED": "One of these players already has an active in-game marriage.",
				"PROPOSAL_ALREADY_PENDING": "A wedding proposal is already waiting for a response.",
				"PROPOSAL_NOT_AVAILABLE": "That proposal is no longer available.",
				"SIGN_IN_REQUIRED": "Your online session has expired. Please sign in again.",
				"CEREMONY_TOO_SHORT": "Please complete the wedding rituals before ending the ceremony.",
				"CONNECTION_REQUIRED": "Add this player in Profile > Add Connections before sending a wedding proposal."
			}
			_marriage_status_label.text = String(friendly.get(error_key, "The wedding request could not be completed. Please try again."))
		return
	var data: Dictionary = parsed
	match _marriage_action:
		"presence":
			return
		"story_invitations":
			if is_instance_valid(_marriage_results):
				var invitation_heading := _label(23, ACCENT)
				invitation_heading.text = "STORY WEDDING INVITATIONS"
				_marriage_results.add_child(invitation_heading)
				for invitation in data.get("invitations", []):
					var invitation_id := String(invitation.get("story_marriage_id", ""))
					var invitation_text := _label(20, Color.WHITE)
					invitation_text.text = "You are invited to witness a story wedding. This is a fictional game-character ceremony."
					_marriage_results.add_child(invitation_text)
					_marriage_results.add_child(_button("Send Story Wedding Blessing", func(): _marriage_request("story_bless", {"marriage_id": invitation_id}), 21, 72.0))
				if data.get("invitations", []).is_empty():
					var no_invites := _label(20, Color(0.8, 0.85, 0.9))
					no_invites.text = "No story wedding invitations right now."
					_marriage_results.add_child(no_invites)
		"story_bless":
			if is_instance_valid(_marriage_status_label): _marriage_status_label.text = "Your blessing has been sent to the story wedding."
			_marriage_request("story_invitations")
		"story_marriage_start":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "Your fictional story wedding has been created. This partner is a game character, not a real player."
			_marriage_request("story_marriage_status")
		"story_marriage_status":
			if is_instance_valid(_marriage_status_label):
				var story_marriage: Dictionary = data.get("marriage", {})
				_marriage_status_label.text = "Niharika is a fictional story character, not a real player. Wedding status: " + String(story_marriage.get("status", "not started")) + ". Ritual stages: " + str(int(story_marriage.get("ceremony_step", 0))) + " of 7."
			if is_instance_valid(_marriage_results):
				for child in _marriage_results.get_children(): child.queue_free()
				var story_marriage: Dictionary = data.get("marriage", {})
				if story_marriage.is_empty():
					var no_story_wedding := _label(20, Color(0.8, 0.85, 0.9))
					no_story_wedding.text = "No story wedding has been created yet. Niharika is a fictional character with no login or password."
					_marriage_results.add_child(no_story_wedding)
				else:
					var story_id := String(story_marriage.get("id", ""))
					var story_state := String(story_marriage.get("status", ""))
					var story_step := int(story_marriage.get("ceremony_step", 0))
					if story_state == "scheduled":
						_marriage_results.add_child(_button("Begin First Hindu Wedding", func(): _marriage_request("story_marriage_begin", {"marriage_id": story_id}), 22, 76.0))
					elif story_state == "live" and story_step < 7:
						_marriage_results.add_child(_button("Continue Wedding Ritual %d of 7" % (story_step + 1), func(): _marriage_request("story_marriage_advance", {"marriage_id": story_id}), 22, 76.0))
					elif story_state == "live":
						_marriage_results.add_child(_button("Complete First Story Wedding", func(): _marriage_request("story_marriage_complete", {"marriage_id": story_id}), 22, 76.0))
					var blessings := _label(20, GOOD)
					blessings.text = "Guest blessings received: %d" % int(data.get("blessings", 0))
					_marriage_results.add_child(blessings)
		"story_marriage_begin":
			if is_instance_valid(_marriage_status_label): _marriage_status_label.text = "The first story wedding has begun. Continue the seven Hindu wedding stages."
			_marriage_request("story_marriage_status")
		"story_marriage_advance":
			if is_instance_valid(_marriage_status_label): _marriage_status_label.text = "The next Hindu wedding ritual has been completed."
			_marriage_request("story_marriage_status")
		"story_marriage_complete":
			if is_instance_valid(_marriage_status_label): _marriage_status_label.text = "Your in-game story wedding with Niharika is complete."
			_marriage_request("story_marriage_status")
		"follow_player":
			if is_instance_valid(_connection_status_label): _connection_status_label.text = "Connection added. You can now invite this player to shared activities."
			_marriage_request("connections")
		"search_players":
			if is_instance_valid(_connection_name_picker):
				_connection_name_picker.clear()
				for player in data.get("players", []):
					_connection_name_picker.add_item(String(player.get("username", "")))
				if _connection_name_picker.item_count == 0:
					_connection_name_picker.add_item("No players found")
				if is_instance_valid(_connection_status_label):
					_connection_status_label.text = "Choose a name from the list, then choose your relationship."
		"update_bio":
			if is_instance_valid(_connection_status_label):
				_connection_status_label.text = "Your introduction has been saved."
		"connections":
			_connections_data = data.duplicate(true)
			_render_connections_tab()
		"propose":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "Your proposal has been sent. The other player must accept it before a wedding can be scheduled."
			_marriage_request("status")
		"respond":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "The proposal response has been saved."
			_marriage_request("status")
		"start_ceremony":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "The wedding has begun. Online players were invited. Complete the seven ceremony stages together."
			_marriage_request("status")
		"advance_stage":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "The next wedding ritual has been completed together."
			_marriage_request("status")
		"complete_ceremony":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "The Hindu wedding ceremony has been completed in the game. May the couple's journey be filled with kindness and respect."
			_marriage_request("status")
		"bless":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "Your blessing has been sent."
			_marriage_request("status")
		"view":
			if is_instance_valid(_marriage_status_label):
				var wedding: Dictionary = data.get("marriage", {})
				_marriage_status_label.text = "Wedding ceremony status: " + String(wedding.get("status", "unknown")) + ". Ritual stages completed: " + str(int(wedding.get("ceremony_step", 0))) + " of 7. Blessings received: " + str(int(data.get("blessings", 0))) + ". Opening the wedding hall."
			ceremony_hall_requested.emit("wedding")
			_marriage_request("status")
		"status":
			_render_marriage_status(data)
			_marriage_request("story_invitations")


func _render_marriage_status(data: Dictionary) -> void:
	if not is_instance_valid(_marriage_results):
		return
	for child in _marriage_results.get_children():
		child.queue_free()
	var proposals: Array = data.get("proposals", [])
	var marriages: Array = data.get("marriages", [])
	var invitations: Array = data.get("invitations", [])
	var heading := _label(24, ACCENT)
	heading.text = "WEDDING PROPOSALS"
	_marriage_results.add_child(heading)
	for proposal in proposals:
		var proposal_id := String(proposal.get("id", ""))
		var is_recipient := String(proposal.get("recipient_id", "")) == String(data.get("user_id", ""))
		var row := VBoxContainer.new()
		var line := _label(21, Color.WHITE)
		line.text = "A wedding proposal is waiting for your response." if is_recipient else "Your wedding proposal is awaiting the other player's decision."
		row.add_child(line)
		if is_recipient and String(proposal.get("status", "")) == "pending":
			row.add_child(_button("Accept Proposal", func(): _marriage_request("respond", {"proposal_id": proposal_id, "accept": true}), 22, 72.0))
			row.add_child(_button("Decline Proposal", func(): _marriage_request("respond", {"proposal_id": proposal_id, "accept": false}), 22, 72.0))
		_marriage_results.add_child(row)
	heading = _label(24, ACCENT)
	heading.text = "YOUR WEDDING"
	_marriage_results.add_child(heading)
	for marriage in marriages:
		var marriage_id := String(marriage.get("id", ""))
		var state := String(marriage.get("status", "scheduled"))
		var row := VBoxContainer.new()
		var line := _label(21, Color.WHITE)
		line.text = "Wedding status: " + state.capitalize() + ". The ceremony includes welcome, garland exchange, sacred fire, seven steps, vows, blessings and closing." 
		row.add_child(line)
		if state == "scheduled":
			row.add_child(_button("Begin Hindu Wedding Ceremony", func(): _marriage_request("start_ceremony", {"marriage_id": marriage_id}), 22, 76.0))
		elif state == "live":
			row.add_child(_button("Go to Wedding Hall", func(): ceremony_hall_requested.emit("wedding"), 22, 72.0))
			var stage := int(marriage.get("ceremony_step", 0))
			var ritual_names := ["Welcome and family gathering", "Varamala — garland exchange", "Sacred fire and prayers", "Saptapadi — seven steps together", "Mutual vows and promises", "Blessings from invited guests", "Closing and celebration"]
			var progress := _label(21, GOOD)
			progress.text = "Wedding rituals completed: %d of 7" % stage
			row.add_child(progress)
			if stage < 7:
				var next_ritual := _label(20, Color.WHITE)
				next_ritual.text = "Next ritual: " + ritual_names[stage]
				row.add_child(next_ritual)
				row.add_child(_button("Continue Next Wedding Ritual", func(): _marriage_request("advance_stage", {"marriage_id": marriage_id}), 22, 76.0))
			else:
				row.add_child(_button("Complete Wedding Ceremony", func(): _marriage_request("complete_ceremony", {"marriage_id": marriage_id}), 22, 76.0))
		_marriage_results.add_child(row)
	heading = _label(24, ACCENT)
	heading.text = "WEDDING INVITATIONS"
	_marriage_results.add_child(heading)
	for invitation in invitations:
		var marriage_id := String(invitation.get("marriage_id", ""))
		var row := VBoxContainer.new()
		var line := _label(21, Color.WHITE)
		line.text = "You are invited to an online Hindu wedding ceremony. You may watch or send a blessing."
		row.add_child(line)
		row.add_child(_button("Go to Hall", func(): _marriage_request("view", {"marriage_id": marriage_id}), 22, 72.0))
		row.add_child(_button("Send Blessing", func(): _marriage_request("bless", {"marriage_id": marriage_id}), 22, 72.0))
		_marriage_results.add_child(row)
	if proposals.is_empty() and marriages.is_empty() and invitations.is_empty():
		var empty := _label(21, Color(0.8, 0.86, 0.88))
		empty.text = "No wedding proposals or invitations yet. Marriage is optional; you can continue enjoying every other game mode."
		_marriage_results.add_child(empty)


func show_team_screen(access_token: String = "") -> void:
	if not access_token.is_empty():
		set_team_access_token(access_token)
	var box := _open_modal("team")
	box.add_child(_head("TEAM OPERATIONS LOBBY", 42, ACCENT))
	var team_help := _label(20, Color(0.82, 0.92, 0.88))
	team_help.text = "Build your squad, invite signed-in players, check every member's readiness, then deploy together. Guest players are not listed."
	box.add_child(team_help)
	_team_status_label = _label(23, Color.WHITE)
	_team_status_label.text = "Checking your online team…"
	box.add_child(_team_status_label)
	if _team_access_token.is_empty():
		_team_status_label.text = "Online teams are available to signed-in players. Open Profile to sign in. Guest players do not appear in online team search."
		box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
		call_deferred("_announce_screen_content")
		return
	var search_label := _label(22, Color.WHITE)
	search_label.text = "Find a player by username"
	box.add_child(search_label)
	_team_search_input = LineEdit.new()
	_team_search_input.placeholder_text = "Enter at least 2 characters"
	_team_search_input.accessibility_name = "Search player username"
	_team_search_input.custom_minimum_size = Vector2(0, 72)
	box.add_child(_team_search_input)
	box.add_child(_button("Search Players", func():
		var query := _team_search_input.text.strip_edges()
		if query.length() < 2:
			_team_status_label.text = "Enter at least 2 characters to search."
			return
		_team_request("search_players", {"query": query})
	, 25, 80.0))
	_team_results = VBoxContainer.new()
	_team_results.add_theme_constant_override("separation", 8)
	box.add_child(_team_results)
	_team_create_button = _button("CREATE SQUAD", func(): _team_request("create_team"), 26, 84.0)
	box.add_child(_team_create_button)
	var invite_heading := _label(24, ACCENT)
	invite_heading.text = "Pending Invitations"
	box.add_child(invite_heading)
	_team_invites = VBoxContainer.new()
	_team_invites.add_theme_constant_override("separation", 8)
	box.add_child(_team_invites)
	var member_heading := _label(24, ACCENT)
	member_heading.text = "Your Team"
	box.add_child(member_heading)
	_team_members = VBoxContainer.new()
	_team_members.add_theme_constant_override("separation", 8)
	box.add_child(_team_members)
	_team_ready_button = _button("READY CHECK", func(): _team_request("ready", {"ready": not _team_is_ready}), 26, 84.0)
	_team_ready_button.visible = false
	box.add_child(_team_ready_button)
	_team_play_button = _button("DEPLOY TEAM", func(): _team_request("start"), 28, 96.0)
	_team_play_button.visible = false
	_team_play_button.disabled = true
	box.add_child(_team_play_button)
	_team_leave_button = _button("LEAVE SQUAD", func(): _team_request("leave_team"), 24, 78.0)
	_team_leave_button.visible = false
	box.add_child(_team_leave_button)
	box.add_child(_button("Back to Menu", func():
		_team_poll_timer.start()
		show_menu(_in_story)
	, 26, 84.0))
	_team_last_signature = ""
	_team_request("status")
	call_deferred("_announce_screen_content")


func _team_request(action: String, data: Dictionary = {}) -> void:
	if _team_busy or _team_access_token.is_empty() or not is_instance_valid(_team_http):
		return
	_team_busy = true
	_team_action = action
	var payload := data.duplicate(true)
	payload["action"] = action
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"apikey: sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3",
		"Authorization: Bearer " + _team_access_token
	])
	var error := _team_http.request("https://cpbwiarqlvtlnwbkmpws.supabase.co/functions/v1/jungle-team", headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if error != OK:
		_team_busy = false
		if is_instance_valid(_team_status_label):
			_team_status_label.text = "Could not connect to the team service. Check your internet connection and try again."


func finish_team_mission(completed: bool) -> void:
	if _team_access_token.is_empty():
		return
	_leave_team_after_failure = not completed
	_team_request("finish", {"completed": completed, "mission_seed": _team_last_seed})


func _poll_team_status() -> void:
	if _team_access_token.is_empty() or _team_busy:
		return
	_team_request("status")


func _on_team_request_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_team_busy = false
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if response_code < 200 or response_code >= 300 or typeof(parsed) != TYPE_DICTIONARY:
		if is_instance_valid(_team_status_label) and _modal_kind == "team":
			_team_status_label.text = "The team request could not be completed. Please try again."
		return
	var data: Dictionary = parsed
	if data.has("error"):
		var error_key := String(data.get("error", ""))
		var friendly := {
			"NEED_MORE_PLAYERS": "Invite at least one more player before starting the team mission.",
			"TEAM_NOT_READY": "Every team member must select Ready before the mission can start.",
			"PLAYER_NOT_FOUND": "No player with that username was found.",
			"TEAM_FULL": "A team can have up to four players.",
			"ALREADY_IN_TEAM": "You are already in an active team.",
			"PLAYER_ALREADY_IN_TEAM": "That player is already in another team.",
			"INVITATION_ALREADY_SENT": "An invitation has already been sent to that player.",
			"TEAM_LEADER_REQUIRED": "Only the team leader can start the mission after everyone is ready.",
			"ONLINE_ACCOUNT_REQUIRED": "Only signed-in player accounts can join online teams.",
			"TEAM_MEMBERSHIP_REQUIRED": "Join or accept the team before inviting another player.",
			"SIGN_IN_REQUIRED": "Your online session has expired. Please log in again.",
			"MISSION_SESSION_MISMATCH": "This mission session could not be verified. Return to the team lobby and start a new mission.",
			"MISSION_COMPLETION_TOO_EARLY": "The mission result is not ready to submit yet. Continue the mission and try again after a little more play.",
			"MISSION_ALREADY_RECORDED": "Your result for this team mission has already been recorded."
		}
		if is_instance_valid(_team_status_label):
			_team_status_label.text = String(friendly.get(error_key, "The team action could not be completed. Please try again."))
		if error_key == "CONNECTION_REQUIRED" and is_instance_valid(_team_status_label):
			_team_status_label.text = "Add this player in Profile > Add Connections first. Then you can invite them to your team."
		return
	match _team_action:
		"search_players":
			_render_team_search(data.get("players", []))
		"create_team", "invite", "respond_invite", "ready", "leave_team":
			if is_instance_valid(_team_status_label):
				_team_status_label.text = "Your team has been updated."
			_team_request("status")
		"finish":
			if bool(data.get("awaiting_teammates", false)) and is_instance_valid(_team_status_label):
				_team_status_label.text = "Your result has been recorded. Waiting for the other team members to finish."
			if _leave_team_after_failure:
				_leave_team_after_failure = false
				_team_request("leave_team")
			else:
				_team_request("status")
		"start":
			if int(data.get("mission_seed", 0)) > 0:
				_start_team_mission(int(data["mission_seed"]))
		"status":
			_render_team_status(data)


func _render_team_search(players: Array) -> void:
	if not is_instance_valid(_team_results):
		return
	for child in _team_results.get_children():
		child.queue_free()
	if players.is_empty():
		var empty := _label(21, Color(0.8, 0.86, 0.88))
		empty.text = "No matching players were found."
		_team_results.add_child(empty)
		return
	for player in players:
		var username := String(player.get("username", "Player"))
		var line := HBoxContainer.new()
		var name_label := _label(22, Color.WHITE)
		name_label.text = username
		line.add_child(name_label)
		var invite_button := _button("Invite", func(): _team_request("invite", {"username": username}), 22, 68.0)
		line.add_child(invite_button)
		_team_results.add_child(line)


func _render_team_status(data: Dictionary) -> void:
	var invites: Array = data.get("invitations", [])
	var team: Variant = data.get("team", null)
	var signature := JSON.stringify(data)
	if signature == _team_last_signature:
		return
	_team_last_signature = signature
	if is_instance_valid(_team_invites):
		for child in _team_invites.get_children():
			child.queue_free()
	for invite in invites:
		var invitation_id := String(invite.get("id", ""))
		var inviter := String(invite.get("inviter_username", "A player"))
		var row := VBoxContainer.new()
		var invitation_label := _label(21, Color.WHITE)
		invitation_label.text = inviter + " invited you to join a team."
		row.add_child(invitation_label)
		row.add_child(_button("Accept Invitation", func(): _team_request("respond_invite", {"invitation_id": invitation_id, "accept": true}), 22, 72.0))
		row.add_child(_button("Decline Invitation", func(): _team_request("respond_invite", {"invitation_id": invitation_id, "accept": false}), 22, 72.0))
		_team_invites.add_child(row)
	if not invites.is_empty() and _modal_kind != "team":
		if not _team_popup.visible:
			var first_inviter := String(invites[0].get("inviter_username", "A player"))
			_team_popup.dialog_text = first_inviter + " invited you to join an online team. Open the team screen to accept or decline."
			_team_popup.popup_centered()
			announce_action("New team invitation from " + first_inviter + ".")
	if team == null:
		_team_current_id = ""
		_team_is_leader = false
		_team_is_ready = false
		if is_instance_valid(_team_status_label):
			_team_status_label.text = "You are not currently in a team. Create a team or accept an invitation."
		if is_instance_valid(_team_members):
			for child in _team_members.get_children():
				child.queue_free()
		if is_instance_valid(_team_ready_button):
			_team_ready_button.visible = false
		if is_instance_valid(_team_play_button):
			_team_play_button.visible = false
		if is_instance_valid(_team_leave_button):
			_team_leave_button.visible = false
		if is_instance_valid(_team_create_button):
			_team_create_button.visible = true
		return
	_team_current_id = String(team.get("id", ""))
	_team_is_leader = bool(team.get("is_leader", false))
	var members: Array = team.get("members", [])
	var all_ready := bool(team.get("all_ready", false))
	var my_state := String(team.get("my_state", "accepted"))
	_team_is_ready = my_state == "ready"
	if is_instance_valid(_team_status_label):
		_team_status_label.text = "Team status: " + String(team.get("status", "lobby")).capitalize() + ". " + str(members.size()) + " of 4 players."
	if is_instance_valid(_team_members):
		for child in _team_members.get_children():
			child.queue_free()
		for member in members:
			var member_label := _label(21, Color.WHITE)
			var state := String(member.get("member_state", "accepted")).capitalize()
			member_label.text = String(member.get("username", "Player")) + " — " + state
			_team_members.add_child(member_label)
	if is_instance_valid(_team_ready_button):
		_team_ready_button.visible = String(team.get("status", "")) == "lobby"
		_team_ready_button.text = "Cancel Ready" if _team_is_ready else "I am Ready"
	if is_instance_valid(_team_play_button):
		_team_play_button.visible = _team_is_leader and String(team.get("status", "")) == "lobby"
		_team_play_button.disabled = not all_ready or members.size() < 2
	if is_instance_valid(_team_leave_button):
		_team_leave_button.visible = true
	if is_instance_valid(_team_create_button):
		_team_create_button.visible = false
	if String(team.get("status", "")) == "started":
		var seed := int(team.get("mission_seed", 0))
		if seed > 0:
			_start_team_mission(seed)


func _start_team_mission(seed: int) -> void:
	if seed <= 0 or seed == _team_last_seed:
		return
	_team_last_seed = seed
	_team_poll_timer.stop()
	team_mission_start_requested.emit(seed)


