import 'dart:html' as html;
import 'dart:async';

abstract class AudioServiceInterface {
  Future<void> playAsset(String assetPath);
  Future<void> stop();
  bool get isPlaying;
  void dispose();
}

class AudioServiceWeb implements AudioServiceInterface {
  static final AudioServiceWeb _instance = AudioServiceWeb._internal();
  factory AudioServiceWeb() => _instance;
  AudioServiceWeb._internal();

  html.AudioElement? _currentAudio;
  bool _isPlaying = false;

  Future<void> playAsset(String assetPath) async {
    try {
      // Önceki sesi durdur
      await stop();
      
      // Yeni ses dosyasını oluştur
      _currentAudio = html.AudioElement();
      _currentAudio!.src = assetPath;
      _currentAudio!.preload = 'auto';
      
      // Ses yüklenene kadar bekle
      final completer = Completer<void>();
      
      _currentAudio!.onCanPlayThrough.listen((_) {
        if (!completer.isCompleted) {
          completer.complete();
        }
      });
      
      _currentAudio!.onError.listen((error) {
        if (!completer.isCompleted) {
          completer.completeError('Ses yüklenemedi: $assetPath');
        }
      });
      
      // Ses yüklenme timeout'u
      Timer(const Duration(seconds: 5), () {
        if (!completer.isCompleted) {
          completer.completeError('Ses yükleme timeout: $assetPath');
        }
      });
      
      await completer.future;
      
      // Sesi çal
      _currentAudio!.currentTime = 0;
      await _currentAudio!.play();
      _isPlaying = true;
      
      // Ses bittiğinde temizle
      _currentAudio!.onEnded.listen((_) {
        _isPlaying = false;
      });
      
    } catch (e) {
      print('Web ses çalma hatası: $e');
      _isPlaying = false;
    }
  }

  Future<void> stop() async {
    if (_currentAudio != null) {
      _currentAudio!.pause();
      _currentAudio!.currentTime = 0;
      _currentAudio = null;
    }
    _isPlaying = false;
  }

  bool get isPlaying => _isPlaying;

  void dispose() {
    stop();
  }
}
