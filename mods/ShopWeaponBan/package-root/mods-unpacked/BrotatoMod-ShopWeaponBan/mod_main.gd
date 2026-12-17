extends Node

const MOD_DIR_NAME := "BrotatoMod-ShopWeaponBan"
const MOD_ID := MOD_DIR_NAME


func _init() -> void:
	var mod_dir_path: String = ModLoaderMod.get_unpacked_dir().plus_file(MOD_DIR_NAME)
	var extensions_dir_path: String = mod_dir_path.plus_file("extensions")
	ModLoaderMod.install_script_extension(
		extensions_dir_path.plus_file("ui/menus/shop/shop_item.gd")
	)
	ModLoaderMod.install_script_extension(
		extensions_dir_path.plus_file("ui/menus/shop/base_shop.gd")
	)
	ModLoaderLog.info("Loaded; weapons can be banned in the shop.", MOD_ID)
