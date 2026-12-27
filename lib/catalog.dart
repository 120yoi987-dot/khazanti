import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const ink = Color(0xff142c28),
    gold = Color(0xffe7cea2),
    cream = Color(0xfffaf7ef),
    stone = Color(0xfff0ebe2);
const shades = {
  'طوبي': Color(0xffb95236),
  'كحلي': Color(0xff394f68),
  'رملي': Color(0xffe6b581),
};
const products = [
  (shop: 'نَسج', name: 'قميص كتّان', price: 85, pants: false, color: 'طوبي'),
  (shop: 'مدى', name: 'بنطلون واسع', price: 110, pants: true, color: 'كحلي'),
  (shop: 'خيط', name: 'قميص قطني', price: 95, pants: false, color: 'رملي'),
];
typedef Variant = ({int id, String color, String size});
final bag = StateProvider<Map<Variant, int>>((_) => {});
final favorites = StateProvider<Set<int>>((_) => {});
void adjust(WidgetRef ref, Variant key, int delta) {
  final items = {...ref.read(bag)};
  final n = (items[key] ?? 0) + delta;
  if (n < 1) {
    items.remove(key);
  } else {
    items[key] = n;
  }
  ref.read(bag.notifier).state = items;
}

class Garment extends CustomPainter {
  final bool pants;
  final Color color;
  Garment(this.pants, this.color);
  @override
  void paint(Canvas c, Size s) {
    final scale = s.shortestSide / 120;
    c.translate((s.width - 120 * scale) / 2, (s.height - 120 * scale) / 2);
    c.scale(scale);
    final p = Paint()..color = color;
    void shape(List<Offset> points, Color col) {
      c.drawPath(Path()..addPolygon(points, true), p..color = col);
    }

    void seam(double a, double b, double x, double y) {
      c.drawLine(
        Offset(a, b),
        Offset(x, y),
        Paint()
          ..color = Colors.white38
          ..strokeWidth = .8,
      );
    }

    if (pants) {
      shape(const [
        Offset(33, 8),
        Offset(87, 8),
        Offset(97, 110),
        Offset(66, 110),
        Offset(60, 47),
        Offset(54, 110),
        Offset(23, 110),
      ], color);
      seam(33, 16, 87, 16);
      seam(60, 16, 60, 44);
      seam(46, 16, 39, 109);
      seam(74, 16, 81, 109);
      seam(33, 30, 44, 17);
      seam(87, 30, 76, 17);
    } else {
      shape(const [
        Offset(44, 10),
        Offset(76, 10),
        Offset(100, 22),
        Offset(116, 58),
        Offset(96, 67),
        Offset(89, 51),
        Offset(89, 108),
        Offset(31, 108),
        Offset(31, 51),
        Offset(24, 67),
        Offset(4, 58),
        Offset(20, 22),
      ], color);
      shape(const [
        Offset(44, 10),
        Offset(60, 31),
        Offset(76, 10),
      ], Colors.black38);
      shape(const [
        Offset(44, 10),
        Offset(60, 31),
        Offset(42, 24),
      ], Colors.white30);
      shape(const [
        Offset(76, 10),
        Offset(60, 31),
        Offset(78, 24),
      ], Colors.white30);
      seam(60, 31, 60, 108);
      seam(68, 43, 82, 43);
      seam(68, 43, 68, 57);
      seam(82, 43, 82, 57);
      seam(68, 57, 75, 60);
      seam(75, 60, 82, 57);
      for (double y = 34; y < 108; y += 16) {
        c.drawCircle(Offset(60, y), 1.55, p..color = cream);
      }
    }
  }

  @override
  bool shouldRepaint(Garment old) => old.color != color || old.pants != pants;
}
