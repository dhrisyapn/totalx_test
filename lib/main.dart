import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:totalx_test/app.dart';
import 'package:totalx_test/core/services/pending_image_service.dart';
import 'package:totalx_test/firebase_options.dart';

void main() {
  unawaited(
    runZonedGuarded(() async {
      WidgetsFlutterBinding.ensureInitialized();
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _installErrorHandlers();
      await _recoverLostImage();
      runApp(const MyApp());
    }, (error, stackTrace) {
      debugPrint('Uncaught error outside the widget tree: $error');
    }),
  );
}

/// Routes framework and platform errors to the console instead of letting
/// them terminate the isolate silently.
void _installErrorHandlers() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    debugPrint('Uncaught platform error: $error');
    return true;
  };
}

/// Recovers an image that was picked but lost because the system killed the
/// activity while the picker was open.
Future<void> _recoverLostImage() async {
  try {
    final response = await ImagePicker().retrieveLostData();
    if (response.isEmpty) return;
    if (response.exception != null) {
      debugPrint('Lost image could not be recovered: ${response.exception}');
      return;
    }
    final files = response.files;
    if (files == null || files.isEmpty) return;
    PendingImageService.setPendingImagePath(files.first.path);
  } catch (error) {
    debugPrint('Lost image recovery failed: $error');
  }
}
