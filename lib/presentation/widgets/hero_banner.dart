import 'package:material_ui/material_ui.dart';

import '../formatters.dart';

/// Сезонный баннер: сколько дней осталось до Нового года.
class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    // UTC, чтобы перевод часов не сдвигал число дней.
    final days = DateTime.utc(now.year + 1)
        .difference(DateTime.utc(now.year, now.month, now.day))
        .inDays;
    final textTheme = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: CustomPaint(
        painter: const _FirTreesPainter(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 130, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'До Нового года ${formatDays(days)}',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text('Пора выбирать подарки', style: textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

/// Три плоские ёлки у правого края.
class _FirTreesPainter extends CustomPainter {
  const _FirTreesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFE3ECE6),
    );
    void tree(double right, double height, Color color) {
      final x = size.width - right;
      final half = height * 0.3;
      canvas
        ..drawRect(
          Rect.fromLTWH(x - 3, size.height - 12, 6, 12),
          Paint()..color = const Color(0xFF6A4B35),
        )
        ..drawPath(
          Path()
            ..moveTo(x, size.height - 10 - height)
            ..lineTo(x + half, size.height - 10)
            ..lineTo(x - half, size.height - 10)
            ..close(),
          Paint()..color = color,
        );
    }

    tree(100, 46, const Color(0xFF7FA58D));
    tree(32, 56, const Color(0xFF4F8064));
    tree(66, 72, const Color(0xFF1F5B3A));
  }

  @override
  bool shouldRepaint(_FirTreesPainter oldDelegate) => false;
}
