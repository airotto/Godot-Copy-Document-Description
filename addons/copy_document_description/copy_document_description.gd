@tool
extends EditorPlugin

func _enable_plugin() -> void:
	# Add autoloads here.
	pass


func _disable_plugin() -> void:
	# Remove autoloads here.
	pass


func _enter_tree() -> void:
	# Initialization of the plugin goes here.
	pass
	EditorInterface.get_base_control().get_tree().node_added.connect(_on_node_added)



func _exit_tree() -> void:
	# Clean-up of the plugin goes here.
	pass


##############

const EditorHelpBitToolTipHelper = preload("uid://bcmk613ilm3op")

func _on_node_added(node:Node) -> void:
	if node is PopupPanel:
		if node.get_class() == "EditorHelpBitTooltip":
			
			if not node.is_node_ready():
				await node.ready
			
			
			add_copy_button(EditorHelpBitToolTipHelper.new(node))


## tooltip : 未公開のクラス EditorHelpBitTooltip
func add_copy_button(tooltip_helper:EditorHelpBitToolTipHelper) -> void:
	if not tooltip_helper.editor_help_bit:
		return
	if tooltip_helper.tooltip.has_meta(&"_triggered___plugin_copy_document_description"):return
	tooltip_helper.tooltip.set_meta(&"_triggered___plugin_copy_document_description", true)
	
	##タイトルをhboxに入れてボタンと並ぶようにする
	var hbox := HBoxContainer.new()
	tooltip_helper.editor_help_bit.add_child(hbox)
	tooltip_helper.editor_help_bit.move_child(hbox,0)
	
	var copy_button := Button.new()
	copy_button.flat = true
	copy_button.icon = EditorInterface.get_base_control().get_theme_icon("ActionCopy", "EditorIcons")
	hbox.add_child(copy_button)
	tooltip_helper.title_label.reparent(hbox)
	
	##ボタンでコピーできるようにする
	var document_description:String = tooltip_helper.title_label.get_parsed_text() + "\n\n" + tooltip_helper.text_label.get_parsed_text()
	copy_button.pressed.connect(DisplayServer.clipboard_set.bind(document_description))
