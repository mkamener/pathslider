extends Container

onready var text = get_node("v_box/rich_unlock_text")

func set_unlock_text(completion, n_levels, level_pack, level_pack_to_unlock):
	text.set_unlock_text(completion, n_levels, level_pack, level_pack_to_unlock)
