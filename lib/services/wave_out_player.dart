import 'dart:async';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

final class _WaveHeader extends Struct {
  external Pointer<Uint8> data;
  @Uint32()
  external int bufferLength;
  @Uint32()
  external int bytesRecorded;
  @IntPtr()
  external int user;
  @Uint32()
  external int flags;
  @Uint32()
  external int loops;
  external Pointer<Void> next;
  @IntPtr()
  external int reserved;
}

typedef _GetNumDevsNative = Uint32 Function();
typedef _GetNumDevs = int Function();
typedef _GetCapsNative = Uint32 Function(IntPtr, Pointer<Uint8>, Uint32);
typedef _GetCaps = int Function(int, Pointer<Uint8>, int);
typedef _OpenNative = Uint32 Function(
    Pointer<IntPtr>, Uint32, Pointer<Uint8>, IntPtr, IntPtr, Uint32);
typedef _Open = int Function(
    Pointer<IntPtr>, int, Pointer<Uint8>, int, int, int);
typedef _HeaderNative = Uint32 Function(IntPtr, Pointer<_WaveHeader>, Uint32);
typedef _Header = int Function(int, Pointer<_WaveHeader>, int);
typedef _HandleNative = Uint32 Function(IntPtr);
typedef _Handle = int Function(int);

typedef _MessageNative = Uint32 Function(IntPtr, Uint32, IntPtr, IntPtr);
typedef _Message = int Function(int, int, int, int);
typedef _RegGetValueNative = Int32 Function(IntPtr, Pointer<Utf16>,
    Pointer<Utf16>, Uint32, Pointer<Uint32>, Pointer<Uint8>, Pointer<Uint32>);
typedef _RegGetValue = int Function(int, Pointer<Utf16>, Pointer<Utf16>, int,
    Pointer<Uint32>, Pointer<Uint8>, Pointer<Uint32>);

/// A Windows playback device as AirStream lists it.
class AudioOutputDevice {
  const AudioOutputDevice({
    required this.id,
    required this.shortName,
    required this.name,
    required this.detail,
  });

  /// waveOut index; changes when devices are plugged in or out.
  final int id;

  /// waveOut's own name, cut at 31 characters.
  final String shortName;

  /// Endpoint description, e.g. "SteelSeries Sonar - Chat".
  final String name;

  /// Adapter name, e.g. "SteelSeries Sonar Virtual Audio Device".
  final String detail;

  /// Saved in settings; the same text Windows shows in its sound settings.
  String get fullName => detail.isEmpty ? name : '$name ($detail)';
}

/// Decoded RIFF/WAVE file: the raw `fmt ` chunk and the sample bytes.
class WavData {
  WavData(this.format, this.samples);
  final Uint8List format;
  final Uint8List samples;

  int get formatTag => ByteData.sublistView(format).getUint16(0, Endian.little);
  int get byteRate => ByteData.sublistView(format).getUint32(8, Endian.little);
  int get bitsPerSample =>
      ByteData.sublistView(format).getUint16(14, Endian.little);

  Duration get duration => byteRate == 0
      ? Duration.zero
      : Duration(
          microseconds:
              samples.length * Duration.microsecondsPerSecond ~/ byteRate);

  /// Returns null for anything that is not a playable RIFF/WAVE file.
  static WavData? parse(Uint8List bytes) {
    if (bytes.length < 12) return null;
    final data = ByteData.sublistView(bytes);
    String tag(int at) => String.fromCharCodes(bytes, at, at + 4);
    if (tag(0) != 'RIFF' || tag(8) != 'WAVE') return null;
    Uint8List? format;
    Uint8List? samples;
    var offset = 12;
    while (offset + 8 <= bytes.length) {
      final id = tag(offset);
      final size = data.getUint32(offset + 4, Endian.little);
      final start = offset + 8;
      final end = (start + size).clamp(start, bytes.length);
      if (id == 'fmt ' && size >= 16) {
        format = Uint8List.sublistView(bytes, start, end);
      } else if (id == 'data') {
        samples = Uint8List.sublistView(bytes, start, end);
      }
      offset = start + size + (size.isOdd ? 1 : 0);
    }
    if (format == null || samples == null) return null;
    return WavData(format, samples);
  }

