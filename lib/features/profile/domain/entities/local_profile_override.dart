import 'package:equatable/equatable.dart';
import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/features/users/domain/entities/user.dart';

class LocalProfileOverride extends Equatable {
  const LocalProfileOverride({
    this.firstname,
    this.lastname,
    this.email,
    this.phone,
    this.city,
    this.street,
    this.addressNumber,
    this.zipcode,
  });

  final String? firstname;
  final String? lastname;
  final String? email;
  final String? phone;
  final String? city;
  final String? street;
  final int? addressNumber;
  final String? zipcode;

  bool get hasEdits =>
      firstname != null ||
      lastname != null ||
      email != null ||
      phone != null ||
      city != null ||
      street != null ||
      addressNumber != null ||
      zipcode != null;

  User applyTo(User user) {
    return user.copyWith(
      email: email ?? user.email,
      phone: phone ?? user.phone,
      name: user.name.copyWith(
        firstname: firstname ?? user.name.firstname,
        lastname: lastname ?? user.name.lastname,
      ),
      address: user.address.copyWith(
        city: city ?? user.address.city,
        street: street ?? user.address.street,
        number: addressNumber ?? user.address.number,
        zipcode: zipcode ?? user.address.zipcode,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'firstname': firstname,
    'lastname': lastname,
    'email': email,
    'phone': phone,
    'city': city,
    'street': street,
    'addressNumber': addressNumber,
    'zipcode': zipcode,
  };

  factory LocalProfileOverride.fromJson(Map<String, dynamic> json) {
    return LocalProfileOverride(
      firstname: json['firstname'] as String?,
      lastname: json['lastname'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      city: json['city'] as String?,
      street: json['street'] as String?,
      addressNumber: JsonParser.asIntOrNull(json['addressNumber']),
      zipcode: json['zipcode'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    firstname,
    lastname,
    email,
    phone,
    city,
    street,
    addressNumber,
    zipcode,
  ];
}
