class PermissionService {
  const PermissionService();

  Future<bool> ensureCameraPermission() async {
    // TODO: wire this to permission_handler if explicit runtime checks are needed.
    return true;
  }
}
