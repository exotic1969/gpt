import 'dart:async';
import 'dart:math';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';

void main() => runApp(const AniStopwatchApp());

class AniStopwatchApp extends StatelessWidget {
  const AniStopwatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ani Stopwatch',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101010),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orangeAccent,
          brightness: Brightness.dark,
        ),
      ),
      home: const AniStopwatchPage(),
    );
  }
}

class AniStopwatchPage extends StatefulWidget {
  const AniStopwatchPage({super.key});

  @override
  State<AniStopwatchPage> createState() => _AniStopwatchPageState();
}

class _AniStopwatchPageState extends State<AniStopwatchPage> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  int _fps = 24;

  int get totalFrames => _stopwatch.elapsedMicroseconds * _fps ~/ 1000000;
  int get minutes => totalFrames ~/ (_fps * 60);
  int get seconds => (totalFrames ~/ _fps) % 60;
  int get frames => totalFrames % _fps;

  String get timeText =>
      '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}:'
      '${frames.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void toggle() {
    setState(() {
      if (_stopwatch.isRunning) {
        _stopwatch.stop();
        _timer?.cancel();
      } else {
        _stopwatch.start();
        _timer?.cancel();
        _timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
          if (mounted) setState(() {});
        });
      }
    });
  }

  void reset() {
    _timer?.cancel();
    setState(() {
      _stopwatch
        ..stop()
        ..reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final compact = box.maxHeight < 720;
            final timeSize = min(box.maxWidth * 0.18, compact ? 58.0 : 70.0);
            return Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
              child: Column(
                children: [
                  Text(
                    'Ani Stopwatch',
                    style: TextStyle(
                      fontSize: compact ? 25 : 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: compact ? 12 : 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [24, 25, 30].map((value) {
                      final selected = value == _fps;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          selected: selected,
                          selectedColor: Colors.orangeAccent,
                          backgroundColor: const Color(0xFF272727),
                          label: Text(
                            '${value}fps',
                            style: TextStyle(
                              fontSize: compact ? 15 : 17,
                              fontWeight: FontWeight.w800,
                              color: selected ? Colors.black : Colors.white,
                            ),
                          ),
                          onSelected: (_) => setState(() => _fps = value),
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: compact ? 12 : 22),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      timeText,
                      style: TextStyle(
                        fontSize: timeSize,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const Text(
                    '분 : 초 : 프레임',
                    style: TextStyle(color: Colors.white60, fontSize: 14),
                  ),
                  SizedBox(height: compact ? 6 : 10),
                  Text(
                    '${totalFrames.toString().padLeft(4, '0')}f',
                    style: TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: compact ? 28 : 34,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  SizedBox(height: compact ? 6 : 12),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: CustomPaint(
                          painter: FrameDialPainter(
                            fps: _fps,
                            frame: frames,
                            running: _stopwatch.isRunning,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 10 : 16),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: compact ? 70 : 84,
                          child: FilledButton(
                            onPressed: toggle,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.orangeAccent,
                              foregroundColor: Colors.black,
                            ),
                            child: Text(
                              _stopwatch.isRunning ? 'STOP' : 'START',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: compact ? 70 : 84,
                          child: FilledButton(
                            onPressed: reset,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF333333),
                            ),
                            child: const Text(
                              'RESET',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class FrameDialPainter extends CustomPainter {
  FrameDialPainter({required this.fps, required this.frame, required this.running});
  final int fps;
  final int frame;
  final bool running;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) * 0.46;
    final bg = Paint()..color = const Color(0xFF191919);
    final ring = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, bg);
    canvas.drawCircle(center, radius, ring);

    for (var i = 0; i < fps; i++) {
      final angle = -pi / 2 + 2 * pi * i / fps;
      final major = i == 0 || i % 5 == 0;
      final active = i == frame;
      final length = radius * (major ? 0.15 : 0.09);
      final p1 = Offset(
        center.dx + cos(angle) * (radius - length),
        center.dy + sin(angle) * (radius - length),
      );
      final p2 = Offset(
        center.dx + cos(angle) * radius,
        center.dy + sin(angle) * radius,
      );
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = active ? Colors.orangeAccent : (major ? Colors.white : Colors.white54)
          ..strokeWidth = active ? 7 : (major ? 4 : 2)
          ..strokeCap = StrokeCap.round,
      );
    }

    final angle = -pi / 2 + 2 * pi * frame / fps;
    final end = Offset(
      center.dx + cos(angle) * radius * 0.69,
      center.dy + sin(angle) * radius * 0.69,
    );
    canvas.drawLine(
      center,
      end,
      Paint()
        ..color = Colors.orangeAccent
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, radius * 0.055, Paint()..color = Colors.orangeAccent);

    final label = TextPainter(
      text: TextSpan(
        text: '${frame.toString().padLeft(2, '0')} / $fps',
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.16,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(center.dx - label.width / 2, center.dy + radius * 0.23));

    final state = TextPainter(
      text: TextSpan(
        text: running ? 'RUNNING' : 'STOPPED',
        style: TextStyle(
          color: running ? Colors.orangeAccent : Colors.white38,
          fontSize: radius * 0.075,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    state.paint(canvas, Offset(center.dx - state.width / 2, center.dy + radius * 0.43));
  }

  @override
  bool shouldRepaint(covariant FrameDialPainter oldDelegate) =>
      oldDelegate.fps != fps || oldDelegate.frame != frame || oldDelegate.running != running;
}
