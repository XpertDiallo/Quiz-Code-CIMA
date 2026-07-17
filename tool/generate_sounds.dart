import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const _sampleRate = 22050;

void main() {
  final output = Directory('assets/audio')..createSync(recursive: true);
  _writeWave('${output.path}/applause.wav', _applause());
  _writeWave('${output.path}/wrong_hooo.wav', _wrongHooo());
  _writeWave('${output.path}/countdown.wav', _countdown());
  stdout.writeln('Sons originaux générés dans ${output.path}.');
}

List<double> _applause() {
  const duration = 2.35;
  final samples = List<double>.filled((_sampleRate * duration).round(), 0);
  final random = Random(2019);
  final clapTimes = <double>[
    0.03,
    0.10,
    0.16,
    0.24,
    0.31,
    0.39,
    0.49,
    0.57,
    0.68,
    0.78,
    0.89,
    1.02,
    1.14,
    1.28,
    1.43,
    1.58,
    1.75,
    1.94,
    2.12,
  ];
  for (final start in clapTimes) {
    final length = (0.075 * _sampleRate).round();
    var previousNoise = 0.0;
    for (var index = 0; index < length; index++) {
      final target = (start * _sampleRate).round() + index;
      if (target >= samples.length) break;
      final noise = random.nextDouble() * 2 - 1;
      final brightNoise = noise - previousNoise * 0.62;
      previousNoise = noise;
      final envelope = exp(-index / (_sampleRate * 0.021));
      final body = sin(
        2 * pi * (165 + random.nextDouble() * 70) * index / _sampleRate,
      );
      samples[target] += (brightNoise * 0.25 + body * 0.12) * envelope;
    }
  }
  for (var index = 0; index < samples.length; index++) {
    final time = index / _sampleRate;
    final room =
        (random.nextDouble() * 2 - 1) *
        0.025 *
        sin(pi * min(time / duration, 1));
    samples[index] = (samples[index] + room).clamp(-0.92, 0.92);
  }
  return samples;
}

List<double> _wrongHooo() {
  const duration = 1.85;
  final samples = List<double>.filled((_sampleRate * duration).round(), 0);
  final random = Random(42);
  final phases = List<double>.filled(4, 0);
  const voiceOffsets = [-13.0, -4.0, 5.0, 12.0];
  for (var index = 0; index < samples.length; index++) {
    final time = index / _sampleRate;
    final progress = time / duration;
    final attack = min(time / 0.16, 1);
    final release = min((duration - time) / 0.35, 1);
    final envelope =
        attack * release * (0.82 + 0.18 * sin(2 * pi * 4.2 * time));
    var mixed = 0.0;
    for (var voice = 0; voice < voiceOffsets.length; voice++) {
      final frequency = 154 - 48 * progress + voiceOffsets[voice];
      phases[voice] += 2 * pi * frequency / _sampleRate;
      mixed += sin(phases[voice]) * 0.19;
      mixed += sin(phases[voice] * 2.02) * 0.055;
      mixed += sin(phases[voice] * 3.95) * 0.025;
    }
    final breath = (random.nextDouble() * 2 - 1) * 0.018;
    samples[index] = ((mixed + breath) * envelope).clamp(-0.9, 0.9);
  }
  return samples;
}

List<double> _countdown() {
  const duration = 5.12;
  final samples = List<double>.filled((_sampleRate * duration).round(), 0);
  for (var beat = 0; beat < 5; beat++) {
    final start = (beat * _sampleRate).round();
    final beepLength = ((beat == 4 ? 0.24 : 0.14) * _sampleRate).round();
    final frequency = beat == 4 ? 1180.0 : 880.0;
    for (var index = 0; index < beepLength; index++) {
      final target = start + index;
      final time = index / _sampleRate;
      final attack = min(time / 0.012, 1);
      final release = min((beepLength - index) / (_sampleRate * 0.055), 1);
      final envelope = attack * release;
      samples[target] =
          (sin(2 * pi * frequency * time) * 0.43 +
              sin(2 * pi * frequency * 2 * time) * 0.08) *
          envelope;
    }
  }
  return samples;
}

void _writeWave(String path, List<double> samples) {
  const channels = 1;
  const bitsPerSample = 16;
  const bytesPerSample = bitsPerSample ~/ 8;
  final dataLength = samples.length * bytesPerSample;
  final bytes = BytesBuilder();

  void ascii(String value) => bytes.add(value.codeUnits);
  void uint16(int value) {
    final data = ByteData(2)..setUint16(0, value, Endian.little);
    bytes.add(data.buffer.asUint8List());
  }

  void uint32(int value) {
    final data = ByteData(4)..setUint32(0, value, Endian.little);
    bytes.add(data.buffer.asUint8List());
  }

  ascii('RIFF');
  uint32(36 + dataLength);
  ascii('WAVE');
  ascii('fmt ');
  uint32(16);
  uint16(1);
  uint16(channels);
  uint32(_sampleRate);
  uint32(_sampleRate * channels * bytesPerSample);
  uint16(channels * bytesPerSample);
  uint16(bitsPerSample);
  ascii('data');
  uint32(dataLength);
  for (final sample in samples) {
    final data = ByteData(2)
      ..setInt16(0, (sample.clamp(-1.0, 1.0) * 32767).round(), Endian.little);
    bytes.add(data.buffer.asUint8List());
  }
  File(path).writeAsBytesSync(bytes.takeBytes(), flush: true);
}
