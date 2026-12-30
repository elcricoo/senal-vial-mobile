import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../app/config.dart';
import '../models/senaletica_model.dart';

/// Servicio para generar, descargar en galería, compartir e imprimir códigos QR (RF-41 y RF-42).
/// El QR codifica únicamente el identificador único de la señalética (sin datos personales).
class QrExportService {
  const QrExportService._();

  /// Renderiza una tarjeta PNG en alta resolución con el QR y metadatos visibles del activo.
  static Future<Uint8List> buildQrLabelPng(Senaletica senaletica) async {
    const double width = 900;
    const double height = 1080;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Fondo blanco limpio para facilitar escaneo e impresión
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(const Rect.fromLTWH(0, 0, width, height), bgPaint);

    // Encabezado corporativo
    final headerPaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawRect(const Rect.fromLTWH(0, 0, width, 150), headerPaint);

    final amberBarPaint = Paint()..color = const Color(0xFFF59E0B);
    canvas.drawRect(const Rect.fromLTWH(0, 150, width, 14), amberBarPaint);

    _drawCenteredText(
      canvas,
      text: AppConfig.appName.toUpperCase(),
      y: 44,
      width: width,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 48,
        fontWeight: FontWeight.w800,
        letterSpacing: 3,
      ),
    );
    _drawCenteredText(
      canvas,
      text: 'ETIQUETA DE IDENTIFICACIÓN VIAL',
      y: 102,
      width: width,
      style: const TextStyle(
        color: Color(0xFFFCD34D),
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
      ),
    );

    // Renderizar QR con el payload mínimo (solo ID)
    final painter = QrPainter(
      data: senaletica.qrPayload,
      version: QrVersions.auto,
      gapless: true,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: Color(0xFF0F172A),
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: Color(0xFF0F172A),
      ),
    );

    const double qrSize = 560;
    const double qrLeft = (width - qrSize) / 2;
    const double qrTop = 215;

    final qrBorderPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(qrLeft - 24, qrTop - 24, qrSize + 48, qrSize + 48),
        const Radius.circular(20),
      ),
      qrBorderPaint,
    );

    canvas.save();
    canvas.translate(qrLeft, qrTop);
    painter.paint(canvas, const Size(qrSize, qrSize));
    canvas.restore();

    // ID visible en grande
    _drawCenteredText(
      canvas,
      text: senaletica.id,
      y: 830,
      width: width,
      style: const TextStyle(
        color: Color(0xFF0F172A),
        fontSize: 64,
        fontWeight: FontWeight.w900,
        letterSpacing: 2,
      ),
    );

    // Nombre y ubicación
    _drawCenteredText(
      canvas,
      text: senaletica.nombre,
      y: 915,
      width: width,
      maxLines: 2,
      horizontalPadding: 48,
      style: const TextStyle(
        color: Color(0xFF334155),
        fontSize: 30,
        fontWeight: FontWeight.w600,
      ),
    );

    _drawCenteredText(
      canvas,
      text: senaletica.ubicacionTexto,
      y: 990,
      width: width,
      maxLines: 2,
      horizontalPadding: 56,
      style: const TextStyle(
        color: Color(0xFF64748B),
        fontSize: 22,
        fontWeight: FontWeight.w400,
      ),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw Exception('No se pudo generar la imagen del código QR.');
    }
    return byteData.buffer.asUint8List();
  }

  static void _drawCenteredText(
    Canvas canvas, {
    required String text,
    required double y,
    required double width,
    required TextStyle style,
    int maxLines = 1,
    double horizontalPadding = 24,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: '...',
    );
    textPainter.layout(maxWidth: width - (horizontalPadding * 2));
    final dx = (width - textPainter.width) / 2;
    textPainter.paint(canvas, Offset(dx, y));
  }

  static Future<File> _writeTempPng(Senaletica senaletica) async {
    final bytes = await buildQrLabelPng(senaletica);
    final dir = await getTemporaryDirectory();
    final safeName = senaletica.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final file = File('${dir.path}/QR_$safeName.png');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// Guarda la etiqueta PNG del QR en la galería del dispositivo Android.
  static Future<void> guardarEnGaleria(Senaletica senaletica) async {
    final hasPermission = await Gal.hasPermission(toAlbum: true);
    if (!hasPermission) {
      final granted = await Gal.requestPermission(toAlbum: true);
      if (!granted) {
        throw Exception(
          'Permiso de almacenamiento/galería denegado. Habilítalo en los ajustes para descargar el QR.',
        );
      }
    }

    final file = await _writeTempPng(senaletica);
    await Gal.putImage(file.path, album: AppConfig.appName);
  }

  /// Comparte la etiqueta PNG del QR mediante la hoja nativa de Android.
  static Future<void> compartirQr(Senaletica senaletica) async {
    final file = await _writeTempPng(senaletica);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        subject: 'Código QR ${senaletica.id} - ${AppConfig.appName}',
        text: 'Etiqueta QR de la señalética ${senaletica.id}: ${senaletica.nombre}',
      ),
    );
  }

  /// Genera un documento PDF imprimible con la etiqueta QR y abre el cuadro de impresión.
  static Future<void> imprimirQr(Senaletica senaletica) async {
    final pngBytes = await buildQrLabelPng(senaletica);
    final memoryImage = pw.MemoryImage(pngBytes);

    final doc = pw.Document(
      title: 'QR ${senaletica.id} - ${AppConfig.appName}',
      author: AppConfig.appName,
    );

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Container(
              width: 340,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400, width: 1),
                borderRadius: pw.BorderRadius.circular(12),
              ),
              child: pw.Image(memoryImage, fit: pw.BoxFit.contain),
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      name: 'QR_${senaletica.id}.pdf',
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
  }
}
