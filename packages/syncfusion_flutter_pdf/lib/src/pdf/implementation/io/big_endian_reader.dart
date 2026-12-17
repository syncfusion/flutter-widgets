/// Big-endian binary reader used while parsing OpenType / TrueType
/// table records.
///
/// Mirrors the .NET `Syncfusion.Pdf.IO.BigEndianReader` class.  The
/// reader keeps an internal cursor that advances every time a value is
/// consumed; callers can [seek] to an arbitrary offset (relative to the
/// start of the buffer) before reading the next field.
///
/// All multi-byte reads are unsigned unless explicitly suffixed
/// (`readInt16`, `readInt32`).  Strings are read as raw ASCII bytes
/// (`readString`); the high-byte-first UTF-16 helper is
/// [readUtf16String].
class BigEndianReader {
  /// Creates a reader over [buffer].
  BigEndianReader(List<int> buffer) : _buffer = buffer;

  /// Creates a reader over a sub-range of [buffer].
  BigEndianReader.range(List<int> buffer, int offset, int length)
    : _buffer = buffer,
      position = offset,
      _length = length;

  /// Underlying byte storage.
  final List<int> _buffer;

  /// Current read cursor.
  int position = 0;

  /// Optional effective length when the reader is restricted to a
  /// sub-range of the buffer.
  int? _length;

  /// Returns the remaining byte count.
  int get remaining => (_length ?? _buffer.length) - position;

  /// Returns `true` if there is at least one byte left.
  bool get hasRemaining => remaining > 0;

  /// Moves the cursor to [offset] and returns the new position.
  int seek(int offset) {
    position = offset;
    return position;
  }

  /// Skips [count] bytes.
  void skip(int count) {
    position += count;
  }

  /// Reads an unsigned 8-bit integer.
  int readUInt8() {
    _checkAvailable(1);
    final int value = _buffer[position] & 0xff;
    position += 1;
    return value;
  }

  /// Reads a signed 8-bit integer.
  int readInt8() {
    final int v = readUInt8();
    return v > 127 ? v - 256 : v;
  }

  /// Reads an unsigned 16-bit integer.
  int readUInt16() {
    _checkAvailable(2);
    final int value =
        ((_buffer[position] & 0xff) << 8) | (_buffer[position + 1] & 0xff);
    position += 2;
    return value;
  }

  /// Reads a signed 16-bit integer.
  int readInt16() {
    final int v = readUInt16();
    return v > 0x7fff ? v - 0x10000 : v;
  }

  /// Reads an unsigned 32-bit integer.
  int readUInt32() {
    _checkAvailable(4);
    final int value =
        ((_buffer[position] & 0xff) << 24) |
        ((_buffer[position + 1] & 0xff) << 16) |
        ((_buffer[position + 2] & 0xff) << 8) |
        (_buffer[position + 3] & 0xff);
    position += 4;
    return value;
  }

  /// Reads a signed 32-bit integer.
  int readInt32() => readUInt32();

  /// Reads a 16.16 fixed-point number (returns the integer part).
  double readFixed() {
    final int major = readInt16();
    final int minor = readUInt16();
    return major + (minor / 16384.0);
  }

  /// Reads [count] raw bytes and returns them as a list.
  List<int> readBytes(int count) {
    _checkAvailable(count);
    final List<int> result = List<int>.filled(count, 0, growable: true);
    for (int i = 0; i < count; i++) {
      result[i] = _buffer[position + i] & 0xff;
    }
    position += count;
    return result;
  }

  /// Reads [count] unsigned 16-bit integers.
  List<int> readUInt16Array(int count) {
    final List<int> result = List<int>.filled(count, 0, growable: true);
    for (int i = 0; i < count; i++) {
      result[i] = readUInt16();
    }
    return result;
  }

  /// Reads [count] unsigned 32-bit integers.
  List<int> readUInt32Array(int count) {
    final List<int> result = List<int>.filled(count, 0, growable: true);
    for (int i = 0; i < count; i++) {
      result[i] = readUInt32();
    }
    return result;
  }

  /// Reads a 4-character OpenType tag (e.g. `"GSUB"`).
  String readTag() {
    _checkAvailable(4);
    final StringBuffer sb = StringBuffer();
    for (int i = 0; i < 4; i++) {
      sb.writeCharCode(_buffer[position + i] & 0xff);
    }
    position += 4;
    return sb.toString();
  }

  /// Reads an ASCII string of [length] bytes.
  String readString(int length) {
    _checkAvailable(length);
    final StringBuffer sb = StringBuffer();
    for (int i = 0; i < length; i++) {
      sb.writeCharCode(_buffer[position + i] & 0xff);
    }
    position += length;
    return sb.toString();
  }

  /// Reads a big-endian UTF-16 string of [length] code units.
  String readUtf16String(int length) {
    final StringBuffer sb = StringBuffer();
    for (int i = 0; i < length; i++) {
      final int high = readUInt16();
      if (i + 1 < length && high >= 0xd800 && high <= 0xdbff) {
        final int low = readUInt16();
        final int code = 0x10000 + ((high - 0xd800) << 10) + (low - 0xdc00);
        sb.writeCharCode(code);
        i++;
      } else {
        sb.writeCharCode(high);
      }
    }
    return sb.toString();
  }

  void _checkAvailable(int count) {
    if (remaining < count) {
      throw RangeError(
        'BigEndianReader: tried to read $count bytes but only $remaining remain at position $position',
      );
    }
  }
}
