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

  static Future<void> stopAudio() async {
    await AudioService().stop();
  }

  Future<void> stop() async {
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

  bool get isPlaying {
    if (kIsWeb) {
      return _webAudio?.paused == false;
    } else {
      return _mobilePlayer?.isPlaying ?? false;
    }
  }

  static bool get isPlaying => AudioService()._isPlaying();
  
  bool _isPlaying() {
    if (kIsWeb) {
      return _webAudio?.paused == false;
    } else {
      return _mobilePlayer?.isPlaying ?? false;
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