  /// Copies the samples scaled by [volume]; formats it can't scale are copied.
  Uint8List scaledSamples(double volume) {
    final out = Uint8List.fromList(samples);
    if (volume >= 0.999) return out;
    final v = volume.clamp(0.0, 1.0);
    final view = ByteData.sublistView(out);
    final tag = formatTag;
    final extensible = tag == 0xFFFE;
    final bits = bitsPerSample;
    if ((tag == 1 || extensible) && bits == 16) {
      for (var i = 0; i + 1 < out.length; i += 2) {
        view.setInt16(
            i, (view.getInt16(i, Endian.little) * v).round(), Endian.little);
      }
    } else if ((tag == 3 || extensible) && bits == 32) {
      for (var i = 0; i + 3 < out.length; i += 4) {
        view.setFloat32(
            i, view.getFloat32(i, Endian.little) * v, Endian.little);
      }
    } else if (tag == 1 && bits == 8) {
      for (var i = 0; i < out.length; i++) {
        out[i] = (128 + (out[i] - 128) * v).round().clamp(0, 255);
      }
    }
    return out;
  }
}

/// Plays PCM WAV data on a specific Windows output device through waveOut.
///
/// PlaySound and MCI always follow the system default device, so apps like
/// SteelSeries Sonar can't put AirStream on its own channel; this can.
class WaveOutPlayer {
  static const _waveMapper = 0xFFFFFFFF;
  static const _headerDone = 0x00000001;
  static const _capsSize = 84;

  static final _winmm = DynamicLibrary.open('winmm.dll');
  static final _numDevs = _winmm
      .lookupFunction<_GetNumDevsNative, _GetNumDevs>('waveOutGetNumDevs');
  static final _caps =
      _winmm.lookupFunction<_GetCapsNative, _GetCaps>('waveOutGetDevCapsW');
  static final _open = _winmm.lookupFunction<_OpenNative, _Open>('waveOutOpen');
  static final _prepare =
      _winmm.lookupFunction<_HeaderNative, _Header>('waveOutPrepareHeader');
  static final _unprepare =
      _winmm.lookupFunction<_HeaderNative, _Header>('waveOutUnprepareHeader');
  static final _write =
      _winmm.lookupFunction<_HeaderNative, _Header>('waveOutWrite');
  static final _reset =
      _winmm.lookupFunction<_HandleNative, _Handle>('waveOutReset');
  static final _close =
      _winmm.lookupFunction<_HandleNative, _Handle>('waveOutClose');

  static final _message =
      _winmm.lookupFunction<_MessageNative, _Message>('waveOutMessage');
  static const _queryInstanceIdSize = 0x0800 + 18;
  static const _queryInstanceId = 0x0800 + 17;

  /// Output devices in waveOut order, with their full Windows names.
  static List<AudioOutputDevice> devices() {
    final result = <AudioOutputDevice>[];
    final caps = calloc<Uint8>(_capsSize);
    try {
      final count = _numDevs();
      for (var id = 0; id < count; id++) {
        if (_caps(id, caps, _capsSize) != 0) continue;
        final shortName = (caps + 8).cast<Utf16>().toDartString();
        final names = _endpointNames(id);
        result.add(AudioOutputDevice(
          id: id,
          shortName: shortName,
          name: names?.$1 ?? shortName,
          detail: names?.$2 ?? '',
        ));
      }
    } finally {
      calloc.free(caps);
    }
    return result;
  }

  /// The waveOut id for a saved device name, or null when it is not present.
  static int? deviceId(String name) {
    for (final device in devices()) {
      if (device.fullName == name || device.shortName == name) return device.id;
    }
    return null;
  }

