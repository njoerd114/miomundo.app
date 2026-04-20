class_name MioSaveFormat
extends RefCounted

const MAGIC_BYTES: Array[int] = [0x4D, 0x49, 0x4F, 0x00]
const HEADER_SIZE := 64
const FORMAT_VERSION := 1
const READER_MAX_VERSION := 1

const ENTRY_MANIFEST := "manifest.json"
const ENTRY_WORLD := "world.json"
const ENTRY_INVENTORY := "inventory.json"

enum Err {
	OK,
	NOT_A_MIO_FILE,
	UNSUPPORTED_VERSION,
	CORRUPT_HEADER,
	CORRUPT_PAYLOAD,
	CRC_MISMATCH,
	WRITE_FAILED,
}


static func write(path: String, world_data: Dictionary, inventory_data: Dictionary = {}, content_pack_version: int = 1, created_utc: int = 0) -> int:
	var now := int(Time.get_unix_time_from_system())
	var created := created_utc if created_utc > 0 else now
	var flags := 0

	var sorted_entry_names: Array = [ENTRY_MANIFEST, ENTRY_WORLD, ENTRY_INVENTORY]
	sorted_entry_names.sort()

	var manifest: Dictionary = {
		"format_version": FORMAT_VERSION,
		"flags": flags,
		"content_pack_version": content_pack_version,
		"created_utc": created,
		"modified_utc": now,
		"header_size": HEADER_SIZE,
		"entries": sorted_entry_names,
	}
	var entries_to_write: Dictionary = {}
	entries_to_write[ENTRY_MANIFEST] = _encode_entry(manifest)
	entries_to_write[ENTRY_WORLD] = _encode_entry(world_data)
	entries_to_write[ENTRY_INVENTORY] = _encode_entry(inventory_data)
	var archive_bytes := _build_archive(entries_to_write)
	var crc := _crc32(archive_bytes)

	var header := PackedByteArray()
	header.resize(HEADER_SIZE)
	for i in 4:
		header[i] = MAGIC_BYTES[i]
	_put_u16_le(header, 4, FORMAT_VERSION)
	_put_u16_le(header, 6, flags)
	_put_i64_le(header, 8, created)
	_put_i64_le(header, 16, now)
	_put_u32_le(header, 24, content_pack_version)
	_put_u32_le(header, 28, crc)

	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return Err.WRITE_FAILED
	f.store_buffer(header)
	f.store_buffer(archive_bytes)
	return Err.OK


static func read(path: String) -> Dictionary:
	var result: Dictionary = {
		"ok": false,
		"error": Err.OK,
		"format_version": 0,
		"content_pack_version": 0,
		"created_utc": 0,
		"modified_utc": 0,
		"manifest": {},
		"world": {},
		"inventory": {},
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

	var archive_bytes := all_bytes.slice(HEADER_SIZE)
	var actual_crc := _crc32(archive_bytes)
	if stored_crc != actual_crc:
		result.error = Err.CRC_MISMATCH
		return result

	var entries_variant: Variant = _parse_archive(archive_bytes)
	if entries_variant == null or typeof(entries_variant) != TYPE_DICTIONARY:
		result.error = Err.CORRUPT_PAYLOAD
		return result
	var entries: Dictionary = entries_variant
	result.manifest = _decode_entry(entries.get(ENTRY_MANIFEST, PackedByteArray()))
	result.world = _decode_entry(entries.get(ENTRY_WORLD, PackedByteArray()))
	result.inventory = _decode_entry(entries.get(ENTRY_INVENTORY, PackedByteArray()))
	result.ok = true
	return result


static func _encode_entry(data: Dictionary) -> PackedByteArray:
	var json := JSON.stringify(data)
	return json.to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP)


static func _decode_entry(gz_bytes: PackedByteArray) -> Dictionary:
	if gz_bytes.is_empty():
		return {}
	var raw := gz_bytes.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	if raw.is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(raw.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


static func _build_archive(entries: Dictionary) -> PackedByteArray:
	var buf := PackedByteArray()
	var names: Array = entries.keys()
	names.sort()
	_append_u32_le(buf, names.size())
	for n: String in names:
		var name_bytes := n.to_utf8_buffer()
		_append_u16_le(buf, name_bytes.size())
		buf.append_array(name_bytes)
		var payload: PackedByteArray = entries[n]
		_append_u32_le(buf, payload.size())
		buf.append_array(payload)
	return buf


static func _parse_archive(buf: PackedByteArray) -> Variant:
	if buf.size() < 4:
		return null
	var out: Dictionary = {}
	var offset := 0
	var count := _get_u32_le(buf, offset)
	offset += 4
	for _i in count:
		if offset + 2 > buf.size():
			return null
		var name_len := _get_u16_le(buf, offset)
		offset += 2
		if offset + name_len > buf.size():
			return null
		var name_bytes := buf.slice(offset, offset + name_len)
		offset += name_len
		var name := name_bytes.get_string_from_utf8()
		if offset + 4 > buf.size():
			return null
		var payload_len := _get_u32_le(buf, offset)
		offset += 4
		if offset + payload_len > buf.size():
			return null
		out[name] = buf.slice(offset, offset + payload_len)
		offset += payload_len
	return out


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


static func _append_u16_le(buf: PackedByteArray, v: int) -> void:
	buf.append(v & 0xFF)
	buf.append((v >> 8) & 0xFF)


static func _append_u32_le(buf: PackedByteArray, v: int) -> void:
	buf.append(v & 0xFF)
	buf.append((v >> 8) & 0xFF)
	buf.append((v >> 16) & 0xFF)
	buf.append((v >> 24) & 0xFF)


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
