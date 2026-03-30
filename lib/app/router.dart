import 'package:flutter/material.dart';

import '../features/auth/presentation/pages/auth_gate_page.dart';
import '../features/auth/presentation/pages/auth_page.dart';
import '../features/diagnosis/presentation/pages/result_page.dart';
import '../features/history/presentation/pages/history_page.dart';
import '../features/scan/domain/models/selected_image.dart';
import '../features/scan/presentation/pages/image_preview_page.dart';

class AppRouter {
  static const home = '/';
  static const auth = '/auth';
  static const preview = '/preview';
  static const result = '/result';
  static const history = '/history';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case preview:
        final selectedImage = settings.arguments as SelectedImage?;
        return _buildRoute(
          settings: settings,
          builder: (_) => ImagePreviewPage(selectedImage: selectedImage),
        );
      case result:
        final arguments = settings.arguments;
        final resultPageArgs = arguments is ResultPageArgs
            ? arguments
            : ResultPageArgs(
                selectedImage: arguments as SelectedImage?,
              );
        return _buildRoute(
          settings: settings,
          builder: (_) => ResultPage(
            selectedImage: resultPageArgs.selectedImage,
            allowSave: resultPageArgs.allowSave,
          ),
        );
      case history:
        return _buildRoute(
          settings: settings,
          builder: (_) => const HistoryPage(),
        );
      case auth:
        return _buildRoute(
          settings: settings,
          builder: (_) => const AuthPage(),
        );
      case home:
      default:
        return _buildRoute(
          settings: settings,
          builder: (_) => const AuthGatePage(),
        );
    }
  }

  static Route<dynamic> _buildRoute({
    required RouteSettings settings,
    required WidgetBuilder builder,
  }) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 360),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final secondaryCurve = CurvedAnimation(
          parent: secondaryAnimation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        return FadeTransition(
          opacity: curvedAnimation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.045),
              end: Offset.zero,
            ).animate(curvedAnimation),
            child: FadeTransition(
              opacity: Tween<double>(
                begin: 1,
                end: 0.92,
              ).animate(secondaryCurve),
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: 0.994,
                  end: 1,
                ).animate(curvedAnimation),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
