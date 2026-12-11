/// `armFailNextWrite()` makes the app's next write fail with a 503, once.
library;

export 'fail_next_write_web.dart'
    if (dart.library.io) 'fail_next_write_native.dart';
