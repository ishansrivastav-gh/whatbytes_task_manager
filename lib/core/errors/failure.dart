/// A user-presentable error. Repositories convert low-level exceptions
/// (Firebase, network...) into a [Failure] so the UI never sees raw errors.
class Failure implements Exception {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}
