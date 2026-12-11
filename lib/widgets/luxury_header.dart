import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LuxuryHeader extends StatelessWidget {
  const LuxuryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Crown + FWL
        Stack(
          alignment: Alignment.center,
          children: [
            // Glow background
            Container(
              height: 120,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    AppColors.gold.withOpacity(0.25),
                    Colors.transparent,
                  ],
                  radius: 0.8,
                ),
              ),
            ),
            Column(
              children: [
                // Crown icon row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLion(true),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.workspace_premium,
                      color: AppColors.gold,
                      size: 36,
                      shadows: [
                        Shadow(color: AppColors.gold, blurRadius: 12),
                      ],
                    ),
                    const SizedBox(width: 8),
                    _buildLion(false),
                  ],
                ),
                const SizedBox(height: 4),
                // FWL logo text
                ShaderMask(
                  shaderCallback: (bounds) => goldTextGradient.createShader(bounds),
                  child: const Text(
                    'FWL',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 8,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                ),
                // Decorative line under logo
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 140,
                  height: 3,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: const LinearGradient(
                      colors: [
                        Colors.transparent,
                        AppColors.gold,
                        AppColors.goldLight,
                        AppColors.gold,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Status badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.gold.withOpacity(0.6), width: 1.2),
            color: Colors.black.withOpacity(0.6),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withOpacity(0.2),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.red,
                  boxShadow: [
                    BoxShadow(color: AppColors.red, blurRadius: 6),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'VPN выключен',
                style: TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLion(bool left) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..scale(left ? -1.0 : 1.0, 1.0),
      child: const Icon(
        Icons.pets, // placeholder for lion — replace with custom asset
        color: AppColors.gold,
        size: 32,
        shadows: [
          Shadow(color: AppColors.gold, blurRadius: 10),
        ],
      ),
    );
  }
}
