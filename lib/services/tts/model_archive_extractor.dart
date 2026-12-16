import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';

import 'tts_installation.dart';

class TtsModelArchiveExtractor {
  const TtsModelArchiveExtractor();

  Future<void> extract(
    String archivePath,
    String outputPath,
    TtsDownloadCancellation cancellation,
  ) async {
    if (await _extractWithSystemTar(archivePath, outputPath, cancellation)) {
      return;
    }
    final messages = ReceivePort();
    final errors = ReceivePort();
    final completion = Completer<void>();
    final isolate = await Isolate.spawn(
      _extractWorker,
      {
        'archive': archivePath,
        'output': outputPath,
        'reply': messages.sendPort
      },
      onError: errors.sendPort,
      errorsAreFatal: true,
    );
    final messageSubscription = messages.listen((dynamic message) {
      if (completion.isCompleted) return;
      message is String
          ? completion.completeError(StateError(message))
          : completion.complete();
    });
    final errorSubscription = errors.listen((dynamic error) {
      if (!completion.isCompleted) {
        completion.completeError(StateError('Model extraction failed: $error'));
      }
    });
    final timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (cancellation.isCancelled && !completion.isCompleted) {
        isolate.kill(priority: Isolate.immediate);
        completion.completeError(const TtsDownloadCancelledException());
      }
    });
    try {
      await completion.future;
    } finally {
      timer.cancel();
      isolate.kill(priority: Isolate.immediate);
      await messageSubscription.cancel();
      await errorSubscription.cancel();
      messages.close();
      errors.close();
    }
  }

  /// Windows ships bsdtar, whose native bzip2 is many times faster than the
  /// pure-Dart decoder (a 150 MB model took minutes in "Loading model").
  /// bsdtar refuses absolute paths and `..` entries unless told otherwise.
  /// Returns false when it is unavailable or fails, so Dart extracts instead.
  static Future<bool> _extractWithSystemTar(
    String archivePath,
    String outputPath,
    TtsDownloadCancellation cancellation,
  ) async {
    if (!Platform.isWindows) return false;
    final root = Platform.environment['SystemRoot'] ?? r'C:\Windows';
    final tar = File('$root\\System32\\tar.exe');
    if (!await tar.exists()) return false;
    await Directory(outputPath).create(recursive: true);
    final Process process;
    try {
      process = await Process.start(
          tar.path, ['-xjf', archivePath, '-C', outputPath],
          runInShell: false);
    } on ProcessException {
      return false;
    }
    unawaited(process.stdout.drain<void>());
    unawaited(process.stderr.drain<void>());
    final timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (cancellation.isCancelled) process.kill();
    });
    try {
      final exitCode = await process.exitCode;
      cancellation.throwIfCancelled();
      return exitCode == 0;
    } finally {
      timer.cancel();
    }
  }

  static Future<void> _extractWorker(Map<String, Object> message) async {
    final reply = message['reply']! as SendPort;
    try {
      await extractFileToDisk(
        message['archive']! as String,
        message['output']! as String,
      );
      reply.send(true);
    } catch (error, stack) {
      reply.send('$error\n$stack');
    }
  }
}
