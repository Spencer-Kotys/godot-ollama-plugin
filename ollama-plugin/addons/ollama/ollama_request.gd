# new node type "OllamaRequest"
@tool
class_name OllamaRequest extends Node

# signals for request success
signal request_completed(response: Dictionary)
signal request_failed(response_code: int, error_message: String)

# where to send the request, Ollama listens on port 11434 by default
@export var ollama_url: String = "http://127.0.0.1:11434/api/generate"

# name of AI model to run with Ollama
@export var model_name: String = "gemma3:1b"

# max number of tokens the model can use
@export var max_tokens: int = 80

# model initial instructions
@export var instructions: String = "You are a castle guard. Be brief in your remarks unless asked to elaborate."

# declare global var http_request
var http_request

# on start
func _ready():
	# create HTTPRequest node
	http_request = HTTPRequest.new()
	add_child(http_request)
	# connect completion signal to function
	http_request.request_completed.connect(_on_request_completed)	

# func to send http promt to gemma
func send(prompt):
	# request headers
	var headers = [
		"Content-Type: application/json"
	]
	
	# request body as dictionary
	var body = {
		"model": model_name, # the specific model to call
		"prompt": prompt, # prompt to send
		"stream": false, # consolidates response
		"max_tokens": max_tokens, # prevents a long response
		"system": instructions, # for specific instructions
	}
	
	# dictionary to string
	var json = JSON.stringify(body)
	
	# make POST request and collect error
	var error = http_request.request(ollama_url, headers, HTTPClient.METHOD_POST, json)
	
	# check for error code
	if error != OK:
		emit_signal("request_failed", -1, "HTTPRequest node failed to start the request. Error code: ", error)

# when HTTP request is completed
func _on_request_completed(_result, response_code, _headers, body):
	# check if HTTP response is 200 (OK)
	if response_code == 200:
		# create json
		var json = JSON.new()
		# parses json for error
		var error = json.parse(body.get_string_from_utf8())
		if error == OK:
			# get response
			var response_data = json.get_data()
			if response_data.has("response"):
				emit_signal("request_completed", response_data)
			else:
				emit_signal("request_failed", "No response key in JSON")
		else:
			emit_signal("request_failed", "Error parsing JSON")
	else:
		emit_signal("request_failed", "Request failed with response code: ", response_code)
