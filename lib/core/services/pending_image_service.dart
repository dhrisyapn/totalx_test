/// Holds an image that was recovered after the system killed the activity
/// while the gallery picker was open.
class PendingImageService {
  PendingImageService._();

  static String? _pendingImagePath;

  /// Stores the path of an image that should be picked up by the next
  /// add-contact flow.
  static void setPendingImagePath(String? path) {
    _pendingImagePath = path;
  }

  /// Returns and clears the pending image path.
  static String? takePendingImagePath() {
    final path = _pendingImagePath;
    _pendingImagePath = null;
    return path;
  }
}
