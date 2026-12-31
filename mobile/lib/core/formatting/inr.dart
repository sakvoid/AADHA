String? formatInrPaise(int? paise) {
  if (paise == null) return null;
  final rupees = paise ~/ 100;
  final digits = rupees.toString();
  if (digits.length <= 3) return '₹$digits';

  final lastThree = digits.substring(digits.length - 3);
  var prefix = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (prefix.length > 2) {
    groups.insert(0, prefix.substring(prefix.length - 2));
    prefix = prefix.substring(0, prefix.length - 2);
  }
  groups.insert(0, prefix);
  return '₹${groups.join(',')},$lastThree';
}

String displayAmount(String? formatted) => formatted ?? 'Ask resident';
