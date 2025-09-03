// test/helpers/fakes.dart
import 'package:project/providers/auth_provider.dart';

class TestAuthProvider extends AuthProvider {
  final String _user;
  TestAuthProvider({String userId = 'u_test'}) : _user = userId;

  @override
  String get userId => _user;
}
