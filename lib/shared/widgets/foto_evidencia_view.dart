import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../app/theme.dart';

/// Renderiza evidencia fotográfica tanto desde Firebase Storage (URL HTTPS)
/// como desde registros legacy en Base64 para no perder inspecciones existentes.
class FotoEvidenciaView extends StatelessWidget {
  const FotoEvidenciaView({
    super.key,
    required this.fotoUrl,
    this.height = 170,
    this.borderRadius = 10,
  });

  final String fotoUrl;
  final double height;
  final double borderRadius;

  Uint8List? _decodeBase64(String dataUri) {
    try {
      final raw = dataUri.contains(',') ? dataUri.split(',').last : dataUri;
      return base64Decode(raw);
    } catch (_) {
      return null;
    }
  }

  Widget _errorPlaceholder(String message) {
    return Container(
      height: height,
      width: double.infinity,
      color: const Color(0xFFF1F5F9),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.broken_image_outlined, color: AppColors.textSecondary, size: 32),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = fotoUrl.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();

    Widget imageWidget;
    if (trimmed.startsWith('data:image')) {
      final bytes = _decodeBase64(trimmed);
      if (bytes == null) {
        imageWidget = _errorPlaceholder('No se pudo leer la fotografía almacenada.');
      } else {
        imageWidget = Image.memory(
          bytes,
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              _errorPlaceholder('No se pudo mostrar la imagen.'),
        );
      }
    } else {
      imageWidget = Image.network(
        trimmed,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            height: height,
            width: double.infinity,
            color: const Color(0xFFF1F5F9),
            alignment: Alignment.center,
            child: const CircularProgressIndicator(strokeWidth: 2.5),
          );
        },
        errorBuilder: (_, _, _) =>
            _errorPlaceholder('No se pudo cargar la foto desde la nube.'),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: imageWidget,
    );
  }
}
