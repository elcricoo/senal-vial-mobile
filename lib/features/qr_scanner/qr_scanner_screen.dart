import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/services/senaletica_service.dart';
import '../../shared/utils/error_mapper.dart';
import '../../shared/widgets/state_views.dart';

/// Escáner QR real con cámara, control de permisos y prevención de lecturas repetidas (RF-33, RF-43, RF-44).
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen>
    with WidgetsBindingObserver {
  final _service = SenaleticaService();
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );

  bool _checkingPermission = true;
  bool _hasPermission = false;
  bool _permanentlyDenied = false;
  bool _isProcessing = false;
  bool _torchEnabled = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAndRequestPermission();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_hasPermission) {
      _recheckPermissionOnResume();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _recheckPermissionOnResume() async {
    final status = await Permission.camera.status;
    if (!mounted) return;
    if (status.isGranted) {
      setState(() {
        _hasPermission = true;
        _permanentlyDenied = false;
        _checkingPermission = false;
      });
    }
  }

  Future<void> _checkAndRequestPermission() async {
    setState(() {
      _checkingPermission = true;
      _statusMessage = null;
    });

    final status = await Permission.camera.request();
    if (!mounted) return;

    setState(() {
      _hasPermission = status.isGranted;
      _permanentlyDenied = status.isPermanentlyDenied;
      _checkingPermission = false;
    });
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final rawValue = capture.barcodes.firstOrNull?.rawValue?.trim();
    if (rawValue == null || rawValue.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _statusMessage = 'Verificando "$rawValue"...';
    });

    try {
      await _controller.stop();
      final result = await _service.buscarPorQR(rawValue);
      if (!mounted) return;

      switch (result.status) {
        case QrLookupStatus.found:
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.senaleticaDetalle,
            arguments: result.senaletica!,
          );
          return;
        case QrLookupStatus.inactive:
          _showErrorAndResume(
            'La señalética "$rawValue" existe, pero se encuentra inactiva.',
          );
          return;
        case QrLookupStatus.notFound:
          _showErrorAndResume(
            'Código QR "$rawValue" no registrado en el sistema.',
          );
          return;
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorAndResume(
        ErrorMapper.fromGeneral(
          e,
          fallback: 'No se pudo consultar el código QR.',
        ),
      );
    }
  }

  Future<void> _showErrorAndResume(String message) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.estadoMalo,
        duration: const Duration(seconds: 3),
      ),
    );
    setState(() => _statusMessage = message);

    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    setState(() {
      _isProcessing = false;
      _statusMessage = null;
    });
    if (_hasPermission) {
      try {
        await _controller.start();
      } catch (_) {
        // Si la pantalla ya se cerró o cámara no responde, ignorar.
      }
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
      if (!mounted) return;
      setState(() => _torchEnabled = !_torchEnabled);
    } catch (_) {
      // Dispositivo sin flash o no disponible.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear QR'),
        actions: [
          if (_hasPermission)
            IconButton(
              tooltip: _torchEnabled ? 'Apagar linterna' : 'Encender linterna',
              onPressed: _toggleTorch,
              icon: Icon(
                _torchEnabled ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              ),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_checkingPermission) {
      return const LoadingStateView(message: 'Verificando permiso de cámara...');
    }

    if (!_hasPermission) {
      return ErrorStateView(
        icon: Icons.no_photography_rounded,
        title: 'Permiso de cámara requerido',
        message: _permanentlyDenied
            ? 'El permiso de cámara fue denegado permanentemente. Ábrelo en los ajustes del dispositivo para escanear códigos QR.'
            : 'Necesitamos acceso a la cámara para leer el código QR de la señalética en terreno.',
        retryLabel: _permanentlyDenied ? 'Abrir Ajustes' : 'Permitir cámara',
        onRetry: _permanentlyDenied
            ? () => openAppSettings()
            : _checkAndRequestPermission,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
          errorBuilder: (context, error) {
            return ErrorStateView(
              icon: Icons.videocam_off_rounded,
              title: 'Cámara no disponible',
              message:
                  'No se pudo iniciar la cámara (${error.errorCode.name}). Verifica los permisos en Android y vuelve a intentar.',
              retryLabel: 'Abrir Ajustes',
              onRetry: () => openAppSettings(),
            );
          },
        ),

        // Marco guía centrado responsivo
        Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final boxSize = (constraints.maxWidth * 0.68).clamp(200.0, 280.0);
              return Container(
                width: boxSize,
                height: boxSize,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.primaryAmber,
                    width: 3.5,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
              );
            },
          ),
        ),

        // Instrucción inferior
        Positioned(
          left: 16,
          right: 16,
          bottom: 28,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSlate.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _statusMessage ??
                  'Apunta la cámara al código QR de la señalética para abrir su ficha.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        if (_isProcessing)
          Container(
            color: Colors.black.withValues(alpha: 0.52),
            child: const LoadingStateView(message: 'Resolviendo señalética...'),
          ),
      ],
    );
  }
}
