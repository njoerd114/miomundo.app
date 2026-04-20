class_name MioSaveFormat
extends RefCounted

const MAGIC_BYTES: Array[int] = [0x4D, 0x49, 0x4F, 0x00]
const HEADER_SIZE := 64
const FORMAT_VERSION := 1
const READER_MAX_VERSION := 1

enum Err {
	OK,
	NOT_A_MIO_FILE,
	UNSUPPORTED_VERSION,
	CORRUPT_HEADER,
	CORRUPT_PAYLOAD,
	CRC_MISMATCH,
}


static func write(path: String, world_data: Dictionary, content_pack_version: int = 1) -> int:
	var now := int(Time.get_unix_time_from_system())
	var payload_bytes := _encode_payload(world_data)
	var crc := _crc32(payload_bytes)

	var header := PackedByteArray()
	header.resize(HEADER_SIZE)
	for i in 4:
		header[i] = MAGIC_BYTES[i]
	_put_u16_le(header, 4, FORMAT_VERSION)
	_put_u16_le(header, 6, 0)
	_put_i64_le(header, 8, now)
	_put_i64_le(header, 16, now)
	_put_u32_le(header, 24, content_pack_version)
	_put_u32_le(header, 28, crc)

	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return Err.CORRUPT_PAYLOAD
	f.store_buffer(header)
	f.store_buffer(payload_bytes)
	return Err.OK


static func read(path: String) -> Dictionary:
	var result: Dictionary = {
		"ok": false,
		"error": Err.OK,
		"format_version": 0,
		"content_pack_version": 0,
		"created_utc": 0,
		"modified_utc": 0,
		"world": {},
	}
	if not FileAccess.file_exists(path):
		result.error = Err.NOT_A_MIO_FILE
		return result
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		result.error = Err.CORRUPT_HEADER
		return result
	var all_bytes := f.get_buffer(f.get_length())
	if all_bytes.size() < HEADER_SIZE:
		result.error = Err.CORRUPT_HEADER
		return result
	for i in 4:
		if all_bytes[i] != MAGIC_BYTES[i]:
			result.error = Err.NOT_A_MIO_FILE
			return result
	var fmt_ver := _get_u16_le(all_bytes, 4)
	if fmt_ver > READER_MAX_VERSION:
		result.error = Err.UNSUPPORTED_VERSION
		result.format_version = fmt_ver
		return result
	result.format_version = fmt_ver
	result.created_utc = _get_i64_le(all_bytes, 8)
	result.modified_utc = _get_i64_le(all_bytes, 16)
	result.content_pack_version = _get_u32_le(all_bytes, 24)
	var stored_crc := _get_u32_le(all_bytes, 28)

	var payload_bytes := all_bytes.slice(HEADER_SIZE)
	var actual_crc := _crc32(payload_bytes)
	if stored_crc != actual_crc:
		result.error = Err.CRC_MISMATCH
		return result

	var world: Variant = _decode_payload(payload_bytes)
	if world == null:
		result.error = Err.CORRUPT_PAYLOAD
		return result
	result.world = world
	result.ok = true
	return result


static func _encode_payload(data: Dictionary) -> PackedByteArray:
	var json := JSON.stringify(data)
	return json.to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP)


static func _decode_payload(payload: PackedByteArray) -> Variant:
	var raw := payload.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	if raw.is_empty():
		return null
	var parsed: Variant = JSON.parse_string(raw.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return null
	return parsed


static func _put_u16_le(buf: PackedByteArray, offset: int, v: int) -> void:
	buf[offset] = v & 0xFF
	buf[offset + 1] = (v >> 8) & 0xFF


static func _put_u32_le(buf: PackedByteArray, offset: int, v: int) -> void:
	buf[offset] = v & 0xFF
	buf[offset + 1] = (v >> 8) & 0xFF
	buf[offset + 2] = (v >> 16) & 0xFF
	buf[offset + 3] = (v >> 24) & 0xFF


static func _put_i64_le(buf: PackedByteArray, offset: int, v: int) -> void:
	for i in 8:
		buf[offset + i] = (v >> (i * 8)) & 0xFF


static func _get_u16_le(buf: PackedByteArray, offset: int) -> int:
	return buf[offset] | (buf[offset + 1] << 8)


static func _get_u32_le(buf: PackedByteArray, offset: int) -> int:
	return buf[offset] | (buf[offset + 1] << 8) | (buf[offset + 2] << 16) | (buf[offset + 3] << 24)


static func _get_i64_le(buf: PackedByteArray, offset: int) -> int:
	var v := 0
	for i in 8:
		v |= buf[offset + i] << (i * 8)
	return v


static func _crc32(data: PackedByteArray) -> int:
	var crc := 0xFFFFFFFF
	for b in data:
		crc = crc ^ b
		for _i in 8:
			var mask := -(crc & 1)
			crc = (crc >> 1) ^ (0xEDB88320 & mask)
		crc = crc & 0xFFFFFFFF
	return (~crc) & 0xFFFFFFFF
