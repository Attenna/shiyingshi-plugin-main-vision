# main_vision_scene.gd
# 主视觉直播场景根脚本（插件 main_vision）。
# 继承 PluginScene，获得插件身份与统一数据接口（当前选手 / 队伍 / 解说）。
#
# 纹理不走 .tscn ext_resource：png 在部署态会被 remap 到 res://.godot/imported/
# （仅存在于 pck 内部），命中不了 exe 同级真实目录 mods/ 里的源文件。
# 改为场景就绪时以脚本位置为基准，从插件自带 assets/ 真实路径加载。

extends PluginScene

# 主视觉纹理（相对本脚本目录）
const TEXTURE_MAIN_VISION: String = "../assets/textures/主视觉.png"

@onready var _sprite: Sprite2D = get_node_or_null("主视觉")

func _on_scene_enter() -> void:
	print("[MainVision] 主视觉场景进入（plugin=%s scene=%s）" % [plugin_id, scene_id])
	_load_main_texture()

# 以脚本位置为基准拼接插件内相对路径
# （部署态为 exe 同级 mods/ 真实目录，开发态为 res://plugins/<id>/…）
func _plugin_asset_path(rel_path: String) -> String:
	# get_script() 返回 Variant，存路径的变量必须显式 : String 标注（AGENTS.md 5.3）
	var script_path: String = get_script().resource_path
	return script_path.get_base_dir().path_join(rel_path)

func _load_main_texture() -> void:
	if _sprite == null:
		push_warning("[MainVision] 找不到节点 主视觉（Sprite2D），跳过纹理赋值")
		return
	var path := _plugin_asset_path(TEXTURE_MAIN_VISION)
	var img := Image.load_from_file(path)
	if img == null:
		push_warning("[MainVision] 主视觉纹理加载失败，保留占位（无纹理）: %s" % path)
		return
	_sprite.texture = ImageTexture.create_from_image(img)
	print("[MainVision] 主视觉纹理已加载: %s" % path)
