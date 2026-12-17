extends "res://ui/menus/shop/shop_item.gd"


func manage_ban_button_visibility() -> void:
	.manage_ban_button_visibility()
	if not item_data is WeaponData:
		return
	if not ChallengeService.is_challenge_completed(ChallengeService.chal_banned_items_hash) or not RunData.is_ban_active_in_current_run():
		return

	var remaining_ban_token: int = RunData.players_data[player_index].remaining_ban_token
	_ban_button.text = Text.text("BAN_SHOP", [str(remaining_ban_token)])
	if remaining_ban_token > 0:
		if not RunData.is_coop_run:
			_ban_button.show()
		_ban_button.activate()


func deactivate() -> void:
	if item_data is WeaponData and player_index >= 0 and player_index < RunData.players_data.size():
		var player_run_data = RunData.players_data[player_index]
		if player_run_data.banned_items.has(item_data.my_id_hash):
			var weapon_data = item_data
			for weapon in ItemService.get_weapons():
				if weapon.weapon_id_hash == weapon_data.weapon_id_hash and not player_run_data.banned_items.has(weapon.my_id_hash):
					player_run_data.banned_items.push_back(weapon.my_id_hash)
			if not player_run_data.banned_items.has(weapon_data.weapon_id_hash):
				player_run_data.banned_items.push_back(weapon_data.weapon_id_hash)
	.deactivate()
