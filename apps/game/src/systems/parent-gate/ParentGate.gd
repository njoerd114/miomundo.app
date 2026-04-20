class_name ParentGate
extends RefCounted

const LONG_PRESS_SECONDS := 1.2
const COOLDOWN_AFTER_WRONG_SEC := 2.0

enum ChallengeKind {
	ADDITION,
	SUCCESSOR,
	DOUBLE,
}


static func new_challenge() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var kind: int = rng.randi_range(0, 2)
	match kind:
		ChallengeKind.ADDITION:
			var a: int = rng.randi_range(3, 9)
			var b: int = rng.randi_range(2, 8)
			return {
				"kind": kind,
				"a": a,
				"b": b,
				"answer": a + b,
				"op_glyph": "+",
			}
		ChallengeKind.SUCCESSOR:
			var n: int = rng.randi_range(5, 17)
			return {
				"kind": kind,
				"a": n,
				"b": 1,
				"answer": n + 1,
				"op_glyph": ">",
			}
		_:
			var d: int = rng.randi_range(3, 9)
			return {
				"kind": ChallengeKind.DOUBLE,
				"a": d,
				"b": 2,
				"answer": d * 2,
				"op_glyph": "x",
			}


static func answer_choices(correct: int) -> Array[int]:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var out: Array[int] = [correct]
	var attempts := 0
	while out.size() < 4 and attempts < 30:
		attempts += 1
		var delta: int = rng.randi_range(-5, 7)
		if delta == 0:
			continue
		var candidate: int = correct + delta
		if candidate < 0:
			continue
		if candidate in out:
			continue
		out.append(candidate)
	while out.size() < 4:
		out.append(correct + out.size())
	out.shuffle()
	return out
