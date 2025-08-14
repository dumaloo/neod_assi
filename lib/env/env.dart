import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: 'APP_BEARER_TOKEN', obfuscate: true)
  static final String appBearerToken = _Env.appBearerToken;
}
