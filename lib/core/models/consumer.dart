class AppConsumer {
  AppConsumer({required this.id, required this.name, required this.phone});
  final String id;
  final String name;
  final String phone;

  factory AppConsumer.fromJson(Map<String, dynamic> j) => AppConsumer(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        phone: j['phone'] ?? '',
      );
}

class ConsumerAuthResult {
  ConsumerAuthResult({required this.token, required this.consumer});
  final String token;
  final AppConsumer consumer;

  factory ConsumerAuthResult.fromJson(Map<String, dynamic> j) =>
      ConsumerAuthResult(token: j['token'] ?? '', consumer: AppConsumer.fromJson(j['consumer'] ?? {}));
}

class Mechanic {
  Mechanic({
    required this.id,
    required this.name,
    required this.designation,
    required this.phone,
    required this.online,
    required this.workshopName,
    required this.photo,
  });

  final String id;
  final String name;
  final String designation;
  final String phone;
  final bool online;
  final String workshopName;
  final String photo;

  factory Mechanic.fromJson(Map<String, dynamic> j) => Mechanic(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        designation: j['designation'] ?? '',
        phone: j['phone'] ?? '',
        online: j['online'] ?? false,
        workshopName: j['workshopName'] ?? '',
        photo: j['photo'] ?? '',
      );
}
