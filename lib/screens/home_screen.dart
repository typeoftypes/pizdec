import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      backgroundColor: const Color(0xFF030303),
      body: Container(
        decoration: BoxDecoration(
          gradient: const RadialGradient(
            center: Alignment(0, -0.55),
            radius: 1.15,
            colors: [Color(0xFF3D2E00), Color(0xFF1A1400), Color(0xFF050505)],
          ),
          // subtle gold noise overlay via border glow containers later
        ),
        child: SafeArea(
          child: Column(
            children: [
              // top gold line
              Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    Colors.transparent,
                    AppColors.gold.withOpacity(0.8),
                    AppColors.goldLight,
                    AppColors.gold.withOpacity(0.8),
                    Colors.transparent,
                  ]),
                ),
              ),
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
              _BottomNav(index: _tab, onChanged: (i) => setState(() => _tab = i)),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= HOME =================

class _HomeTab extends StatelessWidget {
  final VoidCallback onOpenSettings;
  const _HomeTab({required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    return Consumer<VpnState>(builder: (context, state, _) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
        child: Column(
          children: [
            Row(
              children: [
                _GoldChip(icon: Icons.diamond, label: 'PREMIUM'),
                const Spacer(),
                IconButton(
                  onPressed: onOpenSettings,
                  icon: const Icon(Icons.settings, color: AppColors.gold),
                ),
              ],
            ),
            const _LogoBlock(),
            const SizedBox(height: 6),
            const _CarsRow(),
            const SizedBox(height: 10),
            _StatusBadge(state: state),
            if (state.isConnected) ...[
              const SizedBox(height: 6),
              Text(
                state.formatDuration(state.sessionDuration),
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
            const SizedBox(height: 12),
            ShaderMask(
              shaderCallback: (b) => goldTextGradient.createShader(b),
              child: Text(
                state.isConnected ? 'Соединение защищено' : 'Подключитесь к VPN',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              state.isConnected
                  ? (state.selectedLocation?.name ?? '')
                  : 'Защита соединения одним нажатием',
              style: TextStyle(color: AppColors.gold.withOpacity(0.75), fontSize: 13),
            ),
            if (state.errorMessage != null && !state.isConnected) ...[
              const SizedBox(height: 6),
              Text(state.errorMessage!,
                  style: const TextStyle(color: AppColors.red, fontSize: 12),
                  textAlign: TextAlign.center),
            ],
            const SizedBox(height: 16),
            _ConnectButton(state: state),
            const SizedBox(height: 16),
            _LocationCard(state: state),
            const SizedBox(height: 10),
            _TrafficCard(state: state),
            const SizedBox(height: 10),
            _AccessKeyCard(state: state),
            const SizedBox(height: 14),
            const _YachtBanner(),
            const SizedBox(height: 8),
            // decorative gold bars
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 18,
                  height: 10,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFF1A8), AppColors.gold, Color(0xFFB8860B)],
                    ),
                    boxShadow: [
                      BoxShadow(color: AppColors.gold.withOpacity(0.4), blurRadius: 6),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _GoldChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _GoldChip({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withOpacity(0.6)),
        gradient: LinearGradient(colors: [
          AppColors.gold.withOpacity(0.25),
          Colors.black.withOpacity(0.4),
        ]),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.gold, size: 14),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
        ],
      ),
    );
  }
}

class _LogoBlock extends StatelessWidget {
  const _LogoBlock();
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
              child: Image.asset('assets/images/lion.png', height: 58,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.pets, color: AppColors.gold, size: 50)),
            ),
            const SizedBox(width: 4),
            Column(
              children: [
                const Icon(Icons.workspace_premium, color: AppColors.gold, size: 34),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.diamondBlue,
                    boxShadow: [BoxShadow(color: AppColors.diamondBlue, blurRadius: 8)],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            Image.asset('assets/images/lion.png', height: 58,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.pets, color: AppColors.gold, size: 50)),
          ],
        ),
        ShaderMask(
          shaderCallback: (b) => goldTextGradient.createShader(b),
          child: const Text('FWL',
              style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 10,
                  color: Colors.white,
                  height: 1)),
        ),
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 130,
          height: 3,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: const LinearGradient(colors: [
              Colors.transparent,
              AppColors.gold,
              AppColors.goldLight,
              AppColors.gold,
              Colors.transparent,
            ]),
          ),
        ),
      ],
    );
  }
}

