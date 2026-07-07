import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../../../map/presentation/pages/map_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  static const String id = 'history_page';

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _selectedFilter = 'Ride';
  final List _trips = [];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.surface.withOpacity(0.7),
                colors.background,
                colors.surface.withOpacity(0.7),
                colors.background,
              ],
            ),
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: GlassContainer(
                  height: 250,
                  bottom: BorderSide(
                      color: colors.onSurface.withOpacity(0.4), width: 1.5),
                  right: BorderSide(
                      color: colors.onSurface.withOpacity(0.4), width: 1.5),
                  left: BorderSide(
                      color: colors.onSurface.withOpacity(0.4), width: 1.5),
                  child: SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back_ios_new,
                              size: 35, color: colors.onSurface),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Text(
                            'Trip History',
                            style: TextStyle(
                              fontSize: 35,
                              fontFamily: AppConfig.fontFamily,
                              color: colors.onSurface,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const SizedBox(width: 7),
                            _FilterButton(
                              text: 'Ride',
                              isSelected: _selectedFilter == 'Ride',
                              onTap: () =>
                                  setState(() => _selectedFilter = 'Ride'),
                            ),
                            _FilterButton(
                              text: 'City to City',
                              isSelected: _selectedFilter == 'City to City',
                              onTap: () => setState(
                                  () => _selectedFilter = 'City to City'),
                            ),
                            _FilterButton(
                              text: 'Delivery',
                              isSelected: _selectedFilter == 'Delivery',
                              onTap: () => setState(
                                  () => _selectedFilter = 'Delivery'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: GlassContainer(
                  height: 490,
                  border: Border.all(
                      color: colors.onSurface.withOpacity(0.4), width: 1.5),
                  child: _trips.isEmpty
                      ? _buildEmptyState(colors)
                      : _buildTripList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(ColorScheme colors) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 250,
            child: Image.asset(AppConfig.logoPath2),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: Text(
              "You didn't make trips yet",
              style: TextStyle(
                color: colors.onSurface,
                fontFamily: AppConfig.fontFamily,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: SizedBox(
              width: 390,
              child: AppButton(
                text: 'Get Started',
                icon: Icon(Icons.arrow_forward_rounded,
                    size: 35, color: colors.onSurface),
                onTap: () =>
                    Navigator.pushReplacementNamed(context, MapPage.id),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _trips.length,
      itemBuilder: (context, index) {
        final trip = _trips[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(title: Text(trip.toString())),
        );
      },
    );
  }
}

class _FilterButton extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterButton({
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary : colors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : colors.onSurface,
            fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}