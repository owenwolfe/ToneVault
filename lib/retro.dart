import 'package:flutter/material.dart';

ThemeData retroTheme() {
  const ink = Color(0xFF202020);
  const paper = Color(0xFFE8E8E8);
  const border = BorderSide(color: ink, width: 2);
  const square = RoundedRectangleBorder(side: border);
  return ThemeData(
    useMaterial3: false,
    fontFamily: 'monospace',
    scaffoldBackgroundColor: paper,
    colorScheme: const ColorScheme.light(
      primary: ink,
      onPrimary: Colors.white,
      secondary: Color(0xFF555555),
      onSecondary: Colors.white,
      surface: paper,
      onSurface: ink,
      error: Color(0xFF444444),
      onError: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: ink,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'monospace',
        fontSize: 18,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFCECECE),
        foregroundColor: ink,
        elevation: 6,
        shadowColor: Colors.black,
        shape: square,
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        textStyle: const TextStyle(
          fontFamily: 'monospace',
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xFFCECECE),
        foregroundColor: ink,
        elevation: 5,
        shadowColor: Colors.black,
        side: border,
        shape: square,
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: const TextStyle(
          fontFamily: 'monospace',
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ink,
        shape: square,
        minimumSize: const Size(48, 44),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: ink,
      foregroundColor: Colors.white,
      shape: square,
      elevation: 6,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.zero),
      enabledBorder: OutlineInputBorder(borderSide: border),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: ink, width: 3),
      ),
      floatingLabelStyle: TextStyle(color: ink),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: square,
      margin: EdgeInsets.symmetric(vertical: 6),
    ),
    listTileTheme: const ListTileThemeData(
      shape: Border(bottom: BorderSide(color: Color(0xFF999999))),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
    dialogTheme: const DialogThemeData(shape: square, backgroundColor: paper),
    dividerTheme: const DividerThemeData(color: ink, thickness: 1),
  );
}

void showNotice(BuildContext context, String title, String message) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

class RetroScaffold extends StatelessWidget {
  const RetroScaffold({
    super.key,
    required this.appBar,
    required this.body,
    this.floatingActionButton,
    this.stageLabel = 'LIVE AT TONEVAULT',
  });

  final PreferredSizeWidget appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final String stageLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (constraints.maxHeight >= 410)
                    Container(
                      color: const Color(0xff202020),
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 12,
                      ),
                      child: Column(
                        children: [
                          const ExcludeSemantics(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                r'|--[::]--(o)--(o)--(o)--[::]--|',
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  color: Color(0xFFBBBBBB),
                                  fontSize: 12,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            stageLabel,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
