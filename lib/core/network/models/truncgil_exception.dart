class TruncgilApiException implements Exception {
  final String message;
  final Object? cause;

  const TruncgilApiException(this.message, {this.cause});

  @override
  String toString() => cause != null
      ? 'TruncgilApiException: $message (cause: $cause)'
      : 'TruncgilApiException: $message';
}
