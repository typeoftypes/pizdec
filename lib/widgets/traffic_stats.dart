import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/vpn_state.dart';
import '../theme/app_theme.dart';

class TrafficStats extends StatelessWidget {
  const TrafficStats({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VpnState>(
      builder: (context, state, _) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: darkPanelDecoration(borderRadius: 16),
          child: Row(
            children: [
              Expanded(
                child: _StatItem(
                  icon: Icons.arrow_downward,
                  label: 'Получено',
                  value: state.formatBytes(state.bytesReceived),
                  color: AppColors.gold,
                ),
              ),
              Container(
                width: 1.5,
                height: 40,
                color: AppColors.gold.withOpacity(0.3),
              ),
              Expanded(
                child: _StatItem(
                  icon: Icons.arrow_upward,
                  label: 'Отправлено',
                  value: state.formatBytes(state.bytesSent),
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: AppColors.goldLight.withOpacity(0.8),
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.gold,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
