import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

/// Asks Windows for this process's package identity and returns the error code
/// of `GetCurrentPackageFullName`: `APPMODEL_ERROR_NO_PACKAGE` for an ordinary
/// (ZIP or development) build, and `ERROR_INSUFFICIENT_BUFFER` for the packaged
/// (MSIX) app, because no buffer is passed for the name.
int currentPackageIdentityResult() {
  final length = calloc<Uint32>();
  try {
    return GetCurrentPackageFullName(length, null);
  } finally {
    calloc.free(length);
  }
}
