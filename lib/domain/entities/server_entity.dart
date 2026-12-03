/// موجودیت دامنه‌ای سرور (مستقل از لایه داده)
class ServerEntity {
  final String id;
  final String name;
  final String address;
  final int port;

  const ServerEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.port,
  });
}
