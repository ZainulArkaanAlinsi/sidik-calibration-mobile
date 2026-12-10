import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../services/akun_menunggu_service.dart';
import 'auth_provider.dart';

final akunMenungguServiceProvider = Provider<AkunMenungguService>((ref) {
  if (AppConfig.useMock) return MockAkunMenungguService();
  return ApiAkunMenungguService(ref.watch(apiClientProvider));
});
