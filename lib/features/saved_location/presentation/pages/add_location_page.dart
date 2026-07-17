import 'dart:async';
import 'dart:convert';
import 'package:drift_app/features/map/presentation/widgets/search_bar.dart';
import 'package:drift_app/features/saved_location/domain/entities/saved_location.dart';
import 'package:drift_app/features/saved_location/presentation/cubits/saved_locations_cubit.dart';
import 'package:drift_app/shared/widgets/app_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../features/map/domain/entities/place_suggestion.dart';
import '../../../../features/map/presentation/widgets/suggestions_list.dart';
import '../../../../shared/widgets/app_button.dart';

class AddLocationPage extends StatefulWidget {
  const AddLocationPage({
    super.key,
    required this.userId,
    this.editLocation,
  });

  final String userId;
  final SavedLocation? editLocation;

  @override
  State<AddLocationPage> createState() => _AddLocationPageState();
}

class _AddLocationPageState extends State<AddLocationPage> {
  int _tab = 0;

  final _nameCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  final _mapCtrl = MapController();

  LatLng? _pickedPoint;
  String _pickedAddress = '';
  bool _saving = false;

  List<PlaceSuggestion> _searchSuggestions = [];
  bool _searchLoading = false;
  bool _showSuggestions = false;

  Timer? _debounce;

  static const _defaultCenter = LatLng(31.4165, 31.8133);

