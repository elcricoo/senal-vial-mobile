import 'package:flutter/material.dart';
import '../../app/config.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/models/estado_conservacion.dart';
import '../../data/models/senaletica_model.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/senaletica_service.dart';
import '../../shared/utils/error_mapper.dart';
import '../../shared/widgets/estado_badge.dart';
import '../../shared/widgets/state_views.dart';

/// Pantalla principal: menú técnico, accesos a escáner/creación y listado Firestore (RF-29).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  final _senaleticaService = SenaleticaService();
  final _searchCtrl = TextEditingController();

  String _searchQuery = '';
  String _estadoFiltro = 'Todos';
  bool _signingOut = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmSignOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Deseas salir de tu sesión de técnico en Señal Vial?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.estadoMalo,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    setState(() => _signingOut = true);
    try {
      await _authService.signOut();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorMapper.fromGeneral(e)),
          backgroundColor: AppColors.estadoMalo,
        ),
      );
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  List<Senaletica> _filtrar(List<Senaletica> lista) {
    final query = _searchQuery.trim().toLowerCase();
    return lista.where((item) {
      final matchesEstado =
          _estadoFiltro == 'Todos' || item.estadoActual == _estadoFiltro;
      if (!matchesEstado) return false;
      if (query.isEmpty) return true;
      return item.id.toLowerCase().contains(query) ||
          item.nombre.toLowerCase().contains(query) ||
          item.ubicacionTexto.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primaryAmber,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.traffic_rounded,
                size: 18,
                color: AppColors.secondarySlate,
              ),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                AppConfig.appName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _signingOut ? null : _confirmSignOut,
            icon: _signingOut
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Banda de técnico autenticado
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryAmber.withValues(alpha: 0.14),
              border: const Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 18,
                  color: AppColors.secondarySlate,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Técnico activo: ${user?.email ?? 'Sin sesión'}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondarySlate,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Acciones principales de terreno
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 330;
                final scanBtn = ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.qrScanner),
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  label: const Text('ESCANEAR QR'),
                );
                final createBtn = OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.crearSenaletica),
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: const Text('NUEVA SEÑAL'),
                );

                if (isNarrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      scanBtn,
                      const SizedBox(height: 8),
                      createBtn,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: scanBtn),
                    const SizedBox(width: 10),
                    Expanded(child: createBtn),
                  ],
                );
              },
            ),
          ),

          // Buscador y filtro por estado
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Buscar por ID (SIG-0001), nombre o ubicación...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Limpiar búsqueda',
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
              ),
            ),
          ),

          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final filtro in [
                  'Todos',
                  ...EstadoConservacion.values.map((e) => e.label),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filtro),
                      selected: _estadoFiltro == filtro,
                      selectedColor: AppColors.secondarySlate,
                      labelStyle: TextStyle(
                        color: _estadoFiltro == filtro
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      onSelected: (_) => setState(() => _estadoFiltro = filtro),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Listado reactivo desde Cloud Firestore
          Expanded(
            child: StreamBuilder<List<Senaletica>>(
              stream: _senaleticaService.watchSenaleticas(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return ErrorStateView(
                    message: ErrorMapper.fromGeneral(
                      snapshot.error!,
                      fallback: 'Error al consultar las señaléticas.',
                    ),
                    onRetry: () => setState(() {}),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const LoadingStateView(
                    message: 'Cargando señaléticas desde Firestore...',
                  );
                }

                final todas = snapshot.data ?? const <Senaletica>[];
                if (todas.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.signpost_outlined,
                    title: 'Aún no hay señaléticas',
                    message:
                        'Registra tu primera señalética en terreno para generar su código QR y comenzar inspecciones.',
                    actionLabel: 'Crear señalética',
                    onAction: () => Navigator.pushNamed(
                      context,
                      AppRoutes.crearSenaletica,
                    ),
                  );
                }

                final filtradas = _filtrar(todas);
                if (filtradas.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.filter_list_off_rounded,
                    title: 'Sin resultados',
                    message:
                        'Ninguna señalética coincide con el filtro o búsqueda aplicada.',
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Inventario (${filtradas.length})',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'Toca una señal para ver su ficha',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        itemCount: filtradas.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = filtradas[index];
                          return _SenaleticaCard(
                            senaletica: item,
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.senaleticaDetalle,
                              arguments: item,
                            ),
                            onQrTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.qrPreview,
                              arguments: item,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SenaleticaCard extends StatelessWidget {
  const _SenaleticaCard({
    required this.senaletica,
    required this.onTap,
    required this.onQrTap,
  });

  final Senaletica senaletica;
  final VoidCallback onTap;
  final VoidCallback onQrTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.secondarySlate,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.signpost_rounded,
                  color: AppColors.primaryAmber,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            senaletica.id,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryAmberDark,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        EstadoBadge(
                          estadoTexto: senaletica.estadoActual,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      senaletica.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            senaletica.ubicacionTexto,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Ver código QR',
                onPressed: onQrTap,
                icon: const Icon(
                  Icons.qr_code_2_rounded,
                  color: AppColors.secondarySlate,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
