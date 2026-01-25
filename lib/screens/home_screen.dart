import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  final PlayerState player;
  final XpService xpService;

  const HomeScreen({
    super.key,
    required this.player,
    required this.xpService,
  });

  @override
  Widget build(BuildContext context) {
    final double dailyGoalProgress =
        (player.totalSteps / 6000).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F3EF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _dailyGoalCard(dailyGoalProgress),
              const SizedBox(height: 20),
              _statsAndAvatar(),
              const SizedBox(height: 24),
              _infoCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ================= DRAWER =================
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Colors.blueAccent,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 32),
                ),
                SizedBox(height: 12),
                Text(
                  "Welcome",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                Text(
                  "WalkQuest User",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Home"),
            onTap: () {
              Navigator.pop(context);
            },
          ),

          ListTile(
            leading: const Icon(Icons.map),
            title: const Text("Map"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/map');
            },
          ),

          ListTile(
            leading: const Icon(Icons.flag),
            title: const Text("Missions"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/missions');
            },
          ),

          ListTile(
            leading: const Icon(Icons.emoji_events),
            title: const Text("Rewards"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/rewards');
            },
          ),

          const Spacer(),
          const Divider(),

          // -------- LOGOUT --------
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/',
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  // ================= DAILY GOAL CARD =================
  Widget _dailyGoalCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF7F2),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "DAILY GOAL",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "${(progress * 100).toInt()}%",
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Icon(Icons.menu, size: 28),
        ],
      ),
    );
  }

  // -------------------- STATS + AVATAR --------------------
  Widget _statsAndAvatar() {
    return Expanded(
      child: Row(
        children: [
          _statsColumn(),
          const SizedBox(width: 16),
          _avatarSection(),
        ],
      ),
    );
  }

  Widget _statsColumn() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StatItem(
          icon: Icons.local_fire_department,
          value: "${player.totalSteps ~/ 20}",
          label: "calories",
          color: Colors.orange,
        ),
        const SizedBox(height: 20),
        _StatItem(
          icon: Icons.directions_walk,
          value: "${player.totalSteps}",
          label: "steps",
          color: Colors.deepPurple,
        ),
        const SizedBox(height: 20),
        _StatItem(
          icon: Icons.trending_up,
          value: "Lvl ${xpService.level}",
          label: "level",
          color: Colors.blue,
        ),
      ],
    );
  }

  Widget _avatarSection() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Placeholder avatar
          Container(
            height: 180,
            width: 120,
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(Icons.person,
                size: 120, color: Colors.blueGrey),
          ),
          const SizedBox(height: 16),

          // Progress rings (static)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ring(Colors.orange),
              _ring(Colors.deepPurple),
              _ring(Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ring(Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 18,
      width: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 3),
      ),
    );
  }

  // -------------------- INFO CARD --------------------
  Widget _infoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.deepPurple.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.favorite,
                color: Colors.deepPurple),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("A simple way to stay healthy",
                    style: TextStyle(fontWeight: FontWeight.w600)),
                SizedBox(height: 4),
                Text(
                  "Daily health tip",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          const Icon(Icons.lightbulb_outline, color: Colors.red),
        ],
      ),
    );
  }
}

// -------------------- STAT ITEM WIDGET --------------------
class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label,
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
        // ElevatedButton(
        //   onPressed: () => AuthController().logout(),
        //   child: const Text("Logout"),
        // ),
      ],
    );
  }
}
