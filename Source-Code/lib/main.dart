import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/local_storage_service.dart';
import 'widgets/app_state_views.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Friendly fallback UI for unexpected widget build errors.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      child: AppErrorView(
        title: 'Display error',
        message: 'TREVIA encountered an unexpected UI issue. Please restart.',
      ),
    );
  };

  LocalStorageService? storage;
  try {
    storage = await LocalStorageService.create();
  } catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'trevia_startup',
        context: ErrorDescription('initializing local storage'),
      ),
    );
  }

  runApp(RainWaterApp(storage: storage));
}
