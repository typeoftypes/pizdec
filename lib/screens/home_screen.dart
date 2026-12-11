import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/vpn_state.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.4),
            radius: 1.2,
            colors: [
              Color(0xFF2A1F00),
              Color(0xFF120E00),
              Color(0xFF050505),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: IndexedStack(
                  index: _tab,
                  children: [
                    _HomeTab(onOpenSettings: () => setState(() => _tab = 2)),
                    const _JournalTab(),
                    const _SettingsTab(),
                  ],
                ),
              ),
              _BottomNav(
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===================== HOME TAB =====================

class _HomeTab extends StatelessWidget {
  final VoidCallback onOpenSettings;
  const _HomeTab({required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    return Consumer<VpnState>(
      builder: (context, state, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              // Top bar
              Row(
                children: [
                  const Spacer(),
                  IconButton(
                    onPressed: onOpenSettings,
                    icon: const Icon(Icons.settings, color: AppColors.gold, size: 26),
                  ),
                ],
              ),

              // Logo block: lions + crown + FWL
              _LogoBlock(),
              const SizedBox(height: 8),

              // Cars row
              _CarsRow(),
              const SizedBox(height: 10),

              // Status badge
              _StatusBadge(status: state.statusText, connected: state.isConnected),
              const SizedBox(height: 14),

              // Title
              ShaderMask(
                shaderCallback: (b) => goldTextGradient.createShader(b),
                child: const Text(
                  'Подключитесь к VPN',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Защита соединения одним нажатием',
                style: TextStyle(
                  color: AppColors.gold.withOpacity(0.75),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 18),

              // Connect button
              _ConnectButton(
                connected: state.isConnected,
                busy: state.isBusy,
                onTap: () => state.toggleConnection(),
              ),
              const SizedBox(height: 18),

              // Location card
              _LocationCard(state: state),
              const SizedBox(height: 12),

              // Traffic
              _TrafficCard(state: state),
              const SizedBox(height: 12),

              // Access key
              _AccessKeyCard(
                keyLabel: state.accessKey ?? '—',
                onTap: () => _showKeyDialog(context, state),
              ),
              const SizedBox(height: 16),

              // Yacht footer
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 6,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/yacht.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFF111111),
                          child: const Icon(Icons.directions_boat,
                              color: AppColors.gold, size: 40),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: AppColors.gold.withOpacity(0.45)),
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.15),
                              Colors.black.withOpacity(0.55),
                            ],
                          ),
                        ),
                      ),
                      const Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            'FWL Premium Experience',
                            style: TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showKeyDialog(BuildContext context, VpnState state) {
    final controller = TextEditingController(text: state.accessKey ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.gold.withOpacity(0.5)),
        ),
        title: const Text('Ключ / ссылка',
            style: TextStyle(color: AppColors.gold)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: AppColors.goldLight),
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'vless://... или ключ',
            hintStyle: TextStyle(color: AppColors.gold.withOpacity(0.4)),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.gold.withOpacity(0.4)),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.gold),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Отмена',
                style: TextStyle(color: AppColors.gold.withOpacity(0.7))),
          ),
          TextButton(
            onPressed: () async {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              final ok = await state.importShareLink(text);
              if (!ok) {
                // still save as key label
                state.accessKey = text.length > 40
                    ? '${text.substring(0, 37)}...'
                    : text;
                state.notifyListeners();
              }
              if (context.mounted) Navigator.pop(ctx);
            },
            child: const Text('Сохранить',
                style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
  }
}

class _LogoBlock extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()..scale(-1.0, 1.0),
              child: Image.asset(
                'assets/images/lion.png',
                height: 56,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.pets, color: AppColors.gold, size: 48),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.workspace_premium,
                color: AppColors.gold, size: 36),
            const SizedBox(width: 6),
            Image.asset(
              'assets/images/lion.png',
              height: 56,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.pets, color: AppColors.gold, size: 48),
            ),
          ],
        ),
        ShaderMask(
          shaderCallback: (b) => goldTextGradient.createShader(b),
          child: const Text(
            'FWL',
            style: TextStyle(
              fontSize: 46,
              fontWeight: FontWeight.w900,
              letterSpacing: 8,
              color: Colors.white,
              height: 1.05,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 120,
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
    );
  }
}

