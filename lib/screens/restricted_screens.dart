import 'package:flutter/material.dart';

/// Restricted activity screen: Word Matrix.
///
/// VidiView MUST NOT be present anywhere in this widget tree so there is no
/// ticker, no motion, and nothing to attract gaze during reading/eye-tracking.
class WordMatrixScreen extends StatelessWidget {
  const WordMatrixScreen({super.key});

  static const List<String> _words = [
    'cat',
    'sun',
    'map',
    'red',
    'hop',
    'pen',
    'cup',
    'dog',
    'bat',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Word Matrix')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Read each word aloud. (Vidi is absent here for eye-tracking.)',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  for (final word in _words)
                    Card(
                      child: Center(
                        child: Text(
                          word,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Restricted activity screen: Story Reading.
///
/// VidiView MUST NOT be present anywhere in this widget tree.
class StoryReadingScreen extends StatelessWidget {
  const StoryReadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Story Reading')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'The Little Green Parrot',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'One sunny morning, a small green parrot sat on a mango branch. '
              'He listened to the wind in the leaves and waited for his friend '
              'to read the next page.',
              style: TextStyle(fontSize: 20, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

/// Restricted activity screen: Rapid Naming.
///
/// VidiView MUST NOT be present anywhere in this widget tree.
class RapidNamingScreen extends StatelessWidget {
  const RapidNamingScreen({super.key});

  static const List<Color> _items = [
    Color(0xFFE63946),
    Color(0xFF1982C4),
    Color(0xFFFFCC00),
    Color(0xFF39A96B),
    Color(0xFF1982C4),
    Color(0xFFE63946),
    Color(0xFF39A96B),
    Color(0xFFFFCC00),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rapid Naming')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Name each colour quickly from left to right.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final color in _items)
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
