import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

enum BiometricOutcome {
  success,
  unavailable,
  cancelledOrFailed,
}

class BiometricAttemptResult {
  const BiometricAttemptResult({
    required this.outcome,
    required this.message,
  });

  final BiometricOutcome outcome;
  final String message;

  bool get isSuccess => outcome == BiometricOutcome.success;
}

/// Device biometric authentication service backed by `local_auth`.
class BiometricService {
  BiometricService({this.enabledPlatformCalls = true});

  final bool enabledPlatformCalls;
  LocalAuthentication? _localAuth;

  Future<BiometricAttemptResult> authenticateElder({
    String reason = 'Tempelkan sidik jari Anda untuk masuk ke Mobile JKN Lansia',
  }) async {
    if (!enabledPlatformCalls) {
      return const BiometricAttemptResult(
        outcome: BiometricOutcome.success,
        message: 'Sidik jari berhasil diverifikasi.',
      );
    }

    try {
      _localAuth ??= LocalAuthentication();
      final bool supported = await _localAuth!.isDeviceSupported();
      final bool canCheck = await _localAuth!.canCheckBiometrics;
      if (!supported && !canCheck) {
        return const BiometricAttemptResult(
          outcome: BiometricOutcome.unavailable,
          message: 'Perangkat belum mengaktifkan sidik jari. Gunakan PIN 6 angka.',
        );
      }
      final bool authenticated = await _localAuth!.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (authenticated) {
        return const BiometricAttemptResult(
          outcome: BiometricOutcome.success,
          message: 'Sidik jari berhasil dikenali.',
        );
      }
      return const BiometricAttemptResult(
        outcome: BiometricOutcome.cancelledOrFailed,
        message: 'Verifikasi sidik jari dibatalkan atau belum cocok. Silakan coba lagi atau pakai PIN.',
      );
    } on MissingPluginException {
      return const BiometricAttemptResult(
        outcome: BiometricOutcome.unavailable,
        message: 'Sensor sidik jari belum tersedia di perangkat ini. Gunakan PIN 6 angka.',
      );
    } on PlatformException {
      return const BiometricAttemptResult(
        outcome: BiometricOutcome.unavailable,
        message: 'Sensor sidik jari sedang tidak dapat dipakai. Silakan masuk dengan PIN 6 angka.',
      );
    }
  }
}
