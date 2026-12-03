import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class UbicacionService {
  Future<Position> obtener() async {
    try {
      if (!kIsWeb && !await Geolocator.isLocationServiceEnabled()) {
        throw const FormatException(
          'Activa la ubicación del dispositivo e inténtalo otra vez.',
        );
      }
      // En web, getCurrentPosition también solicita permiso si el navegador lo necesita.
      if (!kIsWeb) {
        var permiso = await Geolocator.checkPermission();
        if (permiso == LocationPermission.denied) {
          permiso = await Geolocator.requestPermission();
        }
        if (permiso == LocationPermission.deniedForever) {
          throw const FormatException(
            'Habilita la ubicación para FrioTrack en Ajustes.',
          );
        }
        if (permiso == LocationPermission.denied) {
          throw const FormatException('Permiso de ubicación denegado.');
        }
      }
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } on TimeoutException {
      throw const FormatException(
        'La ubicación tardó demasiado. Puedes volver a intentarlo.',
      );
    } on PermissionDeniedException {
      throw const FormatException(
        'Ubicación bloqueada. Revisa el permiso del sitio o de la aplicación.',
      );
    } on LocationServiceDisabledException {
      throw const FormatException('El servicio de ubicación está desactivado.');
    } on FormatException {
      rethrow;
    } catch (_) {
      throw FormatException(
        kIsWeb
            ? 'Ubicación no disponible. Usa localhost o HTTPS y revisa el permiso en Chrome.'
            : 'No se pudo obtener la posición del dispositivo.',
      );
    }
  }
}
