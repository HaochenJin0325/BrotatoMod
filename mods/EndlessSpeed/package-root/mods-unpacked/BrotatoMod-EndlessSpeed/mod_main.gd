extends Node

const MOD_DIR_NAME := "BrotatoMod-EndlessSpeed"


func _init() -> void:
	var mod_dir = ModLoaderMod.get_unpacked_dir().plus_file(MOD_DIR_NAME)
	ModLoaderMod.install_script_extension(mod_dir.plus_file("extensions/main.gd"))
	ModLoaderLog.info("Endless combat accelerates from wave 21.", MOD_DIR_NAME)
