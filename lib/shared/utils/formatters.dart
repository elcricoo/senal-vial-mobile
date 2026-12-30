import 'package:intl/intl.dart';
import '../../app/config.dart';

/// Utilidades de formato y validación reutilizables.
class AppFormatters {
  const AppFormatters._();

  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _dateOnly = DateFormat('dd/MM/yyyy');

  static String fechaHora(DateTime? fecha, {String placeholder = 'Sincronizando...'}) {
    if (fecha == null) return placeholder;
    return _dateTime.format(fecha.toLocal());
  }

  static String fechaCorta(DateTime? fecha, {String placeholder = 'No registrada'}) {
    if (fecha == null) return placeholder;
    return _dateOnly.format(fecha.toLocal());
  }
}

class AppValidators {
  const AppValidators._();

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Ingresa tu correo electrónico.';
    if (!_emailRegex.hasMatch(trimmed)) return 'Ingresa un correo electrónico válido.';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Ingresa tu contraseña.';
    if (text.length < 6) return 'La contraseña debe tener al menos 6 caracteres.';
    return null;
  }

  static String? requiredText(String? value, {String fieldName = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es obligatorio.';
    }
    return null;
  }

  static String? senaleticaId(String? value) {
    final trimmed = value?.trim().toUpperCase() ?? '';
    if (trimmed.isEmpty) return 'El ID de la señalética es obligatorio.';
    if (!AppConfig.senaleticaIdRegex.hasMatch(trimmed)) {
      return 'Usa el formato SIG-0001 (SIG- seguido de al menos 4 dígitos).';
    }
    return null;
  }
}
