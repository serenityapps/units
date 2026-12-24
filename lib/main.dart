import 'package:flutter/widgets.dart';

void main() => runApp(const UnitsApp());

/// Placeholder shell until the serenityapps design system is adopted.
class UnitsApp extends StatelessWidget {
  const UnitsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Units',
      color: const Color(0xFF3B6E8F),
      builder: (context, _) => const ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Center(
          child: Text(
            'Units',
            style: TextStyle(fontSize: 24, color: Color(0xFF1B1F23)),
          ),
        ),
      ),
    );
  }
}
