import 'package:flutter/material.dart';

/// Símbolo institucional: referência em
/// https://sites.uem.br/psu/arquivos/logo-ifpr/view
class IfprSymbol extends StatelessWidget {
  final double size;
  const IfprSymbol({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Instituto Federal do Paraná',
    image: true,
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _IfprSymbolPainter()),
    ),
  );
}

class _IfprSymbolPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    canvas.translate(7, 1);
    final green = Paint()..color = const Color(0xFF2F9E41);
    final red = Paint()..color = const Color(0xFFCD191E);
    canvas.drawCircle(const Offset(5, 5), 5.5, red);
    for (final (column, row) in const [
      (1, 0),
      (2, 0),
      (0, 1),
      (1, 1),
      (0, 2),
      (1, 2),
      (2, 2),
      (0, 3),
      (1, 3),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(column * 12.0, row * 12.0, 10, 10),
          const Radius.circular(1),
        ),
        green,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
