extends "res://ui/menus/run/character_selection.gd"

const HeroEditorRules = preload("res://mods-unpacked/BrotatoMod-HeroEditor/hero_editor_rules.gd")
const FusionPicker = preload("res://mods-unpacked/BrotatoMod-HeroEditor/fusion_picker.gd")

var _hero_editor_dialog


func _get_all_possible_elements(player_index: int) -> Array:
	var elements: Array = ._get_all_possible_elements(player_index)
	var editor_row: CharacterData = HeroEditorRules.make_editor_row()
	if editor_row != null:
		elements.push_back(editor_row)
	return elements


func _get_unlocked_elements(player_index: int) -> Array:
	var unlocked: Array = ._get_unlocked_elements(player_index).duplicate()
	var editor_hash: int = Keys.generate_hash("character_hero_editor")
	if not unlocked.has(editor_hash):
		unlocked.push_back(editor_hash)
	return unlocked


func _on_element_pressed(element: InventoryElement, inventory_player_index: int) -> void:
	if is_instance_valid(_hero_editor_dialog):
		return
	var player_index: int = FocusEmulatorSignal.get_player_index(element)
	if player_index < 0:
		return

	if element.item is CharacterData and HeroEditorRules.is_editor_row(element.item):
		_open_hero_editor_dialog(player_index)
		return

	if element.is_random:
		var available_elements: Array = []
		for candidate in displayed_elements[0]:
			if candidate is CharacterData and HeroEditorRules.is_editor_row(candidate):
				continue
			if not candidate.is_locked and _get_item_disabled_update(candidate) == null:
				available_elements.push_back(candidate)
		_player_characters[player_index] = Utils.get_rand_element(available_elements)
	elif element.is_special:
		return
	else:
		_player_characters[player_index] = null
		_on_element_focused(element, inventory_player_index)
		_player_characters[player_index] = element.item

	_set_selected_element(player_index)


func _open_hero_editor_dialog(player_index: int) -> void:
	var available := []
	for character in ItemService.characters:
		if _get_item_disabled_update(character) == null and not HeroEditorRules.is_editor_row(character):
			available.append(character)
	if available.empty() or is_instance_valid(_hero_editor_dialog):
		return

	_hero_editor_dialog = FusionPicker.new()
	add_child(_hero_editor_dialog)
	_hero_editor_dialog.connect("popup_hide", self, "_close_hero_editor")
	_hero_editor_dialog.connect("fused", self, "_on_hero_editor_confirmed", [player_index])
	# Pause the underlying grid's wheel and cancel handling while the picker owns focus.
	set_process_input(false)
	_hero_editor_dialog.open(available, player_index, _get_panels()[player_index], _background.texture)


func _close_hero_editor() -> void:
	_hero_editor_dialog.queue_free()
	_hero_editor_dialog = null
	set_process_input(true)


func _on_hero_editor_confirmed(fusion: CharacterData, player_index: int) -> void:
	if player_index >= RunData.get_player_count():
		return
	_player_characters[player_index] = fusion
	_get_panels()[player_index].set_data(fusion, player_index)
	_set_selected_element(player_index)