class _CarsRow extends StatelessWidget {
  const _CarsRow();
  @override
  Widget build(BuildContext context) {
    Widget car(String asset) => Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.gold.withOpacity(0.45)),
              boxShadow: [
                BoxShadow(color: AppColors.gold.withOpacity(0.2), blurRadius: 10),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(asset, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFF1A1A1A),
                          child: const Icon(Icons.directions_car, color: AppColors.gold),
                        )),
              ),
            ),
          ),
        );
    return Row(
      children: [
        car('assets/images/porsche.png'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Container(
            width: 48,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.gold, width: 1.6),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF4A3A00), Color(0xFF1A1200)],
              ),
              boxShadow: [
                BoxShadow(color: AppColors.gold.withOpacity(0.45), blurRadius: 14),
              ],
            ),
            child: const Icon(Icons.diamond, color: AppColors.diamondBlue, size: 26),
          ),
        ),
        car('assets/images/mercedes.png'),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final VpnState state;
  const _StatusBadge({required this.state});
  @override
  Widget build(BuildContext context) {
    final connected = state.isConnected;
    final c = connected ? AppColors.green : AppColors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withOpacity(0.55)),
        color: Colors.black.withOpacity(0.55),
        boxShadow: [
          BoxShadow(color: AppColors.gold.withOpacity(0.15), blurRadius: 10),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c,
              boxShadow: [BoxShadow(color: c, blurRadius: 6)],
            ),
          ),
          const SizedBox(width: 8),
          Text(state.statusText,
              style: const TextStyle(
                  color: AppColors.goldLight, fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _ConnectButton extends StatelessWidget {
  final VpnState state;
  const _ConnectButton({required this.state});
  @override
  Widget build(BuildContext context) {
    final connected = state.isConnected;
    final busy = state.isBusy;
    return GestureDetector(
      onTap: busy ? null : () => state.toggleConnection(),
      child: Container(
        height: 60,
        decoration: goldFrameDecoration(borderRadius: 30),
        child: Container(
          margin: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: connected
                  ? const [Color(0xFF1A3D1A), Color(0xFF0A1A0A)]
                  : const [Color(0xFF2E2A18), Color(0xFF0A0A0A)],
            ),
          ),
          child: Center(
            child: busy
                ? const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.gold))
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.power_settings_new,
                          color: connected ? AppColors.green : AppColors.gold, size: 26),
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
              Text('ЛОКАЦИЯ',
                  style: TextStyle(
                      color: AppColors.gold.withOpacity(0.85),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4)),
              const Spacer(),
              if (state.locationsLoading)
                const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold)),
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
                  Text(loc?.flagEmoji ?? '🌐', style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(loc?.name ?? 'Автоматически',
                            style: const TextStyle(
                                color: AppColors.gold, fontSize: 15, fontWeight: FontWeight.w600)),
                        Text(
                          state.locationsLoaded
                              ? '${state.locations.length - 1} серверов в подписке'
                              : 'Выберем доступный сервер',
                          style: TextStyle(
                              color: AppColors.goldLight.withOpacity(0.7), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.gold.withOpacity(0.7)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.gold.withOpacity(0.7), size: 15),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  state.locationsLoaded
                      ? 'Список локаций загружен'
                      : (state.errorMessage ?? 'Список локаций не загружен'),
                  style: TextStyle(
                      color: AppColors.goldLight.withOpacity(0.75), fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: state.locationsLoading ? null : () => state.refreshLocations(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.gold.withOpacity(0.55)),
                    gradient: LinearGradient(colors: [
                      AppColors.gold.withOpacity(0.2),
                      Colors.transparent,
                    ]),
                  ),
                  child: const Text('Обновить',
                      style: TextStyle(
                          color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w600)),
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
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: const Color(0xFF0E0E0E),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: AppColors.gold.withOpacity(0.55)),
          boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.2), blurRadius: 20)],
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 14),
            const Text('Выбор локации',
                style: TextStyle(
                    color: AppColors.gold, fontSize: 20, fontWeight: FontWeight.bold)),
            Text('${state.locations.length} позиций',
                style: TextStyle(color: AppColors.gold.withOpacity(0.5), fontSize: 12)),
            const SizedBox(height: 8),
            Expanded(
              child: state.locations.isEmpty
                  ? const Center(
                      child: Text('Нет серверов\nДобавьте подписку в Настройках',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.goldLight)))
                  : ListView.builder(
                      itemCount: state.locations.length,
                      itemBuilder: (_, i) {
                        final loc = state.locations[i];
                        final sel = state.selectedLocation?.id == loc.id;
                        return ListTile(
                          leading: Text(loc.flagEmoji, style: const TextStyle(fontSize: 28)),
                          title: Text(loc.name,
                              style: TextStyle(
                                  color: sel ? AppColors.gold : AppColors.goldLight,
                                  fontWeight: sel ? FontWeight.bold : FontWeight.w500)),
                          subtitle: loc.outbound != null
                              ? Text(
                                  '${loc.outbound!.protocol} · ${loc.outbound!.address}',
                                  style: TextStyle(
                                      color: AppColors.gold.withOpacity(0.55), fontSize: 11))
                              : null,
                          trailing: sel
                              ? const Icon(Icons.check_circle, color: AppColors.gold)
                              : (loc.isPremium
                                  ? const Icon(Icons.star, color: AppColors.gold, size: 18)
                                  : null),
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
      ),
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
          _stat(Icons.arrow_downward, 'Получено', state.formatBytes(state.bytesReceived)),
          Container(width: 1.2, height: 36, color: AppColors.gold.withOpacity(0.3)),
          _stat(Icons.arrow_upward, 'Отправлено', state.formatBytes(state.bytesSent)),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String label, String value) => Expanded(
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, color: AppColors.gold, size: 16),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(color: AppColors.goldLight.withOpacity(0.8), fontSize: 12)),
            ]),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      );
}

