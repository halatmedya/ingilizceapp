import 'package:flutter/foundation.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';
import 'dart:html' as html show AudioElement;

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  // Web için
  html.AudioElement? _webAudio;
  
  // Mobile için
  FlutterSoundPlayer? _mobilePlayer;
  bool _isInitialized = false;

  import 'package:flutter/foundation.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';
import 'dart:html' as html show AudioElement;

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  // Web için
  html.AudioElement? _webAudio;
  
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

  // Geriye uyumluluk için - eski method adı
  static Future<void> playAudio(String assetPath) async {
    await AudioService().playAsset(assetPath);
  }

  Future<void> _playWebAsset(String assetPath) async {
    // Önceki sesi durdur
    _webAudio?.pause();
    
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
    
    // Yeni ses oluştur
    _webAudio = html.AudioElement();
    _webAudio!.src = webPath;
    _webAudio!.preload = 'auto';
    
    await _webAudio!.play();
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

    // Sesi çal
    await _mobilePlayer!.startPlayer(
      fromDataBuffer: bytes,
      codec: Codec.mp3,
    );
  }

  Future<void> stopAudio() async {
    try {
      if (kIsWeb) {
        _webAudio?.pause();
        _webAudio?.currentTime = 0;
      } else {
        if (_mobilePlayer != null && _mobilePlayer!.isPlaying) {
          await _mobilePlayer!.stopPlayer();
        }
      }
    } catch (e) {
      debugPrint('Ses durdurma hatası: $e');
    }
  }

  // Static method for backward compatibility
  static Future<void> stop() async {
    await AudioService().stopAudio();
  }

  bool get isPlaying {
    if (kIsWeb) {
      return _webAudio?.paused == false;
    } else {
      return _mobilePlayer?.isPlaying ?? false;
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
