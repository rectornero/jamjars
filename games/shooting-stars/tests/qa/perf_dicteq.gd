extends SceneTree
## QA: does Array.has/erase compare Dictionaries by value?
func _initialize() -> void:
	var a := {"k": "moth", "p": Vector2(1, 2)}
	var b := {"k": "moth", "p": Vector2(1, 2)}
	var arr := [a]
	print("a==b ", a == b, " has(b) ", arr.has(b))
	var foes := [a, b]
	foes.erase(b)
	print("erase(b) removed a? ", is_same(foes[0], b))
	quit()
