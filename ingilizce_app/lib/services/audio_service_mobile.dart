import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:typed_data';

abstract class AudioServiceInterface {
  Future<void> playAsset(String assetPath);
  Future<void> stop();
  bool get isPlaying;
  void dispose();
}

class AudioServiceMobile implements AudioServiceInterface {
  static final AudioServiceMobile _instance = AudioServiceMobile._internal();
  factory AudioServiceMobile() => _instance;
  AudioServiceMobile._internal();

  FlutterSoundPlayer? _player;
  bool _isInitialized = false;

  Future<void> _initialize() async {
    if (_isInitialized) return;
    
    try {
      _player = FlutterSoundPlayer();
      await _player!.openPlayer();
      _isInitialized = true;
    } catch (e) {
      print('Mobil ses servisi başlatma hatası: $e');
    }
  }

  Future<void> playAsset(String assetPath) async {
    try {
      await _initialize();
      
      if (_player == null || !_isInitialized) {
        print('Ses çalar başlatılamadı');
        return;
      }

      // Önceki sesi durdur
      await stop();

      // Asset dosyasını geçici dizine kopyala
      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();
      
      final Directory tempDir = await getTemporaryDirectory();
      final String fileName = assetPath.split('/').last;
      final File tempFile = File('${tempDir.path}/$fileName');
      
      await tempFile.writeAsBytes(bytes);

      // Sesi çal
      await _player!.startPlayer(
        fromURI: tempFile.path,
        codec: Codec.mp3,
      );
      
    } catch (e) {
      print('Mobil ses çalma hatası: $e');
    }
  }

  Future<void> stop() async {
    try {
      if (_player != null && _player!.isPlaying) {
        await _player!.stopPlayer();
      }
    } catch (e) {
      print('Ses durdurma hatası: $e');
    }
  }

  bool get isPlaying => _player?.isPlaying ?? false;

  Future<void> dispose() async {
    try {
      await stop();
      if (_player != null) {
        await _player!.closePlayer();
        _player = null;
      }
      _isInitialized = false;
    } catch (e) {
      print('Ses servisi kapatma hatası: $e');
    }
  }
}
