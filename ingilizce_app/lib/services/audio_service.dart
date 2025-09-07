import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static final AudioPlayer _preloadPlayer = AudioPlayer(); // Preload için ayrı player
  static bool _isPlaying = false;
  static final Map<String, bool> _preloadedAudios = {}; // Preload cache

  static Future<void> playAudio(String audioPath) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(audioPath.replaceAll('assets/', '')));
      _isPlaying = true;
    } catch (e) {
      debugPrint('Ses çalma hatası: $e');
    }
  }

  static Future<void> stopAudio() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
    } catch (e) {
      debugPrint('Ses durdurma hatası: $e');
    }
  }

  // Ses dosyasını preload et
  static Future<bool> preloadAudio(String audioPath) async {
    try {
      if (_preloadedAudios[audioPath] == true) {
        return true; // Zaten preload edilmiş
      }
      
      String cleanPath = audioPath.replaceAll('assets/', '');
      
      // Ses dosyasını sessizce yükle (0 volume ile çal ve hemen durdur)
      await _preloadPlayer.setVolume(0.0);
      await _preloadPlayer.play(AssetSource(cleanPath));
      await Future.delayed(const Duration(milliseconds: 10)); // Çok kısa bekleme
      await _preloadPlayer.stop();
      await _preloadPlayer.setVolume(1.0); // Volume'u geri getir
      
      _preloadedAudios[audioPath] = true;
      debugPrint('Ses preload edildi: $audioPath');
      return true;
    } catch (e) {
      debugPrint('Ses preload hatası: $audioPath - $e');
      return false;
    }
  }

  // Birden fazla ses dosyasını preload et
  static Future<void> preloadMultipleAudios(
    List<String> audioPaths, {
    Function(int loaded, int total)? onProgress,
  }) async {
    for (int i = 0; i < audioPaths.length; i++) {
      await preloadAudio(audioPaths[i]);
      onProgress?.call(i + 1, audioPaths.length);
      
      // Her 5 ses dosyasında bir kısa bekleme (performans için)
      if ((i + 1) % 5 == 0) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
    }
  }

  // Preload cache'ini temizle
  static void clearPreloadCache() {
    _preloadedAudios.clear();
  }

  // Ses dosyasının preload durumunu kontrol et
  static bool isAudioPreloaded(String audioPath) {
    return _preloadedAudios[audioPath] == true;
  }

  static bool get isPlaying => _isPlaying;

  static void dispose() {
    _audioPlayer.dispose();
    _preloadPlayer.dispose();
    _preloadedAudios.clear();
  }
}
