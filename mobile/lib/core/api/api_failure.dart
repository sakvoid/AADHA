class ApiFailure implements Exception {
  const ApiFailure(this.statusCode, this.code);

  final int statusCode;
  final String code;

  @override
  String toString() => 'ApiFailure($statusCode, $code)';
}
