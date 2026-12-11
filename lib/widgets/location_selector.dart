import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/vpn_state.dart';
import '../theme/app_theme.dart';

class LocationSelector extends StatelessWidget {
  const LocationSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VpnState>(
      builder: (context, state, _) {
        final loc = state.selectedLocation;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: darkPanelDecoration(borderRadius: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, color: AppColors.gold, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'ЛОКАЦИЯ',
                    style: TextStyle(
                      color: AppColors.gold.withOpacity(0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => _showLocationPicker(context, state),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.gold.withOpacity(0.45)),
                    color: Colors.black.withOpacity(0.35),
                  ),
                  child: Row(
                    children: [
                      Text(
                        loc?.flagEmoji ?? '🌐',
                        style: const TextStyle(fontSize: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc?.name ?? 'Автоматически',
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              loc?.id == 'auto'
                                  ? 'Выберем доступный сервер'
                                  : 'Пинг: ${loc?.ping ?? 0} мс',
                              style: TextStyle(
                                color: AppColors.goldLight.withOpacity(0.7),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: AppColors.gold.withOpacity(0.7),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Warning + Refresh
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.gold.withOpacity(0.7),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      state.locationsLoaded
                          ? 'Список локаций загружен'
                          : 'Список локаций не загружен',
                      style: TextStyle(
                        color: AppColors.goldLight.withOpacity(0.75),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => state.refreshLocations(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.gold.withOpacity(0.6)),
                        color: AppColors.gold.withOpacity(0.1),
                      ),
                      child: const Text(
                        'Обновить',
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLocationPicker(BuildContext context, VpnState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: BoxDecoration(
            color: const Color(0xFF121212),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.gold.withOpacity(0.5)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Выбор локации',
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: state.locations.length,
                  itemBuilder: (context, index) {
                    final loc = state.locations[index];
                    final isSelected = state.selectedLocation?.id == loc.id;
                    return ListTile(
                      leading: Text(loc.flagEmoji, style: const TextStyle(fontSize: 28)),
                      title: Text(
                        loc.name,
                        style: TextStyle(
                          color: isSelected ? AppColors.gold : AppColors.goldLight,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      subtitle: loc.id != 'auto'
                          ? Text(
                              '${loc.ping} мс${loc.isPremium ? '  •  Premium' : ''}',
                              style: TextStyle(
                                color: AppColors.gold.withOpacity(0.6),
                                fontSize: 12,
                              ),
                            )
                          : null,
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: AppColors.gold)
                          : null,
                      onTap: () {
                        state.selectLocation(loc);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