  bool get isEditMode => widget.editLocation != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      final loc = widget.editLocation!;
      _nameCtrl.text = loc.name;
      _searchCtrl.text = loc.address.split(',').first;
      _pickedPoint = LatLng(loc.lat, loc.lng);
      _pickedAddress = loc.address;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nameCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      setState(() {
        _searchSuggestions = [];
        _showSuggestions = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _fetchSuggestions(value.trim());
    });
  }

  Future<void> _fetchSuggestions(String query) async {
    setState(() => _searchLoading = true);
    try {
      final url = Uri.parse(
        '${AppConfig.nominatimBaseUrl}/search'
        '?q=${Uri.encodeComponent(query)}&format=json&limit=5&addressdetails=1',
      );
      final res = await http
          .get(url, headers: {'User-Agent': AppConfig.nominatimUserAgent});
      final data = jsonDecode(res.body) as List;
      if (!mounted) return;
      setState(() {
        _searchSuggestions = data.map((e) {
          final addr = e['address'] as Map? ?? {};
          final shortName = (addr['city'] ??
              addr['town'] ??
              addr['village'] ??
              addr['county'] ??
              (e['display_name'] as String?)?.split(',').first ??
              '') as String;
          return PlaceSuggestion(
            displayName: e['display_name'] ?? '',
            shortName: shortName,
            lat: double.parse(e['lat']),
            lng: double.parse(e['lon']),
          );
        }).toList();
        _showSuggestions = true;
        _searchLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _searchLoading = false);
    }
  }

  void _selectSuggestion(PlaceSuggestion place) {
    setState(() {
      _searchCtrl.text = place.shortName;
      _pickedPoint = LatLng(place.lat, place.lng);
      _pickedAddress = place.displayName;
      _showSuggestions = false;
      _searchSuggestions = [];
    });
    if (_tab == 1) _mapCtrl.move(_pickedPoint!, 15);
  }

  /// Human-readable coordinate fallback used whenever a real address
  /// cannot be resolved, instead of any generic placeholder text.
  String _coordsString(LatLng point) =>
      '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';

  Future<String> _reverseGeocode(LatLng point) async {
    try {
      final url = Uri.parse(
        '${AppConfig.nominatimBaseUrl}/reverse'
        '?lat=${point.latitude}&lon=${point.longitude}&format=json',
      );
      final res = await http
          .get(url, headers: {'User-Agent': AppConfig.nominatimUserAgent});
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final displayName = data['display_name'] as String?;
      if (displayName != null && displayName.trim().isNotEmpty) {
        return displayName;
      }
      return _coordsString(point);
    } catch (_) {
      return _coordsString(point);
    }
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _showError('Enter name of place first');
      return;
    }
    if (_pickedPoint == null) {
      _showError('Pick a place first');
      return;
    }

    // The saved location's "address" field is the real, actual address
    // that will always be shown to the driver — never the custom label
    // (name), and never left empty/generic; fall back to coordinates.
    final resolvedAddress = _pickedAddress.trim().isNotEmpty
        ? _pickedAddress
        : _coordsString(_pickedPoint!);

    setState(() => _saving = true);

    try {
      final cubit = context.read<SavedLocationsCubit>();
      if (isEditMode) {
        await cubit.update(
          widget.userId,
          SavedLocation(
            id: widget.editLocation!.id,
            name: name,
            lat: _pickedPoint!.latitude,
            lng: _pickedPoint!.longitude,
            address: resolvedAddress,
          ),
        );
      } else {
        await cubit.add(
          widget.userId,
          SavedLocation(
            id: '',
            name: name,
            lat: _pickedPoint!.latitude,
            lng: _pickedPoint!.longitude,
            address: resolvedAddress,
          ),
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditMode
              ? 'Location updated successfully'
              : 'Location saved successfully'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } catch (_) {
      _showError('Failed saving location');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red[400],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mq = MediaQuery.of(context);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
        child: Container(
          height: mq.size.height * .85,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: Colors.white.withOpacity(0.05),
            border: Border(
              top: BorderSide(
                  color: colors.onSurface.withOpacity(0.4), width: 1),
              right: BorderSide(
                  color: colors.onSurface.withOpacity(0.4), width: 1),
              left: BorderSide(
                  color: colors.onSurface.withOpacity(0.4), width: 1),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.onSurface,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEditMode ? 'Edit saved place' : 'Add new saved place',
                style: TextStyle(
                  fontFamily: AppConfig.fontFamily,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              AppTextFormField(
                hintText: 'Name of place',
                controller: _nameCtrl,
                isPassword: false,
                prefixIcon: const Icon(Icons.label, size: 20),
                width: double.infinity,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _TabBtn(
                      label: 'Search by name',
                      selected: _tab == 0,
                      onTap: () => setState(() => _tab = 0),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TabBtn(
                      label: 'Pick on map',
                      selected: _tab == 1,
                      onTap: () => setState(() => _tab = 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _tab == 0 ? _buildSearchTab(colors) : _buildMapTab(),
              ),
              if (_pickedPoint != null) ...[
                const Divider(),
                Row(
                  children: [
                    const Icon(Icons.check_circle),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _pickedAddress.isNotEmpty
                            ? _pickedAddress
                            : _coordsString(_pickedPoint!),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
              AppButton(
                text: _saving
                    ? 'Saving...'
                    : isEditMode
                        ? 'Update place'
                        : 'Save place',
                isLoading: _saving,
                icon: Icon(
                  Icons.save,
                  color: colors.onSurface,
                ),
                onTap: _saving ? null : _save,
              ),
              SizedBox(height: mq.padding.bottom + 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchTab(ColorScheme colors) {
    return Column(
      children: [
        SearchBarWidget(
          controller: _searchCtrl,
          loadingSearch: _searchLoading,
          selectedCity: null,
          hintText: 'Search city...',
          onChanged: _onSearchChanged,
          hintColor: colors.onSurface,
          iconColor: colors.onSurface,
          borderWidth: 2,
          borderColor: colors.onSurface.withOpacity(0.5),
          padding: const EdgeInsets.symmetric(horizontal: 0),
          onPressed: () {
            setState(() {
              _searchCtrl.clear();
              _searchSuggestions = [];
              _showSuggestions = false;
            });
          },
        ),
        const SizedBox(height: 8),
        if (_showSuggestions && _searchSuggestions.isNotEmpty)
          SuggestionsList(
            suggestions: _searchSuggestions,
            onTap: _selectSuggestion,
          ),
        if (!_showSuggestions && _pickedPoint != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _pickedAddress.isNotEmpty
                  ? _pickedAddress
                  : _coordsString(_pickedPoint!),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.onSurface, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildMapTab() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: FlutterMap(
        mapController: _mapCtrl,
        options: MapOptions(
          initialCenter: _pickedPoint ?? _defaultCenter,
          initialZoom: 13,
          onTap: (_, point) async {
            final address = await _reverseGeocode(point);
            setState(() {
              _pickedPoint = point;
              _pickedAddress = address;
            });
          },
        ),
        children: [
          TileLayer(
            urlTemplate: AppConfig.darkTileUrl,
            subdomains: AppConfig.tileSubdomains,
          ),
          if (_pickedPoint != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: _pickedPoint!,
                  child: const Icon(
                    Icons.location_pin,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabBtn(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color:
              selected ? colors.onSurface : colors.background.withOpacity(0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? colors.primary : colors.outline),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? colors.onPrimary : colors.onSurface,
              fontFamily: AppConfig.fontFamily,
            ),
          ),
        ),
      ),
    );
  }
}