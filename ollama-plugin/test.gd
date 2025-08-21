extends Node2D

# Get a reference to the OllamaRequest node.
@onready var ollama_request: OllamaRequest = $OllamaRequest

func _ready():
	# Connect to the node's signals to get the results.
	ollama_request.request_completed.connect(_on_ollama_response)
	ollama_request.request_failed.connect(_on_ollama_failure)

	# Example: Send a request when the game starts.
	# print("Sending request to Ollama...")
	# ollama_request.send("Hello")

func _on_ollama_response(response: Dictionary):
	# print("Ollama responded successfully!")
	# The actual text is usually in response.response
	if response.has("response"):
		print("Response: ", response.response)
		$VBoxContainer/Label2.text = response.response
	else:
		print("Full Dictionary: ", response)

func _on_ollama_failure(response_code: int, error_message: String):
	printerr("Ollama request failed! Code: %d, Message: %s" % [response_code, error_message])

# when button is pressed
func _on_button_pressed() -> void:
	var user_message = $VBoxContainer/LineEdit.text
	ollama_request.send(user_message)
