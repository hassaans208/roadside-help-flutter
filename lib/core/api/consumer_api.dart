import '../models/consumer.dart';
import 'api_client.dart';

class ConsumerAuthApi {
  ConsumerAuthApi(this._client);
  final ApiClient _client;

  Future<ConsumerAuthResult> signup({required String name, required String phone, required String password}) =>
      _client.post('/consumer/auth/signup', auth: false, body: {'name': name, 'phone': phone, 'password': password}, map: (d) => ConsumerAuthResult.fromJson(d));

  Future<ConsumerAuthResult> login({required String phone, required String password}) =>
      _client.post('/consumer/auth/login', auth: false, body: {'phone': phone, 'password': password}, map: (d) => ConsumerAuthResult.fromJson(d));

  Future<AppConsumer> me() => _client.get('/consumer/me', map: (d) => AppConsumer.fromJson(d));
}

class MechanicsApi {
  MechanicsApi(this._client);
  final ApiClient _client;

  Future<List<Mechanic>> list({bool onlineOnly = true}) => _client.get(
        '/consumer/mechanics',
        query: {'online': onlineOnly.toString()},
        map: (d) {
          final data = d is Map ? d['data'] : d;
          if (data is! List) return <Mechanic>[];
          return data.map((e) => Mechanic.fromJson(e)).toList();
        },
      );

  Future<void> logCall(String staffId) => _client.post('/consumer/call-log', body: {'staffId': staffId});
}
