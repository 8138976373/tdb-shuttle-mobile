import 'package:equatable/equatable.dart';

class ShuttleRoute extends Equatable {
  const ShuttleRoute({
    required this.id,
    required this.name,
    required this.origin,
    required this.destination,
    required this.tag,
  });

  final String id;
  final String name;
  final String origin;
  final String destination;
  final String tag;

  @override
  List<Object?> get props => <Object?>[id, name, origin, destination, tag];
}