  /// waveOut names are cut at 31 characters, so read the endpoint's own
  /// description ("SteelSeries Sonar - Chat") and adapter name from the
  /// registry, the same strings the Windows sound settings show.
  static (String, String)? _endpointNames(int id) {
    final size = calloc<Uint32>();
    Pointer<Uint16>? buffer;
    try {
      if (_message(id, _queryInstanceIdSize, size.address, 0) != 0 ||
          size.value == 0) {
        return null;
      }
      buffer = calloc<Uint16>(size.value ~/ 2 + 1);
      if (_message(id, _queryInstanceId, buffer.address, size.value) != 0) {
        return null;
      }
      final endpoint = buffer.cast<Utf16>().toDartString();
      final split = endpoint.lastIndexOf('}.{');
      if (split < 0) return null;
      final key = r'SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio'
          '\\Render\\${endpoint.substring(split + 2)}\\Properties';
      final description =
          _registryString(key, '{a45c254e-df1c-4efd-8020-67d146a850e0},2');
      if (description == null || description.isEmpty) return null;
      final adapter =
          _registryString(key, '{b3f8fa53-0004-438e-9003-51a46e139bfc},6');
      return (description, adapter ?? '');
    } catch (_) {
      return null;
    } finally {
      calloc.free(size);
      if (buffer != null) calloc.free(buffer);
    }
  }

  static final _advapi = DynamicLibrary.open('advapi32.dll');
  static final _regGetValue =
      _advapi.lookupFunction<_RegGetValueNative, _RegGetValue>('RegGetValueW');

  static String? _registryString(String key, String value) {
    const localMachine = -2147483646; // HKEY_LOCAL_MACHINE, sign-extended.
    const stringOnly = 0x00000002;
    final keyPtr = key.toNativeUtf16();
    final valuePtr = value.toNativeUtf16();
    final size = calloc<Uint32>()..value = 1024;
    final data = calloc<Uint8>(1024);
    try {
      final status = _regGetValue(
          localMachine, keyPtr, valuePtr, stringOnly, nullptr, data, size);
      return status == 0 ? data.cast<Utf16>().toDartString() : null;
    } finally {
      calloc.free(keyPtr);
      calloc.free(valuePtr);
      calloc.free(size);
      calloc.free(data);
    }
  }

  int? _handle;
  Pointer<_WaveHeader>? _header;
  Pointer<Uint8>? _buffer;
  Pointer<Uint8>? _format;
  Timer? _poll;
  Completer<void>? _done;

  /// Plays until the buffer finishes, [stop] is called or [timeout] passes.
  Future<void> play(WavData wav,
      {int? deviceId, double volume = 1, required Duration timeout}) async {
    stop();
    final samples = wav.scaledSamples(volume);
    final formatLength = wav.format.length < 18 ? 18 : wav.format.length;
    final format = calloc<Uint8>(formatLength)
      ..asTypedList(formatLength).setAll(0, wav.format);
    final buffer = calloc<Uint8>(samples.length)
      ..asTypedList(samples.length).setAll(0, samples);
    final header = calloc<_WaveHeader>()
      ..ref.data = buffer
      ..ref.bufferLength = samples.length;
    final handleOut = calloc<IntPtr>();
    _format = format;
    _buffer = buffer;
    _header = header;
    try {
      final opened = _open(handleOut, deviceId ?? _waveMapper, format, 0, 0, 0);
      if (opened != 0) throw StateError('waveOutOpen failed ($opened)');
      final handle = handleOut.value;
      _handle = handle;
      if (_prepare(handle, header, sizeOf<_WaveHeader>()) != 0 ||
          _write(handle, header, sizeOf<_WaveHeader>()) != 0) {
        throw StateError('waveOutWrite failed');
      }
    } catch (_) {
      calloc.free(handleOut);
      stop();
      rethrow;
    }
    calloc.free(handleOut);
    final done = Completer<void>();
    _done = done;
    _poll = Timer.periodic(const Duration(milliseconds: 40), (_) {
      if (_header != header || header.ref.flags & _headerDone != 0) {
        if (!done.isCompleted) done.complete();
      }
    });
    try {
      await done.future.timeout(timeout);
    } finally {
      if (identical(_done, done)) stop();
    }
  }

  /// Stops playback and frees the native buffers.
  void stop() {
    _poll?.cancel();
    _poll = null;
    final handle = _handle;
    final header = _header;
    _handle = null;
    _header = null;
    if (handle != null) {
      _reset(handle);
      if (header != null) _unprepare(handle, header, sizeOf<_WaveHeader>());
      _close(handle);
    }
    if (header != null) calloc.free(header);
    final buffer = _buffer;
    final format = _format;
    _buffer = null;
    _format = null;
    if (buffer != null) calloc.free(buffer);
    if (format != null) calloc.free(format);
    final done = _done;
    _done = null;
    if (done != null && !done.isCompleted) done.complete();
  }
}
