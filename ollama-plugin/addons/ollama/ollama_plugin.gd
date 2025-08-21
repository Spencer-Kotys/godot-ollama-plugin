@tool
extends EditorPlugin

const OllamaRequestScene = preload("res://addons/ollama/ollama_request.gd")
const OllamaRequestIcon = preload("res://addons/ollama/ollama.png")

func _enter_tree():
	# This function registers the script as a new custom node type.
	add_custom_type("OllamaRequest", "Node", OllamaRequestScene, OllamaRequestIcon)

func _exit_tree():
	# Always clean up when the plugin is disabled.
	remove_custom_type("OllamaRequest")
