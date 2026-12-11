import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/vpn_state.dart';
import '../theme/app_theme.dart';
import '../widgets/location_selector.dart';

/// Home screen that matches the luxury screenshot 1:1.
/// The screenshot itself is the full background; interactive zones sit on top.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ===== FULL SCREENSHOT BACKGROUND =====
          Positioned.fill(
            child: Image.asset(
              'assets/images/home_bg.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.black,
                child: const Center(
                  child: Text(
                    'assets/images/home_bg.jpg missing',
                    style: TextStyle(color: AppColors.gold),
                  ),
                ),
              ),
            ),
          ),

          // Soft vignette so system bars don't clash
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: topPad + 8,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.55),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ===== INTERACTIVE OVERLAYS (transparent hit areas) =====
          // Layout is approximate % of screen based on the screenshot proportions.
          // Phone screenshot is ~9:19.5; we map zones by fraction of height.

          // Settings gear (top-right)
          Positioned(
            top: topPad + size.height * 0.02,
            right: size.width * 0.04,
            child: _HitTarget(
              width: 44,
              height: 44,
              onTap: () {
                // open settings later
              },
            ),
          ),

          // Main CONNECT button zone
          Positioned(
            top: size.height * 0.42,
            left: size.width * 0.12,
            right: size.width * 0.12,
            child: Consumer<VpnState>(
              builder: (context, state, _) {
                return _HitTarget(
                  height: size.height * 0.065,
                  onTap: state.isBusy ? null : () => state.toggleConnection(),
                  child: state.isBusy
                      ? const Center(
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.gold,
                            ),
                          ),
                        )
                      : null,
                );
              },
            ),
          ),

          // Location row (opens picker)
          Positioned(
            top: size.height * 0.52,
            left: size.width * 0.08,
            right: size.width * 0.08,
            child: _HitTarget(
              height: size.height * 0.07,
              onTap: () => _openLocations(context),
            ),
          ),

          // Refresh locations button
          Positioned(
            top: size.height * 0.595,
            right: size.width * 0.08,
            child: Consumer<VpnState>(
              builder: (context, state, _) {
                return _HitTarget(
                  width: size.width * 0.28,
                  height: size.height * 0.04,
                  onTap: () => state.refreshLocations(),
                );
              },
            ),
          ),

          // Access key row
          Positioned(
            top: size.height * 0.72,
            left: size.width * 0.08,
            right: size.width * 0.08,
            child: _HitTarget(
              height: size.height * 0.05,
              onTap: () {
                // key / import screen later
              },
            ),
          ),

          // Bottom nav: Главная | Журнал | Настройки
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPad + size.height * 0.01,
            height: size.height * 0.07,
            child: Row(
              children: [
                Expanded(
                  child: _HitTarget(
                    onTap: () {}, // already home
                  ),
                ),
                Expanded(
                  child: _HitTarget(
                    onTap: () {
                      // journal
                    },
                  ),
                ),
                Expanded(
                  child: _HitTarget(
                    onTap: () {
                      // settings
                    },
                  ),
                ),
              ],
            ),
          ),

          // Live status text overlay near the badge area (optional, keeps screenshot text)
          // We leave the screenshot text as-is for pixel-perfect look.
        ],
      ),
    );
  }

  void _openLocations(BuildContext context) {
    final state = context.read<VpnState>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: BoxDecoration(
            color: const Color(0xFF0D0D0D),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.gold.withOpacity(0.55)),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withOpacity(0.2),
                blurRadius: 24,
              ),
            ],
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
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: state.locations.length,
                  itemBuilder: (context, index) {
                    final loc = state.locations[index];
                    final isSelected = state.selectedLocation?.id == loc.id;
                    return ListTile(
                      leading: Text(loc.flagEmoji,
                          style: const TextStyle(fontSize: 28)),
                      title: Text(
                        loc.name,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.gold
                              : AppColors.goldLight,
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
                          ? const Icon(Icons.check_circle,
                              color: AppColors.gold)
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

/// Invisible (or semi-visible debug) tappable zone over the artwork.
class _HitTarget extends StatelessWidget {
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final Widget? child;

  /// Set true temporarily to see hit boxes while tuning positions.
  static const bool debugHitBoxes = false;

  const _HitTarget({
    this.width,
    this.height,
    this.onTap,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: debugHitBoxes
          ? Colors.red.withOpacity(0.25)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.gold.withOpacity(0.15),
        highlightColor: AppColors.gold.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: width,
          height: height,
          child: child,
        ),
      ),
    );
  }
}
