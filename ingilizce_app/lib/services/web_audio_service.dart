import 'dart:html' as html show AudioElement;

class WebAudioService {
  static html.AudioElement? _webAudio;

  static Future<void> playWebAudio(String webPath) async {
    // Önceki sesi durdur
    _webAudio?.pause();
    
    // Yeni ses oluştur
    _webAudio = html.AudioElement();
    _webAudio!.src = webPath;
    _webAudio!.preload = 'auto';
    
    await _webAudio!.play();
  }

  static Future<bool> preloadWebAudio(String webPath) async {
    try {
      final webAudio = html.AudioElement();
      webAudio.src = webPath;
      webAudio.preload = 'auto';
      webAudio.load();
      return true;
    } catch (e) {
      return false;
    }
  }

  static void stopWebAudio() {
    _webAudio?.pause();
    _webAudio?.currentTime = 0;
  }

  static bool get isWebPlaying {
    return _webAudio?.paused == false;
  }
}