class _CarsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.asset(
                'assets/images/porsche.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF1A1A1A),
                  child: const Icon(Icons.directions_car,
                      color: AppColors.gold),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // center diamond shield
        Container(
          width: 52,
          height: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.gold, width: 1.5),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3A2F00), Color(0xFF1A1500)],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withOpacity(0.35),
                blurRadius: 12,
              ),
            ],
          ),
          child: const Icon(Icons.diamond, color: AppColors.diamondBlue, size: 28),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.asset(
                'assets/images/mercedes.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF1A1A1A),
                  child: const Icon(Icons.directions_car,
                      color: AppColors.gold),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final bool connected;
  const _StatusBadge({required this.status, required this.connected});

  @override
  Widget build(BuildContext context) {
    final color = connected ? AppColors.green : AppColors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withOpacity(0.55)),
        color: Colors.black.withOpacity(0.55),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [BoxShadow(color: color, blurRadius: 6)],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            status,
            style: const TextStyle(
              color: AppColors.goldLight,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConnectButton extends StatelessWidget {
  final bool connected;
  final bool busy;
  final VoidCallback onTap;
  const _ConnectButton({
    required this.connected,
    required this.busy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: busy ? null : onTap,
      child: Container(
        height: 58,
        decoration: goldFrameDecoration(borderRadius: 28),
        child: Container(
          margin: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: connected
                  ? const [Color(0xFF1A3A1A), Color(0xFF0A1A0A)]
                  : const [Color(0xFF2A2A2A), Color(0xFF0A0A0A)],
            ),
          ),
          child: Center(
            child: busy
                ? const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.gold,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.power_settings_new,
                        color: connected ? AppColors.green : AppColors.gold,
                        size: 26,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        connected ? 'Отключиться' : 'Подключиться',
                        style: TextStyle(
                          color: connected ? AppColors.green : AppColors.gold,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  final VpnState state;
  const _LocationCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final loc = state.selectedLocation;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: darkPanelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.gold, size: 16),
              const SizedBox(width: 4),
              Text(
                'ЛОКАЦИЯ',
                style: TextStyle(
                  color: AppColors.gold.withOpacity(0.8),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => _openPicker(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold.withOpacity(0.4)),
                color: Colors.black.withOpacity(0.35),
              ),
              child: Row(
                children: [
                  Text(loc?.flagEmoji ?? '🌐',
                      style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc?.name ?? 'Автоматически',
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
                  Icon(Icons.chevron_right,
                      color: AppColors.gold.withOpacity(0.7)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.info_outline,
                  color: AppColors.gold.withOpacity(0.7), size: 15),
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.gold.withOpacity(0.55)),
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
  }

  void _openPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: BoxDecoration(
            color: const Color(0xFF121212),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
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
              const SizedBox(height: 14),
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
                    final selected = state.selectedLocation?.id == loc.id;
                    return ListTile(
                      leading: Text(loc.flagEmoji,
                          style: const TextStyle(fontSize: 28)),
                      title: Text(
                        loc.name,
                        style: TextStyle(
                          color: selected
                              ? AppColors.gold
                              : AppColors.goldLight,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.w500,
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
                      trailing: selected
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

class _TrafficCard extends StatelessWidget {
  final VpnState state;
  const _TrafficCard({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: darkPanelDecoration(borderRadius: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.arrow_downward,
                        color: AppColors.gold, size: 16),
                    const SizedBox(width: 4),
                    Text('Получено',
                        style: TextStyle(
                            color: AppColors.goldLight.withOpacity(0.8),
                            fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  state.formatBytes(state.bytesReceived),
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
              width: 1.2, height: 36, color: AppColors.gold.withOpacity(0.3)),
          Expanded(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.arrow_upward,
                        color: AppColors.gold, size: 16),
                    const SizedBox(width: 4),
                    Text('Отправлено',
                        style: TextStyle(
                            color: AppColors.goldLight.withOpacity(0.8),
                            fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  state.formatBytes(state.bytesSent),
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccessKeyCard extends StatelessWidget {
  final String keyLabel;
  final VoidCallback onTap;
  const _AccessKeyCard({required this.keyLabel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: darkPanelDecoration(borderRadius: 14),
        child: Row(
          children: [
            const Icon(Icons.key, color: AppColors.gold, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                keyLabel.isEmpty ? 'Ключ доступа' : 'Ключ доступа сохранён',
                style: TextStyle(
                  color: AppColors.goldLight.withOpacity(0.9),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.gold.withOpacity(0.7)),
          ],
        ),
      ),
    );
  }
}

// ===================== JOURNAL =====================

class _JournalTab extends StatelessWidget {
  const _JournalTab();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Журнал подключений\n(пока пусто)',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.gold, fontSize: 16),
      ),
    );
  }
}

// ===================== SETTINGS =====================

class _SettingsTab extends StatelessWidget {
  const _SettingsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Настройки',
            style: TextStyle(
                color: AppColors.gold,
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _settingsTile(Icons.security, 'Протокол', 'Xray / VLESS'),
        _settingsTile(Icons.shield, 'Kill Switch', 'Выкл'),
        _settingsTile(Icons.dns, 'DNS', '1.1.1.1'),
        _settingsTile(Icons.info_outline, 'О приложении', 'FWL VPN 1.0.0'),
      ],
    );
  }

  Widget _settingsTile(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: darkPanelDecoration(borderRadius: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.gold, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title,
                style: const TextStyle(color: AppColors.goldLight, fontSize: 15)),
          ),
          Text(value,
              style: TextStyle(
                  color: AppColors.gold.withOpacity(0.7), fontSize: 13)),
        ],
      ),
    );
  }
}

// ===================== BOTTOM NAV =====================

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  const _BottomNav({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        border: Border(
          top: BorderSide(color: AppColors.gold.withOpacity(0.35)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              _navItem(0, Icons.home_rounded, 'Главная'),
              _navItem(1, Icons.article_outlined, 'Журнал'),
              _navItem(2, Icons.settings_outlined, 'Настройки'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int i, IconData icon, String label) {
    final active = index == i;
    final color = active ? AppColors.gold : AppColors.gold.withOpacity(0.4);
    return Expanded(
      child: InkWell(
        onTap: () => onChanged(i),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight:
                        active ? FontWeight.w600 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}
