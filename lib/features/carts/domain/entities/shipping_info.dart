import 'package:equatable/equatable.dart';

class ShippingInfo extends Equatable {
  const ShippingInfo({
    this.fullName = '',
    this.phone = '',
    this.addressLine = '',
    this.city = '',
    this.postalCode = '',
    this.country = '',
  });

  final String fullName;
  final String phone;
  final String addressLine;
  final String city;
  final String postalCode;
  final String country;

  ShippingInfo copyWith({
    String? fullName,
    String? phone,
    String? addressLine,
    String? city,
    String? postalCode,
    String? country,
  }) {
    return ShippingInfo(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      addressLine: addressLine ?? this.addressLine,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
    );
  }

  String? get validationMessage {
    if (fullName.trim().isEmpty) return 'Full name is required';
    if (phone.trim().isEmpty) return 'Phone number is required';
    if (addressLine.trim().isEmpty) return 'Address is required';
    if (city.trim().isEmpty) return 'City is required';
    if (postalCode.trim().isEmpty) return 'Postal code is required';
    if (country.trim().isEmpty) return 'Country is required';
    return null;
  }

  bool get isValid => validationMessage == null;

  @override
  List<Object?> get props => [
    fullName,
    phone,
    addressLine,
    city,
    postalCode,
    country,
  ];
}