class _AccessKeyCard extends StatelessWidget {
  final VpnState state;
  const _AccessKeyCard({required this.state});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _dialog(context),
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
                (state.accessKey?.isNotEmpty == true)
                    ? 'Ключ доступа сохранён'
                    : 'Добавить ключ / vless://',
                style: TextStyle(
                    color: AppColors.goldLight.withOpacity(0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w500),
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.gold.withOpacity(0.7)),
          ],
        ),
      ),
    );
  }

  void _dialog(BuildContext context) {
    final c = TextEditingController(text: state.accessKey ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.gold.withOpacity(0.5)),
        ),
        title: const Text('Ключ / ссылка', style: TextStyle(color: AppColors.gold)),
        content: TextField(
          controller: c,
          style: const TextStyle(color: AppColors.goldLight, fontSize: 13),
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'vless://...  trojan://...  или ключ',
            hintStyle: TextStyle(color: AppColors.gold.withOpacity(0.35)),
            enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.gold.withOpacity(0.4))),
            focusedBorder:
                const OutlineInputBorder(borderSide: BorderSide(color: AppColors.gold)),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Отмена', style: TextStyle(color: AppColors.gold.withOpacity(0.7)))),
          TextButton(
            onPressed: () async {
              final t = c.text.trim();
              if (t.isNotEmpty) await state.importShareLink(t);
              if (context.mounted) Navigator.pop(ctx);
            },
            child: const Text('Сохранить', style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
  }
}

