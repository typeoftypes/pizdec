import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/vpn_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gold_button.dart';
import '../widgets/luxury_header.dart';
import '../widgets/location_selector.dart';
import '../widgets/traffic_stats.dart';
import '../widgets/bottom_nav.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A1200),
              Color(0xFF0A0A0A),
              Color(0xFF000000),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar with settings
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 40),
                    // Battery / time mock is system, skip
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.settings,
                        color: AppColors.gold,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const LuxuryHeader(),
                      const SizedBox(height: 24),

                      // Main title
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            goldTextGradient.createShader(bounds),
                        child: const Text(
                          'Подключитесь к VPN',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Защита соединения одним нажатием',
                        style: TextStyle(
                          color: AppColors.gold.withOpacity(0.75),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Connect button
                      Consumer<VpnState>(
                        builder: (context, state, _) {
                          return GoldButton(
                            text: state.isConnected
                                ? 'Отключиться'
                                : 'Подключиться',
                            icon: state.isConnected
                                ? Icons.power_settings_new
                                : Icons.power_settings_new,
                            isLoading: state.isBusy,
                            onPressed: () => state.toggleConnection(),
                            height: 62,
                            fontSize: 22,
                          );
                        },
                      ),
                      const SizedBox(height: 28),

                      // Location selector
                      const LocationSelector(),
                      const SizedBox(height: 18),

                      // Traffic stats
                      const TrafficStats(),
                      const SizedBox(height: 18),

                      // Access key row
                      _buildAccessKeyRow(context),
                      const SizedBox(height: 24),

                      // Bottom decorative yacht / luxury hint
                      _buildLuxuryFooter(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Bottom navigation
              const BottomNavBar(currentIndex: 0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccessKeyRow(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: darkPanelDecoration(borderRadius: 16),
      child: Row(
        children: [
          const Icon(Icons.key, color: AppColors.gold, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Ключ доступа сохранён',
              style: TextStyle(
                color: AppColors.goldLight.withOpacity(0.9),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: AppColors.gold.withOpacity(0.7),
          ),
        ],
      ),
    );
  }

  Widget _buildLuxuryFooter() {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withOpacity(0.4)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.gold.withOpacity(0.08),
            Colors.black.withOpacity(0.4),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Decorative elements
          Positioned(
            left: 16,
            bottom: 12,
            child: Icon(
              Icons.directions_boat_filled,
              color: AppColors.gold.withOpacity(0.7),
              size: 36,
            ),
          ),
          Positioned(
            right: 20,
            top: 14,
            child: Icon(
              Icons.diamond,
              color: AppColors.diamondBlue.withOpacity(0.8),
              size: 22,
            ),
          ),
          Positioned(
            right: 50,
            bottom: 18,
            child: Icon(
              Icons.workspace_premium,
              color: AppColors.gold.withOpacity(0.5),
              size: 28,
            ),
          ),
          const Center(
            child: Text(
              'FWL Premium Experience',
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
