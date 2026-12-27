import '../domain/product.dart';

const List<Product> mockProducts = [
  Product(
    id: 0,
    shop: 'نَسج',
    name: 'قميص كتّان',
    price: 85.0,
    pants: false,
    color: 'طوبي',
    description: 'قميص مصمّم من ألياف الكتّان الطبيعية الناعمة، مريح للارتداء اليومي في فترات الصيف والربيع.',
  ),
  Product(
    id: 1,
    shop: 'مدى',
    name: 'بنطلون واسع',
    price: 110.0,
    pants: true,
    color: 'كحلي',
    description: 'بنطلون عصري بتصميم مريح وقماش عالي الجودة يناسب الإطلالات الرسمية واليومية.',
  ),
  Product(
    id: 2,
    shop: 'خيط',
    name: 'قميص قطني',
    price: 95.0,
    pants: false,
    color: 'رملي',
    description: 'قميص قطني ممتاز بلون دافئ وتصميم محاك بعناية ليمنحك مظهراً راقياً.',
  ),
  Product(
    id: 3,
    shop: 'نَسج',
    name: 'بنطلون كاجوال',
    price: 120.0,
    pants: true,
    color: 'أسود',
    description: 'بنطلون كاجوال بخامة مرنة وعملية تناسب الحركة والتنقل.',
  ),
  Product(
    id: 4,
    shop: 'حرير',
    name: 'سترة أنيقة',
    price: 150.0,
    pants: false,
    color: 'زيتي',
    description: 'سترة راقية بخامات فاخرة وإثراء مميز للإطلالات الشتوية والربيعية.',
  ),
];

const List<String> mockCities = [
  'القدس',
  'رام الله والبيرة',
  'نابلس',
  'الخليل',
  'جنين',
  'بيت لحم',
  'طولكرم',
  'غزة',
];
