import 'package:flutter/material.dart';

import 'hub/journey_map_hub.dart';
import 'screens/pose_showcase_screen.dart';
import 'vidi/vidi.dart';

void main() {
  runApp(const SpecialVidhyaVidiApp());
}

class SpecialVidhyaVidiApp extends StatefulWidget {
  const SpecialVidhyaVidiApp({super.key});

  @override
  State<SpecialVidhyaVidiApp> createState() => _SpecialVidhyaVidiAppState();
}

class _SpecialVidhyaVidiAppState extends State<SpecialVidhyaVidiApp> {
  final VidiController _controller = VidiController();
  int _tabIndex = 0;
  bool _forceReduceMotion = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpecialVidhya — Vidi Animations',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF39A96B)),
        useMaterial3: true,
      ),
      home: Builder(
        builder: (context) {
          final existingMq = MediaQuery.of(context);
          return MediaQuery(
            data: existingMq.copyWith(
              disableAnimations:
                  _forceReduceMotion || existingMq.disableAnimations,
            ),
            child: Scaffold(
              appBar: AppBar(
                title: const Text('Vidi Animation Harness'),
                actions: [
                  Row(
                    children: [
                      const Text('Reduce motion', style: TextStyle(fontSize: 12)),
                      Switch(
                        value: _forceReduceMotion,
                        onChanged: (v) => setState(() => _forceReduceMotion = v),
                      ),
                    ],
                  ),
                ],
              ),
              body: _tabIndex == 0
                  ? JourneyMapHub(controller: _controller)
                  : PoseShowcaseScreen(controller: _controller),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _tabIndex,
                onDestinationSelected: (i) => setState(() => _tabIndex = i),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.map_outlined),
                    label: 'Journey Hub',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.pets_outlined),
                    label: 'Poses & Screens',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
