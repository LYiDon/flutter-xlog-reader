import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'views/home_page.dart';
import 'viewmodels/log_viewer_viewmodel.dart';
import 'services/file_service.dart';
import 'services/log_parser.dart';
import 'services/storage_service.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FileService>(
          create: (_) => FileService(),
        ),
        Provider<LogParser>(
          create: (_) => LogParser(),
        ),
        Provider<StorageService>(
          create: (_) => StorageService(),
        ),
        ChangeNotifierProvider<LogViewerViewModel>(
          create: (context) => LogViewerViewModel(
            fileService: context.read<FileService>(),
            logParser: context.read<LogParser>(),
            storageService: context.read<StorageService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Xlog 查看器',
        theme: _buildLightTheme(),
        darkTheme: _buildDarkTheme(),
        themeMode: ThemeMode.system,
        home: const HomePage(),
      ),
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      fontFamily: 'sans-serif',
      textTheme: const TextTheme(
        bodyMedium: TextStyle(fontFamily: 'sans-serif'),
        bodyLarge: TextStyle(fontFamily: 'sans-serif'),
        bodySmall: TextStyle(fontFamily: 'sans-serif'),
      ),
      // 等宽字体用于日志内容显示
      fontFamilyFallback: const ['Courier New', 'monospace'],
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      fontFamily: 'sans-serif',
      textTheme: const TextTheme(
        bodyMedium: TextStyle(fontFamily: 'sans-serif'),
        bodyLarge: TextStyle(fontFamily: 'sans-serif'),
        bodySmall: TextStyle(fontFamily: 'sans-serif'),
      ),
      // 等宽字体用于日志内容显示
      fontFamilyFallback: const ['Courier New', 'monospace'],
    );
  }
}
