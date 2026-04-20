class_name ParentGate
extends RefCounted

const LONG_PRESS_SECONDS := 1.2
const COOLDOWN_AFTER_WRONG_SEC := 2.0

enum ChallengeKind {
	MULT_2D_1D,
	MULT_2D_2D,
	DIV_3D_1D_EXACT,
	SQUARE_2D,
	MIXED_MUL_ADD,
}


static func new_challenge() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var kind: int = rng.randi_range(0, 4)
	match kind:
		ChallengeKind.MULT_2D_1D:
			var a: int = rng.randi_range(17, 39)
			var b: int = rng.randi_range(4, 9)
			return {
				"kind": kind,
				"display": "%d x %d" % [a, b],
				"a": a,
				"b": b,
				"answer": a * b,
			}
		ChallengeKind.MULT_2D_2D:
			var a2: int = rng.randi_range(11, 19)
			var b2: int = rng.randi_range(11, 19)
			return {
				"kind": kind,
				"display": "%d x %d" % [a2, b2],
				"a": a2,
				"b": b2,
				"answer": a2 * b2,
			}
		ChallengeKind.DIV_3D_1D_EXACT:
			var divisor: int = rng.randi_range(6, 9)
			var quotient: int = rng.randi_range(17, 38)
			var dividend: int = divisor * quotient
			return {
				"kind": kind,
				"display": "%d / %d" % [dividend, divisor],
				"a": dividend,
				"b": divisor,
				"answer": quotient,
			}
		ChallengeKind.SQUARE_2D:
			var n: int = rng.randi_range(11, 19)
			return {
				"kind": kind,
				"display": "%d x %d" % [n, n],
				"a": n,
				"b": n,
				"answer": n * n,
			}
		_:
			var ma: int = rng.randi_range(13, 29)
			var mb: int = rng.randi_range(4, 8)
			var addend: int = rng.randi_range(11, 49)
			return {
				"kind": ChallengeKind.MIXED_MUL_ADD,
				"display": "%d x %d + %d" % [ma, mb, addend],
				"a": ma,
				"b": mb,
				"c": addend,
				"answer": ma * mb + addend,
			}


static func answer_choices(correct: int) -> Array[int]:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var out: Array[int] = [correct]

	var digits := str(correct)
	if digits.length() >= 2:
		var swapped := _swap_two_digits(digits, rng)
		var s_int := int(swapped)
		if s_int != correct and s_int > 0 and not out.has(s_int):
			out.append(s_int)

	var scale_variants: Array[int] = [
		int(round(float(correct) * 1.1)),
		int(round(float(correct) * 0.9)),
		int(round(float(correct) * 1.2)),
		int(round(float(correct) * 0.85)),
	]
	scale_variants.shuffle()
	for v in scale_variants:
		if out.size() >= 4:
			break
		if v == correct or v <= 0 or out.has(v):
			continue
		out.append(v)

	var guard := 0
	while out.size() < 4 and guard < 40:
		guard += 1
		var delta: int = rng.randi_range(-12, 14)
		if delta == 0:
			continue
		var c: int = correct + delta
		if c <= 0 or out.has(c):
			continue
		out.append(c)

	while out.size() < 4:
		out.append(correct + out.size() * 7)

	out.shuffle()
	return out


static func _swap_two_digits(s: String, rng: RandomNumberGenerator) -> String:
	var chars := s.to_utf8_buffer()
	if chars.size() < 2:
		return s
	var i: int = rng.randi_range(0, chars.size() - 2)
	var j: int = i + 1
	var tmp := chars[i]
	chars[i] = chars[j]
	chars[j] = tmp
	if chars[0] == 0x30:
		return s
	return chars.get_string_from_utf8()