class _YachtBanner extends StatelessWidget {
  const _YachtBanner();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withOpacity(0.5)),
        boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.2), blurRadius: 12)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: AspectRatio(
          aspectRatio: 16 / 6,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset('assets/images/yacht.png', fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: Colors.black)),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                  ),
                ),
              ),
              const Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text('FWL Premium Experience',
                      style: TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          letterSpacing: 1.3)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= JOURNAL =================

class _JournalTab extends StatelessWidget {
  const _JournalTab();
  @override
  Widget build(BuildContext context) {
    return Consumer<VpnState>(builder: (context, state, _) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                const Text('Журнал',
                    style: TextStyle(
                        color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.bold)),
                const Spacer(),
                if (state.journal.isNotEmpty)
                  TextButton(
                    onPressed: () => state.clearJournal(),
                    child: Text('Очистить',
                        style: TextStyle(color: AppColors.gold.withOpacity(0.7))),
                  ),
              ],
            ),
          ),
          Expanded(
            child: state.journal.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.article_outlined,
                            color: AppColors.gold.withOpacity(0.4), size: 48),
                        const SizedBox(height: 12),
                        Text('Пока нет сессий',
                            style: TextStyle(color: AppColors.gold.withOpacity(0.6))),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    itemCount: state.journal.length,
                    itemBuilder: (_, i) {
                      final e = state.journal[i];
                      final dur = e.duration;
                      final durStr =
                          '${dur.inMinutes}м ${(dur.inSeconds % 60).toString().padLeft(2, '0')}с';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: darkPanelDecoration(borderRadius: 12),
                        child: Row(
                          children: [
                            Text(e.flag, style: const TextStyle(fontSize: 28)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e.serverName,
                                      style: const TextStyle(
                                          color: AppColors.gold,
                                          fontWeight: FontWeight.w600)),
                                  Text(
                                    '${e.startedAt.day.toString().padLeft(2, '0')}.'
                                    '${e.startedAt.month.toString().padLeft(2, '0')} '
                                    '${e.startedAt.hour.toString().padLeft(2, '0')}:'
                                    '${e.startedAt.minute.toString().padLeft(2, '0')}  ·  $durStr',
                                    style: TextStyle(
                                        color: AppColors.goldLight.withOpacity(0.65),
                                        fontSize: 12),
                                  ),
                                  if (e.bytesIn > 0)
                                    Text(
                                      '↓ ${state.formatBytes(e.bytesIn)}  ↑ ${state.formatBytes(e.bytesOut)}',
                                      style: TextStyle(
                                          color: AppColors.gold.withOpacity(0.55),
                                          fontSize: 11),
                                    ),
                                ],
                              ),
                            ),
                            Icon(
                              e.success ? Icons.check_circle : Icons.error,
                              color: e.success ? AppColors.green : AppColors.red,
                              size: 20,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }
}

// ================= SETTINGS =================

class _SettingsTab extends StatefulWidget {
  const _SettingsTab();
  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  late TextEditingController _subCtrl;
  late TextEditingController _dnsCtrl;

  @override
  void initState() {
    super.initState();
    final s = context.read<VpnState>();
    _subCtrl = TextEditingController(text: s.subscriptionUrl);
    _dnsCtrl = TextEditingController(text: s.dnsServer);
  }

