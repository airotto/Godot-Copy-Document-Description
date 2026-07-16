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

func _on_node_added(node:Node) -> void:
	if node is PopupPanel:
		if node.get_class() == "EditorHelpBitTooltip":
			
			if not node.is_node_ready():
				await node.ready
			add_copy_button(node)


## tooltip : 未公開のクラス EditorHelpBitTooltip
func add_copy_button(tooltip:PopupPanel) -> void:
	if tooltip == null:return
	if tooltip.has_meta(&"_triggered"):return
	tooltip.set_meta(&"_triggered", true)
	
	
	##背景としてのみの役割
	var _panel:Panel = tooltip.find_child("*Panel*", false, false)
	
	## 未公開のクラス EditorHelpBit
	##これが内容
	## 子ノードに RichTextLabelが0個以上
	var editor_help_bit:Control = tooltip.find_child("*EditorHelpBit*", false, false)
	
	var title_label:RichTextLabel = editor_help_bit.get_child(0)
	var text_label:RichTextLabel = editor_help_bit.get_child(1)
	
	
	##タイトルをhboxに入れてボタンと並ぶようにする
	var hbox := HBoxContainer.new()
	editor_help_bit.add_child(hbox)
	editor_help_bit.move_child(hbox,0)
	
	var copy_button := Button.new()
	copy_button.flat = true
	copy_button.icon = EditorInterface.get_base_control().get_theme_icon("ActionCopy", "EditorIcons")
	hbox.add_child(copy_button)
	title_label.reparent(hbox)
	
	##ボタンでコピーできるようにする
	var document_description:String = title_label.get_parsed_text() + "\n\n" + text_label.get_parsed_text()
	copy_button.pressed.connect(DisplayServer.clipboard_set.bind(document_description))
