import 'package:flutter/material.dart';
import 'animated_image_loading.dart';

class ExploreLoadingDialog extends StatefulWidget {
  final Future<void> Function() loadFunction;
  
  const ExploreLoadingDialog({
    super.key,
    required this.loadFunction,
  });

  @override
  State<ExploreLoadingDialog> createState() => _ExploreLoadingDialogState();
}

class _ExploreLoadingDialogState extends State<ExploreLoadingDialog>
    with TickerProviderStateMixin {

  @override
  void initState() {
    super.initState();
    _startLoading();
  }

  Future<void> _startLoading() async {
    await widget.loadFunction();
    // AnimatedImageLoading kendisi kapanacağı için burada bir şey yapmıyoruz
  }

  @override
  void dispose() {
    // Animation controller'lar AnimatedImageLoading'de yönetiliyor
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const AnimatedImageLoading(
      title: 'Keşfetmeye Hazırlanıyor...',
      isExplore: true,
      isTest: false,
    );
  }
}
