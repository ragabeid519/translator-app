import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class ConnectionUtil {
  static Future<bool> isConnected() async =>
      await InternetConnection().hasInternetAccess;
}
