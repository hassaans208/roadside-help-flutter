import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../api/api_client.dart';
import '../api/consumer_api.dart';
import '../api/token_storage.dart';
import '../models/consumer.dart';

final authApiProvider = Provider<ConsumerAuthApi>((ref) => ConsumerAuthApi(ApiClient.instance));
final mechanicsApiProvider = Provider<MechanicsApi>((ref) => MechanicsApi(ApiClient.instance));

class AuthController extends AsyncNotifier<AppConsumer?> {
  @override
  Future<AppConsumer?> build() async {
    ApiClient.instance.onForceLogout = () {
      state = const AsyncData(null);
    };
    final token = await TokenStorage.instance.read();
    if (token == null) return null;
    try {
      return await ref.read(authApiProvider).me();
    } catch (_) {
      await TokenStorage.instance.clear();
      return null;
    }
  }

  Future<void> signup({required String name, required String phone, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(authApiProvider).signup(name: name, phone: phone, password: password);
      await TokenStorage.instance.write(result.token);
      return result.consumer;
    });
  }

  Future<void> login({required String phone, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(authApiProvider).login(phone: phone, password: password);
      await TokenStorage.instance.write(result.token);
      return result.consumer;
    });
  }

  Future<void> logout() async {
    await TokenStorage.instance.clear();
    state = const AsyncData(null);
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, AppConsumer?>(AuthController.new);

final showOfflineProvider = StateProvider<bool>((ref) => false);

final mechanicsListProvider = FutureProvider<List<Mechanic>>((ref) {
  final showOffline = ref.watch(showOfflineProvider);
  return ref.watch(mechanicsApiProvider).list(onlineOnly: !showOffline);
});
