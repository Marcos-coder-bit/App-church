// lib/screens/maps/maps_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../data/local/database.dart';
import '../../providers/auth_provider.dart';
import '../../providers/content_provider.dart';
import '../../services/location_service.dart';
import '../../widgets/app_bar_actions.dart';
import 'dialogs/add_cell_dialog.dart';
import 'widgets/cell_side_panel.dart';

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});
  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchCtrl = TextEditingController();
  LatLng _center =
      const LatLng(AppConstants.defaultMapLat, AppConstants.defaultMapLng);
  final double _zoom = AppConstants.defaultMapZoom;
  LatLng? _userLocation;
  LatLng? _searchedLocation;
  List<LocationResult> _searchResults = [];
  bool _searchLoading = false;
  bool _showPanel = false;
  Cell? _selectedCell;
  bool _showRemoveMode = false;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _getUserLocation() async {
    final pos = await LocationService.getCurrentPosition();
    if (pos != null && mounted) {
      setState(() {
        _userLocation = pos;
        _center = pos;
      });
      _mapController.move(pos, 14.0);
    }
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _searchLoading = true);
    final results = await LocationService.searchAddress(query);
    if (mounted) {
      setState(() {
        _searchResults = results;
        _searchLoading = false;
      });
    }
  }

  void _goToSearchResult(LocationResult result) {
    setState(() {
      _searchedLocation = result.position;
      _searchResults = [];
      _searchCtrl.text = result.displayName?.split(',').first ?? '';
    });
    _mapController.move(result.position, 15.0);
  }

  void _onCellTap(Cell cell) {
    setState(() {
      _selectedCell = cell;
      _showPanel = true;
    });
  }

  void _onAdd() {
    showDialog(
      context: context,
      builder: (_) => AddCellDialog(
        initialPosition: _userLocation ??
            const LatLng(AppConstants.defaultMapLat, AppConstants.defaultMapLng),
      ),
    );
  }

  void _onRemove() {
    setState(() => _showRemoveMode = !_showRemoveMode);
  }

  @override
  Widget build(BuildContext context) {
    final cells = context.watch<CellProvider>().cells;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: ChurchAppBar(
        title: 'Mapa',
        showManageButton: auth.canManageContent,
        onManageAdd: _onAdd,
        onManageRemove: _onRemove,
      ),
      body: Stack(
        children: [
          // ── Mapa ─────────────────────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: _zoom,
              onTap: (_, __) => setState(() {
                _showPanel = false;
                _selectedCell = null;
              }),
            ),
            children: [
              TileLayer(
                urlTemplate: AppConstants.osmTileUrl,
                userAgentPackageName: AppConstants.packageName,
              ),
              MarkerLayer(markers: [
                // Localização do usuário
                if (_userLocation != null)
                  Marker(
                    point: _userLocation!,
                    width: 40,
                    height: 40,
                    child: const _UserMarker(),
                  ),
                // Localização pesquisada
                if (_searchedLocation != null)
                  Marker(
                    point: _searchedLocation!,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_on,
                        color: Colors.blue, size: 40),
                  ),
                // Células
                ...cells.map((cell) => Marker(
                      point: LatLng(cell.latitude, cell.longitude),
                      width: 50,
                      height: 50,
                      child: GestureDetector(
                        onTap: () => _onCellTap(cell),
                        child: _CellMarker(
                          selected: _selectedCell?.id == cell.id,
                        ),
                      ),
                    )),
              ]),
            ],
          ),

          // ── Barra de pesquisa ─────────────────────────────────────────────
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              children: [
                Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Pesquisar endereço...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchLoading
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2)),
                            )
                          : _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() {
                                      _searchResults = [];
                                      _searchedLocation = null;
                                    });
                                  },
                                )
                              : null,
                      border: InputBorder.none,
                      filled: true,
                      fillColor: Theme.of(context).cardColor,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                    onChanged: _search,
                  ),
                ),
                // ── Resultados da pesquisa ────────────────────────────────
                if (_searchResults.isNotEmpty)
                  Material(
                    elevation: 4,
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(12)),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: _searchResults.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final r = _searchResults[i];
                          return ListTile(
                            dense: true,
                            leading: const Icon(Icons.place_outlined,
                                size: 20),
                            title: Text(
                              r.displayName ?? 'Local desconhecido',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                            onTap: () => _goToSearchResult(r),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ── Botão de GPS ──────────────────────────────────────────────────
          Positioned(
            bottom: _showPanel ? 320 : 24,
            right: 16,
            child: FloatingActionButton.small(
              heroTag: 'gps',
              tooltip: 'Minha localização',
              onPressed: _getUserLocation,
              child: const Icon(Icons.my_location),
            ),
          ),

          // ── Botão para abrir lista de células ─────────────────────────────
          Positioned(
            bottom: _showPanel ? 320 : 24,
            right: 66,
            child: FloatingActionButton.small(
              heroTag: 'cells_list',
              tooltip: 'Ver células',
              backgroundColor: Theme.of(context).colorScheme.secondary,
              child: const Icon(Icons.list, color: Colors.black87),
              onPressed: () => setState(() => _showPanel = !_showPanel),
            ),
          ),

          // ── Painel lateral de células ──────────────────────────────────────
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            bottom: 0,
            left: 0,
            right: 0,
            height: _showPanel ? 340 : 0,
            child: CellSidePanel(
              cells: cells,
              selectedCell: _selectedCell,
              showRemoveMode: _showRemoveMode && auth.canManageContent,
              onCellTap: (cell) {
                setState(() => _selectedCell = cell);
                _mapController.move(
                    LatLng(cell.latitude, cell.longitude), 15.0);
              },
              onCellRemove: (cell) async {
                final cellProvider = context.read<CellProvider>();
                final confirm = await showDeleteConfirmation(
                  context,
                  itemName: cell.name,
                  details: cell.address,
                );
                if (confirm && mounted) {
                  cellProvider.deleteCell(cell.id);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UserMarker extends StatelessWidget {
  const _UserMarker();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.blue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
              color: Colors.blue.withValues(alpha: 0.4),
              blurRadius: 8,
              spreadRadius: 2),
        ],
      ),
    );
  }
}

class _CellMarker extends StatelessWidget {
  final bool selected;
  const _CellMarker({this.selected = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Icon(
      Icons.home_work,
      size: selected ? 44 : 36,
      color: selected ? scheme.secondary : scheme.primary,
    );
  }
}
