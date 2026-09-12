import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/features/users/domain/entities/user.dart';
import 'package:vyra/features/users/domain/entities/user_write_params.dart';

class GeoLocationModel {
  const GeoLocationModel({required this.lat, required this.long});

  final String lat;
  final String long;

  factory GeoLocationModel.fromJson(Map<String, dynamic> json) {
    return GeoLocationModel(
      lat: JsonParser.asString(json['lat']),
      long: JsonParser.asString(json['long']),
    );
  }

  factory GeoLocationModel.fromEntity(GeoLocation entity) {
    return GeoLocationModel(lat: entity.lat, long: entity.long);
  }

  Map<String, dynamic> toJson() => {'lat': lat, 'long': long};

  GeoLocation toEntity() => GeoLocation(lat: lat, long: long);
}

class UserAddressModel {
  const UserAddressModel({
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
  final GeoLocationModel geolocation;

  factory UserAddressModel.fromJson(Map<String, dynamic> json) {
    return UserAddressModel(
      city: JsonParser.asString(json['city']),
      street: JsonParser.asString(json['street']),
      number: JsonParser.asInt(json['number']),
      zipcode: JsonParser.asString(json['zipcode']),
      geolocation: GeoLocationModel.fromJson(
        JsonParser.asMap(json['geolocation']),
      ),
    );
  }

  factory UserAddressModel.fromEntity(UserAddress entity) {
    return UserAddressModel(
      city: entity.city,
      street: entity.street,
      number: entity.number,
      zipcode: entity.zipcode,
      geolocation: GeoLocationModel.fromEntity(entity.geolocation),
    );
  }

  Map<String, dynamic> toJson() => {
    'city': city,
    'street': street,
    'number': number,
    'zipcode': zipcode,
    'geolocation': geolocation.toJson(),
  };

  UserAddress toEntity() {
    return UserAddress(
      city: city,
      street: street,
      number: number,
      zipcode: zipcode,
      geolocation: geolocation.toEntity(),
    );
  }
}

class UserNameModel {
  const UserNameModel({required this.firstname, required this.lastname});

  final String firstname;
  final String lastname;

  factory UserNameModel.fromJson(Map<String, dynamic> json) {
    return UserNameModel(
      firstname: JsonParser.asString(json['firstname']),
      lastname: JsonParser.asString(json['lastname']),
    );
  }

  factory UserNameModel.fromEntity(UserName entity) {
    return UserNameModel(
      firstname: entity.firstname,
      lastname: entity.lastname,
    );
  }

  Map<String, dynamic> toJson() => {
    'firstname': firstname,
    'lastname': lastname,
  };

  UserName toEntity() => UserName(firstname: firstname, lastname: lastname);
}

class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.username,
    required this.password,
    required this.name,
    required this.address,
    required this.phone,
  });

  final int id;
  final String email;
  final String username;
  final String password;
  final UserNameModel name;
  final UserAddressModel address;
  final String phone;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: JsonParser.asInt(json['id']),
      email: JsonParser.asString(json['email']),
      username: JsonParser.asString(json['username']),
      password: JsonParser.asString(json['password']),
      name: UserNameModel.fromJson(JsonParser.asMap(json['name'])),
      address: UserAddressModel.fromJson(JsonParser.asMap(json['address'])),
      phone: JsonParser.asString(json['phone']),
    );
  }

  factory UserModel.fromWriteParams(UserWriteParams params) {
    return UserModel(
      id: params.id ?? 0,
      email: params.email,
      username: params.username,
      password: params.password,
      name: UserNameModel.fromEntity(params.name),
      address: UserAddressModel.fromEntity(params.address),
      phone: params.phone,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'username': username,
    'password': password,
    'name': name.toJson(),
    'address': address.toJson(),
    'phone': phone,
  };

  Map<String, dynamic> toWriteJson() {
    final json = Map<String, dynamic>.from(toJson());
    if (id == 0) {
      json.remove('id');
    }
    return json;
  }

  User toEntity() {
    return User(
      id: id,
      email: email,
      username: username,
      name: name.toEntity(),
      address: address.toEntity(),
      phone: phone,
    );
  }
}
