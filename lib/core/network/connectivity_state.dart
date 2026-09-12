import 'package:equatable/equatable.dart';

class ConnectivityState extends Equatable {
  const ConnectivityState({this.isConnected = true});

  final bool isConnected;

  @override
  List<Object?> get props => [isConnected];
}
