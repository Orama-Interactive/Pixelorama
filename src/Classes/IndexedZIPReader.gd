class_name IndexedZIPReader
extends RefCounted
## A drop-in replacement for [ZIPReader] that is optimized for archives with many files,
## such as .pxo files.
##
## [ZIPReader] scans the entire central directory every time [method read_file] or
## [method file_exists] gets called, making the loading of archives with N files O(N^2).
## This class parses the central directory once and stores the location of every file
## in a [Dictionary], so each lookup is O(1) and each read is a single seek.
## If the archive cannot be indexed (e.g. ZIP64) or an entry uses an unsupported
## compression method, it falls back to [ZIPReader].

const EOCD_SIGNATURE := 0x06054b50
const CENTRAL_HEADER_SIGNATURE := 0x02014b50
const LOCAL_HEADER_SIGNATURE := 0x04034b50
const EOCD_SIZE := 22
const MAX_COMMENT_SIZE := 0xFFFF
const METHOD_STORED := 0
const METHOD_DEFLATED := 8
const GZIP_HEADER := [0x1f, 0x8b, 0x08, 0, 0, 0, 0, 0, 0, 0xff]


class Entry:
	var method := 0
	var flags := 0
	var crc32 := 0
	var compressed_size := 0
	var uncompressed_size := 0
	var local_header_offset := 0


var _path := ""
var _file: FileAccess
var _entries: Dictionary[String, Entry] = {}
var _file_list := PackedStringArray()
var _is_indexed := false
var _fallback_reader: ZIPReader


func open(path: String) -> Error:
	close()
	_path = path
	_file = FileAccess.open(path, FileAccess.READ)
	if not is_instance_valid(_file):
		return _get_fallback_reader_error()
	_is_indexed = _build_index()
	if not _is_indexed:
		_entries.clear()
		_file_list.clear()
		_file = null
		return _get_fallback_reader_error()
	return OK


func close() -> Error:
	if is_instance_valid(_file):
		_file.close()
	_file = null
	_path = ""
	_entries.clear()
	_file_list.clear()
	_is_indexed = false
	if is_instance_valid(_fallback_reader):
		_fallback_reader.close()
		_fallback_reader = null
	return OK


func get_files() -> PackedStringArray:
	if _is_indexed:
		return _file_list
	var reader := _get_fallback_reader()
	if is_instance_valid(reader):
		return reader.get_files()
	return PackedStringArray()


func file_exists(path: String, case_sensitive := true) -> bool:
	if _is_indexed and case_sensitive:
		return _entries.has(path)
	var reader := _get_fallback_reader()
	if is_instance_valid(reader):
		return reader.file_exists(path, case_sensitive)
	return false


func read_file(path: String, case_sensitive := true) -> PackedByteArray:
	if _is_indexed and case_sensitive:
		var entry: Entry = _entries.get(path)
		if entry == null:
			return PackedByteArray()
		var result := _read_entry(entry)
		if result[0]:
			return result[1]
	var reader := _get_fallback_reader()
	if is_instance_valid(reader):
		return reader.read_file(path, case_sensitive)
	return PackedByteArray()


