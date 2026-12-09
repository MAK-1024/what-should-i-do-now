import 'dart:async';
import 'dart:io';

/// Native-platform DNS reachability check using `dart:io`.
Future<bool> hasInternetAccess() async {
  try {
    final List<InternetAddress> lookup =
        await InternetAddress.lookup('google.com')
            .timeout(const Duration(seconds: 3));
    return lookup.isNotEmpty && lookup[0].rawAddress.isNotEmpty;
  } on SocketException catch (_) {
    return false;
  } on TimeoutException catch (_) {
    return false;
  } catch (_) {
    return false;
  }
}
