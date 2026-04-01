import 'package:uuid/uuid.dart';

class UuidUtils {
  UuidUtils._();

  static const _uuid = Uuid();

  static String generate() => _uuid.v4();
}
