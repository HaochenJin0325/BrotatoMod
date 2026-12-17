extends "res://ui/menus/shop/base_shop.gd"


func _input(event: InputEvent) -> void:
	if RunData.is_streamplay_run:
		if _is_pause_requested(event, 0):
			_pause_menu.pause(0)
	else:
		for player_index in RunData.get_player_count():
			if _is_pause_requested(event, player_index):
				_pause_menu.pause(player_index)
				break

	for player_index in RunData.get_player_count():
		var shop_item = _focused_shop_item[player_index]
		if Utils.is_player_select_pressed(event, player_index) and shop_item != null:
			if _item_steals[player_index] > 0:
				shop_item.steal_item()
			if not RunData.get_player_effect_bool(Keys.disable_item_locking_hash, player_index) and shop_item.item_data.is_lockable:
				shop_item.change_lock_status(not shop_item.locked)

			if RunData.is_coop_run:
				_get_item_popup(player_index).show_shop_hints(shop_item)
			get_tree().set_input_as_handled()
		elif Utils.is_player_ui_coop_ban_pressed(event, player_index) and _can_dismantle_with_shortcut(shop_item, player_index):
			_dismantle_press_item[player_index] = shop_item
		elif (
			Utils.is_player_ui_coop_ban_pressed(event, player_index)
			and shop_item != null
			and ChallengeService.is_challenge_completed(ChallengeService.chal_banned_items_hash)
			and RunData.is_ban_active_in_current_run()
		):
			var player_run_data = RunData.players_data[player_index]
			if player_run_data.remaining_ban_token > 0 and not player_run_data.banned_items.has(shop_item.item_data.my_id_hash):
				_ban_press_item[player_index] = shop_item
				shop_item._on_BanButton_button_down()
		elif Utils.is_player_ui_coop_ban_released(event, player_index):
			_on_ban_shortcut_released(shop_item, player_index)
		elif (
			_player_pressed_go_button[player_index]
			and (
				Utils.is_player_cancel_pressed(event, player_index)
				or Utils.is_player_action_pressed(event, player_index, "ltrigger")
				or Utils.is_player_action_pressed(event, player_index, "rtrigger")
			)
		):
			_clear_go_button_pressed(player_index)
			get_tree().set_input_as_handled()


func _on_ban_shortcut_released(shop_item: ShopItem, player_index: int) -> void:
	var dismantle_item = _dismantle_press_item[player_index]
	_dismantle_press_item[player_index] = null
	if dismantle_item != null:
		if dismantle_item == shop_item and _can_dismantle_with_shortcut(shop_item, player_index):
			shop_item._on_DismantleButton_pressed()
		return

	var ban_item = _ban_press_item[player_index]
	_ban_press_item[player_index] = null
	if is_instance_valid(ban_item):
		ban_item.cancel_ban_hold()

	if shop_item != null:
		var player_run_data = RunData.players_data[player_index]
		if player_run_data.remaining_ban_token > 0 and not player_run_data.banned_items.has(shop_item.item_data.my_id_hash):
			shop_item._release_BanButton()