  @override
  void dispose() {
    _subCtrl.dispose();
    _dnsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<VpnState>(builder: (context, state, _) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Настройки',
              style: TextStyle(
                  color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _section('Подписка'),
          _field(
            controller: _subCtrl,
            hint: 'https://.../subscription',
            label: 'URL подписки',
            maxLines: 2,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _goldBtn('Сохранить URL', () async {
                  await state.setSubscriptionUrl(_subCtrl.text);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Подписка сохранена'),
                      backgroundColor: Color(0xFF1A1A00),
                    ));
                  }
                }),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _goldBtn('Загрузить сервера', () => state.refreshLocations()),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            state.locationsLoaded
                ? 'Загружено серверов: ${state.locations.length - 1}'
                : (state.errorMessage ?? 'Сервера не загружены'),
            style: TextStyle(color: AppColors.gold.withOpacity(0.65), fontSize: 12),
          ),
          const SizedBox(height: 20),
          _section('Сеть'),
          _field(controller: _dnsCtrl, hint: '1.1.1.1', label: 'DNS'),
          const SizedBox(height: 8),
          _goldBtn('Сохранить DNS', () => state.setDns(_dnsCtrl.text)),
          const SizedBox(height: 12),
          _switchTile('Kill Switch', 'Блокировать трафик при обрыве VPN', state.killSwitch,
              state.setKillSwitch),
          _switchTile('Автоподключение', 'Подключаться при запуске', state.autoConnect,
              state.setAutoConnect),
          const SizedBox(height: 20),
          _section('Устройство'),
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: darkPanelDecoration(borderRadius: 12),
            child: Row(
              children: [
                const Icon(Icons.phone_android, color: AppColors.gold, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('HWID устройства', style: TextStyle(color: AppColors.goldLight, fontSize: 13)),
                      Text(state.hwid.isEmpty ? 'генерируется…' : state.hwid,
                          style: TextStyle(color: AppColors.gold.withOpacity(0.7), fontSize: 11)),
                      Text('Создаётся один раз и сохраняется',
                          style: TextStyle(color: AppColors.gold.withOpacity(0.45), fontSize: 10)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, color: AppColors.gold, size: 18),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: state.hwid));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('HWID скопирован'),
                      backgroundColor: Color(0xFF1A1A00),
                    ));
                  },
                ),
              ],
            ),
          ),
          _section('О приложении'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: darkPanelDecoration(borderRadius: 12),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('FWL VPN',
                    style: TextStyle(
                        color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 4),
                Text('Версия 1.0.0 · Xray core',
                    style: TextStyle(color: AppColors.goldLight, fontSize: 13)),
                SizedBox(height: 4),
                Text('Luxury edition',
                    style: TextStyle(color: AppColors.gold, fontSize: 12)),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: TextStyle(
                color: AppColors.gold.withOpacity(0.85),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2)),
      );

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required String label,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.goldLight, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.gold.withOpacity(0.7)),
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.gold.withOpacity(0.3)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.gold.withOpacity(0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.gold),
        ),
        filled: true,
        fillColor: Colors.black.withOpacity(0.35),
      ),
    );
  }

  Widget _goldBtn(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gold.withOpacity(0.6)),
          gradient: LinearGradient(colors: [
            AppColors.gold.withOpacity(0.25),
            Colors.black.withOpacity(0.4),
          ]),
        ),
        child: Text(text,
            style: const TextStyle(
                color: AppColors.gold, fontWeight: FontWeight.w600, fontSize: 13)),
      ),
    );
  }

  Widget _switchTile(
      String title, String sub, bool value, Future<void> Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: darkPanelDecoration(borderRadius: 12),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title, style: const TextStyle(color: AppColors.goldLight, fontSize: 15)),
        subtitle: Text(sub,
            style: TextStyle(color: AppColors.gold.withOpacity(0.5), fontSize: 12)),
        value: value,
        activeColor: AppColors.gold,
        onChanged: (v) => onChanged(v),
      ),
    );
  }
}

// ================= BOTTOM NAV =================

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  const _BottomNav({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF080808),
        border: Border(top: BorderSide(color: AppColors.gold.withOpacity(0.4))),
        boxShadow: [
          BoxShadow(color: AppColors.gold.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              _item(0, Icons.home_rounded, 'Главная'),
              _item(1, Icons.article_outlined, 'Журнал'),
              _item(2, Icons.settings_outlined, 'Настройки'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int i, IconData icon, String label) {
    final active = index == i;
    final color = active ? AppColors.gold : AppColors.gold.withOpacity(0.4);
    return Expanded(
      child: InkWell(
        onTap: () => onChanged(i),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24,
                shadows: active
                    ? [Shadow(color: AppColors.gold.withOpacity(0.6), blurRadius: 10)]
                    : null),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}
