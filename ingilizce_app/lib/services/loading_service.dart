import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class LoadingService {
  static bool _isLoading = true;
  static double _progress = 0.0;
  static String _loadingText = 'Uygulama başlatılıyor...';
  static List<VoidCallback> _listeners = [];

  static bool get isLoading => _isLoading;
  static double get progress => _progress;
  static String get loadingText => _loadingText;

  static void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  static void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  static void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  static void updateProgress(double progress, String text) {
    _progress = progress.clamp(0.0, 1.0);
    _loadingText = text;
    
    // Always log in web builds for debugging
    if (kDebugMode || kIsWeb) {
      print('Loading: ${(_progress * 100).toInt()}% - $text');
    }
    
    // Ensure UI updates in production
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifyListeners();
    });
  }

  static void setLoading(bool loading) {
    _isLoading = loading;
    _notifyListeners();
  }

  static void reset() {
    _isLoading = true;
    _progress = 0.0;
    _loadingText = 'Uygulama başlatılıyor...';
    _notifyListeners();
  }
}
