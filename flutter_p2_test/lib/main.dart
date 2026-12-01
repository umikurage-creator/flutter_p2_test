import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const JellyfishBookApp());
}

class JellyfishBookApp extends StatelessWidget {
  const JellyfishBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'クラゲ図鑑',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4FC3F7),
          brightness: Brightness.light,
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
    // PCブラウザでもスマホサイズ（390x844）で体験できるように中央配置
    return Scaffold(
      backgroundColor: const Color(0xFFDFF4FF),
      body: Center(
        child: Container(
          width: 390,
          height: 844,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x261565C0),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
            // 淡い青〜海らしい透明感のあるグラデーション
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFEBF8FF), // 水面近くの澄んだ淡い青
                Color(0xFFC7ECFF), // 透明感のある水色
                Color(0xFF96D7FA), // 少し深みのある淡い海色
              ],
            ),
          ),
          child: Stack(
            children: [
              // ゆるやかな波（CustomPainterで描画）
              Positioned.fill(
                child: CustomPaint(
                  painter: _WavePainter(),
                ),
              ),

              // 真ん中に「クラゲ図鑑」
              const Align(
                alignment: Alignment(0, -0.08),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'クラゲ図鑑',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                        color: Color(0xFF144A6E),
                      ),
                    ),
                  ],
                ),
              ),

              // 左下：「読む」（本の形の上） / 右下：「育てる」（水槽の形の上）
              Positioned(
                left: 28,
                right: 28,
                bottom: 36,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _ActionBadgeButton(
                      label: '読む',
                      onTap: () => _showMessage(context, '読む'),
                      painter: _BookShapePainter(),
                    ),
                    _ActionBadgeButton(
                      label: '育てる',
                      onTap: () => _showMessage(context, '育てる'),
                      painter: _TankShapePainter(),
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

class _ActionBadgeButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final CustomPainter painter;

  const _ActionBadgeButton({
    required this.label,
    required this.onTap,
    required this.painter,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 128,
        height: 104,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(128, 104),
              painter: painter,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF124363),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 淡い海の中に溶け込むゆるやかな波
class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backWavePaint = Paint()
      ..color = const Color(0x55FFFFFF)
      ..style = PaintingStyle.fill;

    final frontWavePaint = Paint()
      ..color = const Color(0x73B8E6FF)
      ..style = PaintingStyle.fill;

    // 奥の波
    final backPath = Path()..moveTo(0, size.height * 0.56);
    for (double x = 0; x <= size.width; x += 4) {
      final y = size.height * 0.56 +
          math.sin((x / size.width) * math.pi * 2) * 14;
      backPath.lineTo(x, y);
    }
    backPath
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backPath, backWavePaint);

    // 手前の波
    final frontPath = Path()..moveTo(0, size.height * 0.68);
    for (double x = 0; x <= size.width; x += 4) {
      final y = size.height * 0.68 +
          math.cos((x / size.width) * math.pi * 2 + 0.6) * 18;
      frontPath.lineTo(x, y);
    }
    frontPath
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontPath, frontWavePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 左下用：開いた本・本のシルエット
class _BookShapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = const Color(0xD9FFFFFF)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = const Color(0xFF5BA4CF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(10, 18, size.width - 20, size.height - 28),
      const Radius.circular(18),
    );
    canvas.drawRRect(rect, fillPaint);
    canvas.drawRRect(rect, borderPaint);

    // 背表紙・ページ風のライン
    canvas.drawLine(
      Offset(size.width / 2, 18),
      Offset(size.width / 2, size.height - 10),
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 右下用：水槽の形
class _TankShapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final waterFill = Paint()
      ..color = const Color(0xB8E0F6FF)
      ..style = PaintingStyle.fill;

    final rimPaint = Paint()
      ..color = const Color(0xFF4F9EC9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    // 水槽のフチとガラス感
    final tankRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(12, 22, size.width - 24, size.height - 30),
      const Radius.circular(14),
    );
    canvas.drawRRect(tankRect, waterFill);
    canvas.drawRRect(tankRect, rimPaint);

    // 上部の縁（水槽の口）
    canvas.drawLine(
      const Offset(8, 22),
      Offset(size.width - 8, 22),
      rimPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}