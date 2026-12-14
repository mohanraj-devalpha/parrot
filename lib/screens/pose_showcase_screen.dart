import 'package:flutter/material.dart';

import '../vidi/vidi.dart';
import 'restricted_screens.dart';

/// Interactive showcase wiring every moment from the Vidi brief.
class PoseShowcaseScreen extends StatefulWidget {
  const PoseShowcaseScreen({
    super.key,
    required this.controller,
  });

  final VidiController controller;

  @override
  State<PoseShowcaseScreen> createState() => _PoseShowcaseScreenState();
}

class _PoseShowcaseScreenState extends State<PoseShowcaseScreen> {
  double _previewSize = 180;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: VidiView(
            controller: widget.controller,
            size: _previewSize,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ChoiceChip(
              label: const Text('48 px (Hub)'),
              selected: _previewSize == 48,
              onSelected: (_) => setState(() => _previewSize = 48),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('180 px'),
              selected: _previewSize == 180,
              onSelected: (_) => setState(() => _previewSize = 180),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('300 px (Well Done)'),
              selected: _previewSize == 300,
              onSelected: (_) => setState(() => _previewSize = 300),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Screening Moments (Event API)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _poseBtn('Home / Default (idle)', widget.controller.idle),
            _poseBtn('Mic Check "Hello Vidi"', widget.controller.greet),
            _poseBtn('Instruction / Prompt (replaces "Vidi is talking")', widget.controller.talk),
            _poseBtn('Recording (listening)', widget.controller.listen),
            _poseBtn('Countdown 3', () => widget.controller.countdown(3)),
            _poseBtn('Countdown 2', () => widget.controller.countdown(2)),
            _poseBtn('Countdown 1', () => widget.controller.countdown(1)),
            _poseBtn('Countdown Go (0)', () => widget.controller.countdown(0)),
            _poseBtn('Checking Answer', widget.controller.think),
            _poseBtn('Quiet Mic (didntCatch)', widget.controller.didntCatch),
            _poseBtn('Try Again / Pre-start', widget.controller.encourage),
            _poseBtn('Well Done', widget.controller.celebrate),
            _poseBtn('Point (Next / Panel)', widget.controller.point),
            _poseBtn('Results Wait / Splash', widget.controller.rest),
            _poseBtn('End of Screening', widget.controller.farewell),
            _poseBtn('Reading Instruction Only', widget.controller.read),
            _poseBtn('Save / Scoring Failure', widget.controller.reportProblem),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Restricted Screens (No VidiView in tree)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const WordMatrixScreen(),
                ),
              ),
              child: const Text('Open Word Matrix'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const StoryReadingScreen(),
                ),
              ),
              child: const Text('Open Story Reading'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RapidNamingScreen(),
                ),
              ),
              child: const Text('Open Rapid Naming'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _poseBtn(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
