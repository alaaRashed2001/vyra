import 'package:equatable/equatable.dart';

class GeoLocation extends Equatable {
  const GeoLocation({required this.lat, required this.long});

  final String lat;
  final String long;

  GeoLocation copyWith({String? lat, String? long}) {
    return GeoLocation(lat: lat ?? this.lat, long: long ?? this.long);
  }

  @override
  List<Object?> get props => [lat, long];
}

class UserAddress extends Equatable {
  const UserAddress({
    required this.city,
    required this.street,
    required this.number,
    required this.zipcode,
    required this.geolocation,
  });

  final String city;
  final String street;
  final int number;
  final String zipcode;
  final GeoLocation geolocation;

  String get formatted {
    final streetLine = [
      if (number > 0) '$number',
      if (street.isNotEmpty) street,
    ].join(' ');
    final cityLine = [
      if (city.isNotEmpty) city,
      if (zipcode.isNotEmpty) zipcode,
    ].join(' ');
    return [
      if (streetLine.isNotEmpty) streetLine,
      if (cityLine.isNotEmpty) cityLine,
    ].join(', ');
  }

  UserAddress copyWith({
    String? city,
    String? street,
    int? number,
    String? zipcode,
    GeoLocation? geolocation,
  }) {
    return UserAddress(
      city: city ?? this.city,
      street: street ?? this.street,
      number: number ?? this.number,
      zipcode: zipcode ?? this.zipcode,
      geolocation: geolocation ?? this.geolocation,
    );
  }

  @override
  List<Object?> get props => [city, street, number, zipcode, geolocation];
}

class UserName extends Equatable {
  const UserName({required this.firstname, required this.lastname});

  final String firstname;
  final String lastname;

  String get fullName => '$firstname $lastname'.trim();

  String get initials {
    final first = firstname.isNotEmpty ? firstname[0] : '';
    final last = lastname.isNotEmpty ? lastname[0] : '';
    final value = '$first$last'.toUpperCase();
    return value.isEmpty ? '?' : value;
  }

  UserName copyWith({String? firstname, String? lastname}) {
    return UserName(
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
    );
  }

  @override
  List<Object?> get props => [firstname, lastname];
}

class User extends Equatable {
  const User({
    required this.id,
    required this.email,
    required this.username,
    required this.name,
    required this.address,
    required this.phone,
  });

  final int id;
  final String email;
  final String username;
  final UserName name;
  final UserAddress address;
  final String phone;

  User copyWith({
    int? id,
    String? email,
    String? username,
    UserName? name,
    UserAddress? address,
    String? phone,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
    );
  }

  @override
  List<Object?> get props => [id, email, username, name, address, phone];
}
