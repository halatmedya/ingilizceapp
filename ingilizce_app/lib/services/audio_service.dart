import 'package:flutter/foundation.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';

// Koşullu web import
import 'web_audio_service.dart' if (dart.library.io) 'mobile_audio_service.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  // Mobile için
  FlutterSoundPlayer? _mobilePlayer;
  bool _isInitialized = false;
  static final Map<String, bool> _preloadedAudios = {}; // Preload cache

  Future<void> _initializeMobile() async {
    if (_isInitialized) return;
    
    try {
      _mobilePlayer = FlutterSoundPlayer();
      await _mobilePlayer!.openPlayer();
      _isInitialized = true;
    } catch (e) {
      debugPrint('Mobile ses servisi başlatma hatası: $e');
    }
  }

  static Future<void> playAudio(String assetPath) async {
    await AudioService().playAsset(assetPath);
  }

  Future<void> playAsset(String assetPath) async {
    try {
      debugPrint('Ses çalınmaya çalışılıyor: $assetPath');
      
      if (kIsWeb) {
        await _playWebAsset(assetPath);
      } else {
        await _playMobileAsset(assetPath);
      }
      
      debugPrint('Ses başarıyla çalınıyor: $assetPath');
    } catch (e) {
      debugPrint('Ses çalma hatası: $e');
    }
  }

  Future<void> _playWebAsset(String assetPath) async {
    // Web için Flutter asset path format'ı: assets/assets/ses/file.wav
    String webPath;
    
    if (assetPath.startsWith('assets/ses/')) {
      // assets/ses/Baby.wav -> assets/assets/ses/Baby.wav
      webPath = 'assets/$assetPath';
    } else if (assetPath.startsWith('assets/')) {
      // assets/... -> assets/assets/...
      webPath = 'assets/$assetPath';
    } else {
      // Baby.wav -> assets/assets/ses/Baby.wav
      webPath = 'assets/assets/ses/$assetPath';
    }
    
    debugPrint('Web ses yolu: $webPath');
    
    // Web Audio Service kullan
    await WebAudioService.playWebAudio(webPath);
  }

  Future<void> _playMobileAsset(String assetPath) async {
    await _initializeMobile();
    
    if (_mobilePlayer == null) return;
    
    // Önceki sesi durdur
    if (_mobilePlayer!.isPlaying) {
      await _mobilePlayer!.stopPlayer();
    }

    // Asset'ten bytes oku
    final ByteData data = await rootBundle.load(assetPath);
    final Uint8List bytes = data.buffer.asUint8List();

    // Sesi çal (wav dosyaları için)
    await _mobilePlayer!.startPlayer(
      fromDataBuffer: bytes,
      codec: Codec.pcm16WAV,
    );
  }

  static Future<void> stopAudio() async {
    await AudioService().stop();
  }

  Future<void> stop() async {
    try {
      if (kIsWeb) {
        WebAudioService.stopWebAudio();
      } else {
        if (_mobilePlayer != null && _mobilePlayer!.isPlaying) {
          await _mobilePlayer!.stopPlayer();
        }
      }
    } catch (e) {
      debugPrint('Ses durdurma hatası: $e');
    }
  }

  bool get isPlaying {
    if (kIsWeb) {
      return WebAudioService.isWebPlaying;
    } else {
      return _mobilePlayer?.isPlaying ?? false;
    }
  }

  static bool get isCurrentlyPlaying => AudioService().isPlaying;

  // Ses dosyasını preload et
  static Future<bool> preloadAudio(String audioPath) async {
    try {
      if (_preloadedAudios.containsKey(audioPath)) {
        return _preloadedAudios[audioPath]!;
      }

      debugPrint('Ses preload ediliyor: $audioPath');
      
      if (kIsWeb) {
        // Web için preload
        final webAudio = html.AudioElement();
        String webPath;
        
        if (audioPath.startsWith('assets/ses/')) {
          webPath = 'assets/$audioPath';
        } else if (audioPath.startsWith('assets/')) {
          webPath = 'assets/$audioPath';
        } else {
          webPath = 'assets/assets/ses/$audioPath';
        }
        
        webAudio.src = webPath;
        webAudio.preload = 'auto';
        webAudio.load();
      } else {
        // Mobile için preload (sadece varlığını kontrol et)
        await rootBundle.load(audioPath);
      }
      
      _preloadedAudios[audioPath] = true;
      debugPrint('Ses başarıyla preload edildi: $audioPath');
      return true;
    } catch (e) {
      debugPrint('Ses preload hatası: $audioPath - $e');
      _preloadedAudios[audioPath] = false;
      return false;
    }
  }

  // Çoklu ses dosyalarını preload et
  static Future<List<bool>> preloadMultipleAudios(List<String> audioPaths) async {
    try {
      debugPrint('${audioPaths.length} ses dosyası preload ediliyor');
      
      List<Future<bool>> futures = audioPaths.map((path) => preloadAudio(path)).toList();
      List<bool> results = await Future.wait(futures);
      
      int successCount = results.where((result) => result).length;
      debugPrint('$successCount/${audioPaths.length} ses dosyası başarıyla preload edildi');
      
      return results;
    } catch (e) {
      debugPrint('Çoklu ses preload hatası: $e');
      return List.filled(audioPaths.length, false);
    }
  }

  static void dispose() {
    AudioService()._dispose();
  }

  Future<void> _dispose() async {
    try {
      await stop();
      
      if (!kIsWeb && _mobilePlayer != null) {
        await _mobilePlayer!.closePlayer();
        _mobilePlayer = null;
        _isInitialized = false;
      }
      
      if (kIsWeb) {
        _webAudio = null;
      }
    } catch (e) {
      debugPrint('Ses servisi kapatma hatası: $e');
    }
  }
}
