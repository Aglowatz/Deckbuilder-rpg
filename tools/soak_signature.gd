class_name SoakSignature
extends RefCounted
## Nov 29 night (Part D.3): what a screen SHOWS, for the soak bot's stuck detector. The bot called a screen stuck when the same
## buttons were on it for 75 steps; in the Shuffle House's menu every click on a mode tile is answered (the title, the text, the
## Rewards strip and the lit tile all change) while the buttons stay the same, so browsing the tiles counted as a softlock. The
## bot's signature now carries this as well: the visible text of the top screen and which of its buttons are lit.


## A short fingerprint of the visible labels and the pressed buttons under `top` ("" for no screen).
static func state_of(top: Node) -> String:
	if top == null:
		return ""
	var parts: PackedStringArray = PackedStringArray()
	_collect(top, parts)
	return str(hash("\n".join(parts)))


static func _collect(node: Node, parts: PackedStringArray) -> void:
	if node is CanvasItem and not (node as CanvasItem).visible:
		return
	if node is Label:
		parts.append((node as Label).text)
	elif node is RichTextLabel:
		parts.append((node as RichTextLabel).text)
	elif node is BaseButton and (node as BaseButton).button_pressed:
		parts.append("pressed:" + str(node.name))
	for child: Node in node.get_children():
		_collect(child, parts)
