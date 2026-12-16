import 'dart:typed_data';

import 'package:airstream/services/wave_out_player.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _wav(List<int> samples, {bool extraChunk = false}) {
  final pcm = ByteData(samples.length * 2);
  for (var i = 0; i < samples.length; i++) {
    pcm.setInt16(i * 2, samples[i], Endian.little);
  }
  final builder = BytesBuilder();
  void tag(String value) => builder.add(value.codeUnits);
  void u32(int value) =>
      builder.add((ByteData(4)..setUint32(0, value, Endian.little))
          .buffer
          .asUint8List());
  void u16(int value) =>
      builder.add((ByteData(2)..setUint16(0, value, Endian.little))
          .buffer
          .asUint8List());
  tag('RIFF');
  u32(0);
  tag('WAVE');
  if (extraChunk) {
    tag('LIST');
    u32(3);
    builder.add([1, 2, 3, 0]);
  }
  tag('fmt ');
  u32(16);
  u16(1);
  u16(1);
  u32(8000);
  u32(16000);
  u16(2);
  u16(16);
  tag('data');
  u32(pcm.lengthInBytes);
  builder.add(pcm.buffer.asUint8List());
  return builder.toBytes();
}

void main() {
  test('parses PCM WAV with extra chunks and reports its duration', () {
    final wav = WavData.parse(_wav(List.filled(8000, 0), extraChunk: true))!;
    expect(wav.formatTag, 1);
    expect(wav.bitsPerSample, 16);
    expect(wav.duration, const Duration(seconds: 1));
  });

  test('rejects files that are not RIFF/WAVE', () {
    expect(WavData.parse(Uint8List.fromList('ID3hello world!'.codeUnits)),
        isNull);
  });

  test('scales 16-bit samples by volume without touching the source', () {
    final wav = WavData.parse(_wav([1000, -2000]))!;
    final scaled = ByteData.sublistView(wav.scaledSamples(0.5));
    expect(scaled.getInt16(0, Endian.little), 500);
    expect(scaled.getInt16(2, Endian.little), -1000);
    expect(ByteData.sublistView(wav.samples).getInt16(0, Endian.little), 1000);
  });
}
