## Word-timed edits within a review shot, preserving its narration and verdict.
extends RefCounted

const Motion = preload("res://scripts/timeline/motion.gd")


func build(_g: Dictionary) -> Node3D:
	return Node3D.new()


func _point(v: Array) -> Vector3:
	return Vector3(float(v[0]), float(v[1]), float(v[2]))


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var edit: Array = g["params"]["edit"]
	var index := 0
	for i in edit.size():
		if t >= float(edit[i]["at"]):
			index = i
	var section: Dictionary = edit[index]
	if section.has("anchor"):
		var id := String(section["anchor"])
		var camera: Dictionary = ctx["point"].call(id + ".camera")
		var focus: Dictionary = ctx["point"].call(id + ".focus")
		if not camera.has("error") and not focus.has("error"):
			return {"camera": camera["pos"], "focus": focus["pos"]}
	var start: Array = section.get("from", [[0, 1.6, 7], [0, 1.5, 0]])
	var end: Array = section.get("to", start)
	var finish := float(section.get("until", float(edit[index + 1]["at"]) if index + 1 < edit.size() else float(g["until"])))
	var phase := Motion.smooth(Motion.seg(t, float(section["at"]), finish))
	return {"camera": node.to_global(_point(start[0]).lerp(_point(end[0]), phase)),
		"focus": node.to_global(_point(start[1]).lerp(_point(end[1]), phase))}
