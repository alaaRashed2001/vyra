import 'package:equatable/equatable.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';
import 'package:vyra/features/auth/domain/entities/biometric_capability.dart';
import 'package:vyra/features/products/domain/entities/product.dart';
import 'package:vyra/features/profile/domain/entities/local_profile_override.dart';
import 'package:vyra/features/users/domain/entities/user.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileGuest extends ProfileState {
  const ProfileGuest();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded({
    required this.session,
    required this.localOverride,
    this.serverUser,
    this.favoriteProducts = const [],
    this.capability,
    this.serverLoadFailed = false,
    this.notice,
  });

  final AuthSession session;
  final User? serverUser;
  final LocalProfileOverride localOverride;
  final List<Product> favoriteProducts;
  final BiometricCapability? capability;
  final bool serverLoadFailed;
  final String? notice;

  User get displayUser {
    return localOverride.applyTo(serverUser ?? sessionAsUser);
  }

  bool get hasServerProfile => serverUser != null;

  User get sessionAsUser {
    final display = session.displayName?.trim() ?? '';
    final parts = display
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    return User(
      id: session.userId ?? 0,
      email: session.email ?? '',
      username: '',
      name: UserName(
        firstname: parts.isNotEmpty ? parts.first : '',
        lastname: parts.length > 1 ? parts.sublist(1).join(' ') : '',
      ),
      address: const UserAddress(
        city: '',
        street: '',
        number: 0,
        zipcode: '',
        geolocation: GeoLocation(lat: '0', long: '0'),
      ),
      phone: '',
    );
  }

  bool get hasLocalEdits => localOverride.hasEdits;

  ProfileLoaded copyWith({
    AuthSession? session,
    User? serverUser,
    LocalProfileOverride? localOverride,
    List<Product>? favoriteProducts,
    BiometricCapability? capability,
    bool? serverLoadFailed,
    String? notice,
    bool clearNotice = false,
  }) {
    return ProfileLoaded(
      session: session ?? this.session,
      serverUser: serverUser ?? this.serverUser,
      localOverride: localOverride ?? this.localOverride,
      favoriteProducts: favoriteProducts ?? this.favoriteProducts,
      capability: capability ?? this.capability,
      serverLoadFailed: serverLoadFailed ?? this.serverLoadFailed,
      notice: clearNotice ? null : notice ?? this.notice,
    );
  }

  @override
  List<Object?> get props => [
    session,
    serverUser,
    localOverride,
    favoriteProducts,
    capability,
    serverLoadFailed,
    notice,
  ];
}

final class ProfileFailure extends ProfileState {
  const ProfileFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
