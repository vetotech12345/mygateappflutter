import 'package:flutter/foundation.dart';

import '../../core/utils/json_reader.dart';

@immutable
class SocietyRef {
  const SocietyRef({required this.id, required this.name, this.city});

  factory SocietyRef.fromJson(Map<String, dynamic> json) =>
      SocietyRef(id: json.reqString('id'), name: json.reqString('name'), city: json.optString('city'));

  final String id;
  final String name;
  final String? city;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'city': city};
}

@immutable
class FlatRef {
  const FlatRef({required this.id, required this.tower, required this.number});

  factory FlatRef.fromJson(Map<String, dynamic> json) =>
      FlatRef(id: json.reqString('id'), tower: json.reqString('tower'), number: json.reqString('number'));

  final String id;

  /// Tower / wing name, e.g. "A".
  final String tower;

  /// Flat number within the tower, e.g. "1204".
  final String number;

  /// "A-1204"
  String get label => '$tower-$number';

  String get towerLabel => 'Tower $tower';

  Map<String, dynamic> toJson() => {'id': id, 'tower': tower, 'number': number};

  @override
  bool operator ==(Object other) => other is FlatRef && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

@immutable
class GateRef {
  const GateRef({required this.id, required this.name});

  factory GateRef.fromJson(Map<String, dynamic> json) => GateRef(id: json.reqString('id'), name: json.reqString('name'));

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  bool operator ==(Object other) => other is GateRef && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
