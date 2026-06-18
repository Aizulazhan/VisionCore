String formatCATS(dynamic value) {
  if (value == null) return '';
  double? numericValue;

  if (value is num) {
    numericValue = value.toDouble();
  } else if (value is String) {
    numericValue = double.tryParse(value.trim());
  }

  if (numericValue == null) {
    return value.toString();
  }

  final catsValue = numericValue * 0.25;
  if (catsValue % 1 == 0) {
    return catsValue.toInt().toString();
  }
  return catsValue.toString();
}
