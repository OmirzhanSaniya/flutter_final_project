// Money as text without a package: 1234.5 -> "$1,234.50".
String money(double v) {
  final negative = v < 0;
  final fixed = v.abs().toStringAsFixed(2); // "1234.50"
  final whole = fixed.substring(0, fixed.length - 3);
  final cents = fixed.substring(fixed.length - 3); // ".50"
  final buf = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buf.write(',');
    buf.write(whole[i]);
  }
  return '${negative ? '-' : ''}\$$buf$cents';
}