func _build_index() -> bool:
	var file_length := _file.get_length()
	if file_length < EOCD_SIZE:
		return false
	var tail_size := mini(file_length, EOCD_SIZE + MAX_COMMENT_SIZE)
	_file.seek(file_length - tail_size)
	var tail := _file.get_buffer(tail_size)
	var eocd_pos := -1
	for i in range(tail_size - EOCD_SIZE, -1, -1):
		if (
			tail.decode_u32(i) == EOCD_SIGNATURE 
			and i + EOCD_SIZE + tail.decode_u16(i + 20) == tail_size
		):
			eocd_pos = i
			break
	if eocd_pos == -1:
		return false
	var disk_number := tail.decode_u16(eocd_pos + 4)
	var cd_start_disk := tail.decode_u16(eocd_pos + 6)
	var entries_on_disk := tail.decode_u16(eocd_pos + 8)
	var entry_count := tail.decode_u16(eocd_pos + 10)
	if disk_number != 0 or cd_start_disk != 0 or entries_on_disk != entry_count:
		return false
	var cd_size := tail.decode_u32(eocd_pos + 12)
	var cd_offset := tail.decode_u32(eocd_pos + 16)
	# ZIP64 archives store these values elsewhere, leave them to ZIPReader.
	if entry_count == 0xFFFF or cd_size == 0xFFFFFFFF or cd_offset == 0xFFFFFFFF:
		return false
	if cd_offset + cd_size > file_length:
		return false
	_file.seek(cd_offset)
	var cd := _file.get_buffer(cd_size)
	if cd.size() != cd_size:
		return false
	var pos := 0
	for i in entry_count:
		if pos + 46 > cd_size or cd.decode_u32(pos) != CENTRAL_HEADER_SIGNATURE:
			return false
		var entry := Entry.new()
		entry.flags = cd.decode_u16(pos + 8)
		entry.method = cd.decode_u16(pos + 10)
		entry.crc32 = cd.decode_u32(pos + 16)
		entry.compressed_size = cd.decode_u32(pos + 20)
		entry.uncompressed_size = cd.decode_u32(pos + 24)
		var name_length := cd.decode_u16(pos + 28)
		var extra_length := cd.decode_u16(pos + 30)
		var comment_length := cd.decode_u16(pos + 32)
		entry.local_header_offset = cd.decode_u32(pos + 42)
		if (
			entry.compressed_size == 0xFFFFFFFF
			or entry.uncompressed_size == 0xFFFFFFFF
			or entry.local_header_offset == 0xFFFFFFFF
		):
			return false
		var next_pos := pos + 46 + name_length + extra_length + comment_length
		if next_pos > cd_size:
			return false
		var entry_name := cd.slice(pos + 46, pos + 46 + name_length).get_string_from_utf8()
		if not _entries.has(entry_name):
			_entries[entry_name] = entry
		_file_list.append(entry_name)
		pos += 46 + name_length + extra_length + comment_length
	return true


## Returns [code][success, data][/code]. On failure, the caller should use the fallback reader.
func _read_entry(entry: Entry) -> Array:
	var encrypted := (entry.flags & 1) != 0
	if encrypted or entry.method not in [METHOD_STORED, METHOD_DEFLATED]:
		return [false, PackedByteArray()]
	if entry.method == METHOD_STORED and entry.compressed_size != entry.uncompressed_size:
		return [false, PackedByteArray()]
	_file.seek(entry.local_header_offset)
	var local_header := _file.get_buffer(30)
	if local_header.size() != 30 or local_header.decode_u32(0) != LOCAL_HEADER_SIGNATURE:
		return [false, PackedByteArray()]
	var name_length := local_header.decode_u16(26)
	var extra_length := local_header.decode_u16(28)
	_file.seek(entry.local_header_offset + 30 + name_length + extra_length)
	var data := _file.get_buffer(entry.compressed_size)
	if data.size() != entry.compressed_size:
		return [false, PackedByteArray()]
	if entry.uncompressed_size == 0:
		return [true, PackedByteArray()]
	if entry.method == METHOD_STORED:
		return [true, data]
	# ZIP entries contain raw DEFLATE streams, which Godot can't decompress directly.
	# Wrapping them in a gzip container works, since the central directory
	# provides the CRC32 and the uncompressed size required by the gzip trailer.
	var gzip_data := PackedByteArray(GZIP_HEADER)
	gzip_data.append_array(data)
	var trailer := PackedByteArray()
	trailer.resize(8)
	trailer.encode_u32(0, entry.crc32)
	trailer.encode_u32(4, entry.uncompressed_size)
	gzip_data.append_array(trailer)
	var decompressed := gzip_data.decompress(entry.uncompressed_size, FileAccess.COMPRESSION_GZIP)
	if decompressed.size() != entry.uncompressed_size:
		return [false, PackedByteArray()]
	return [true, decompressed]


func _get_fallback_reader() -> ZIPReader:
	if is_instance_valid(_fallback_reader):
		return _fallback_reader
	if _path.is_empty():
		return null
	var reader := ZIPReader.new()
	if reader.open(_path) != OK:
		return null
	_fallback_reader = reader
	return _fallback_reader


func _get_fallback_reader_error() -> Error:
	if is_instance_valid(_fallback_reader):
		return OK
	var reader := ZIPReader.new()
	var err := reader.open(_path)
	if err == OK:
		_fallback_reader = reader
	return err
