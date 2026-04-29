import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final bool isAuthenticated;
  final bool hasMacroPlan;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.isAuthenticated = false,
    this.hasMacroPlan = false,
  });

  static const empty = User(id: '', email: '', name: '');

  User copyWith({
    String? id,
    String? email,
    String? name,
    bool? isAuthenticated,
    bool? hasMacroPlan,
  }) => User(
    id: id ?? this.id,
    email: email ?? this.email,
    name: name ?? this.name,
    isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    hasMacroPlan: hasMacroPlan ?? this.hasMacroPlan,
  );

  @override
  List<Object?> get props => [id, email, name, isAuthenticated, hasMacroPlan];
}