import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

void main() {
  runApp(const JellyfishBookApp());
}

class JellyfishBookApp extends StatelessWidget {
  const JellyfishBookApp({super.key});

  // 丸ゴシック系フォントのフォールバック一覧
  static const List<String> _roundedFontFallback = [
    'Hiragino Maru Gothic ProN',
    'M PLUS Rounded 1c',
    'Yu Gothic UI',
    'Meiryo',
    'Noto Sans JP',
    'sans-serif',
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'クラゲ図鑑',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Hiragino Maru Gothic ProN',
        fontFamilyFallback: _roundedFontFallback,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF29B6F6),
          brightness: Brightness.light,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(
            fontFamily: 'Hiragino Maru Gothic ProN',
            fontFamilyFallback: _roundedFontFallback,
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showMessage(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('「$label」画面はこれから作成します'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD6F0FC),
      body: Center(
        child: Container(
          width: 390,
          height: 844,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2E0B4F6C),
                blurRadius: 28,
                offset: Offset(0, 14),
              ),
            ],
            // 水面〜海中にかけてのリアルなグラデーション
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.26, 0.68, 1.0],
              colors: [
                Color(0xFFF2FBFF), // 水面近くの明るい光
                Color(0xFFC5EBFA), // 透明感のある浅瀬
                Color(0xFF7EC8EA), // 少し深みのある海
                Color(0xFF4FA3CC), // 下部の落ち着いた海色
              ],
            ),
          ),
          child: Stack(
            children: [
              // リアルな海背景（光の筋・コースティクス・多層波・泡）
              Positioned.fill(
                child: CustomPaint(
                  painter: _RealisticOceanPainter(),
                ),
              ),

              // 真ん中に「クラゲ図鑑」
              Align(
                alignment: const Alignment(0, -0.07),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.34),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.7),
                          width: 1.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x18135D7A),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Text(
                        'クラゲ図鑑',
                        style: TextStyle(
                          fontSize: 35,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 3.5,
                          color: Color(0xFF104862),
                          shadows: [
                            Shadow(
                              color: Color(0xB3FFFFFF),
                              offset: Offset(0, 2),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 左下：「読む」（リアルな本の上） / 右下：「育てる」（リアルな水槽の上）
              Positioned(
                left: 22,
                right: 22,
                bottom: 30,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _RealisticActionButton(
                      label: '読む',
                      onTap: () => _showMessage(context, '読む'),
                      painter: _RealisticBookPainter(),
                      labelOffset: const Offset(0, -2),
                    ),
                    _RealisticActionButton(
                      label: '育てる',
                      onTap: () => _showMessage(context, '育てる'),
                      painter: _RealisticTankPainter(),
                      labelOffset: const Offset(0, 8),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RealisticActionButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final CustomPainter painter;
  final Offset labelOffset;

  const _RealisticActionButton({
    required this.label,
    required this.onTap,
    required this.painter,
    this.labelOffset = Offset.zero,
  });

  @override
  State<_RealisticActionButton> createState() => _RealisticActionButtonState();
}

class _RealisticActionButtonState extends State<_RealisticActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: SizedBox(
          width: 146,
          height: 122,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(146, 122),
                painter: widget.painter,
              ),
              Transform.translate(
                offset: widget.labelOffset,
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Color(0xFF0E3E56),
                    shadows: [
                      Shadow(
                        color: Color(0xE6FFFFFF),
                        offset: Offset(0, 1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// リアルな海背景：光の差し込み・水面ゆらぎ・重なる波・気泡
class _RealisticOceanPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. 上部からの光の筋（Sunbeams）
    final rayConfigs = [
      (0.16, 48.0, 0.14),
      (0.42, 72.0, 0.11),
      (0.70, 56.0, 0.13),
      (0.88, 38.0, 0.09),
    ];
    for (final (xRatio, width, alpha) in rayConfigs) {
      final startX = size.width * xRatio;
      final rayPath = Path()
        ..moveTo(startX - width * 0.35, 0)
        ..lineTo(startX + width * 0.35, 0)
        ..lineTo(startX + width * 1.35, size.height * 0.72)
        ..lineTo(startX - width * 0.25, size.height * 0.72)
        ..close();

      final rayPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: alpha),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.72));

      canvas.drawPath(rayPath, rayPaint);
    }

    // 2. 水面近くのゆらめく光の輪（コースティクス風）
    final causticPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = Colors.white.withValues(alpha: 0.24);

    for (int i = 0; i < 6; i++) {
      final cx = size.width * (0.14 + i * 0.15);
      final cy = size.height * (0.11 + (i % 2) * 0.045);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: 66,
          height: 22,
        ),
        causticPaint,
      );
    }

    // 3. 奥の波（少し淡い水色）
    final backWavePath = Path()..moveTo(0, size.height * 0.54);
    for (double x