/// The Microsoft Store product ID of this app, set when the Windows package
/// is built (`--dart-define=STORE_PRODUCT_ID=...`, the ID on the product
/// identity page in Partner Center). Empty in a local build.
const String storeProductId = String.fromEnvironment('STORE_PRODUCT_ID');

/// Where the Store page of this app opens: its own page when [productId] is
/// known, otherwise the Store's home. Windows is the only native app so far;
/// another platform adds its own link here.
Uri storeUri({String productId = storeProductId}) => productId.isEmpty
    ? Uri.parse('ms-windows-store://home')
    : Uri.parse('ms-windows-store://pdp/?productid=$productId');
