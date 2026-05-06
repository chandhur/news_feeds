import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../repositories/location_repository.dart';

abstract class LocationEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchLocation extends LocationEvent {}

abstract class LocationState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LocationInitial extends LocationState {}

class LocationLoading extends LocationState {}

class LocationLoaded extends LocationState {
  final String city;
  LocationLoaded(this.city);

  @override
  List<Object?> get props => [city];
}

class LocationError extends LocationState {
  final String message;
  LocationError(this.message);

  @override
  List<Object?> get props => [message];
}

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final LocationRepository repository;

  LocationBloc({required this.repository}) : super(LocationInitial()) {
    on<FetchLocation>((event, emit) async {
      emit(LocationLoading());
      try {
        final city = await repository.getCurrentCity();
        emit(LocationLoaded(city));
      } catch (e) {
        emit(LocationError(e.toString()));
      }
    });
  }
}
