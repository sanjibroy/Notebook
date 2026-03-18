import 'package:flutter/material.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();


  const windowWidth = 360.0;
  const windowHeight = 680.0;
  const margin = 20.0;

  const windowOptions = WindowOptions(
    size: Size(windowWidth, windowHeight),
    minimumSize: Size(300, 400),
    title: 'Notebook',
    center: false,
    backgroundColor: Color(0xFF13131F),
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    try {
      final display = await screenRetriever.getPrimaryDisplay();
      final screenWidth = display.size.width;
      final x = screenWidth - windowWidth - margin;
      await windowManager.setPosition(Offset(x, margin));
    } catch (_) {
      await windowManager.setPosition(const Offset(1520, 20));
    }
    await windowManager.setAlwaysOnTop(true);
    await windowManager.setResizable(true);
    await windowManager.show();
    await windowManager.focus();
  });

  // Setup system tray
  await trayManager.setIcon('assets/app_icon.ico');
  await trayManager.setToolTip('Notebook');
  await trayManager.setContextMenu(Menu(items: [
    MenuItem(key: 'show', label: 'Show'),
    MenuItem.separator(),
    MenuItem(key: 'quit', label: 'Quit'),
  ]));

  runApp(const NotebookApp());
}

class NotebookApp extends StatelessWidget {
  const NotebookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notebook',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF13131F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7C3AED),
          surface: Color(0xFF1E1E2E),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: Color(0xFF2A2A3E),
          contentTextStyle: TextStyle(color: Colors.white),
        ),
      ),
      home: const DragWrapper(),
    );
  }
}

class DragWrapper extends StatefulWidget {
  const DragWrapper({super.key});

  @override
  State<DragWrapper> createState() => _DragWrapperState();
}

class _DragWrapperState extends State<DragWrapper> with TrayListener, WindowListener {
  @override
  void initState() {
    super.initState();
    trayManager.addListener(this);
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    trayManager.removeListener(this);
    windowManager.removeListener(this);
    super.dispose();
  }

  // Single click on tray icon — show window
  @override
  void onTrayIconMouseDown() {
    _showWindow();
  }

  // Right-click menu items
  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    if (menuItem.key == 'show') {
      _showWindow();
    } else if (menuItem.key == 'quit') {
      windowManager.destroy();
    }
  }

  Future<void> _showWindow() async {
    await windowManager.show();
    await windowManager.focus();
    await windowManager.setAlwaysOnTop(true);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (_) => windowManager.startDragging(),
      child: const HomeScreen(),
    );
  }
}
