import 'package:flutter/material.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F3EF),
      appBar: AppBar(
        title: const Text("Rewards"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _rewardSummary(),
            const SizedBox(height: 24),
            const Text(
              "Badges",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _badgeGrid(),
          ],
        ),
      ),
    );
  }

  // ---------------- Reward Summary ----------------
  Widget _rewardSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          _Stat(icon: Icons.star, value: "1240", label: "XP"),
          _Stat(icon: Icons.monetization_on, value: "320", label: "Coins"),
          _Stat(icon: Icons.emoji_events, value: "6", label: "Badges"),
        ],
      ),
    );
  }

  // ---------------- Badge Grid ----------------
  Widget _badgeGrid() {
    return Expanded(
      child: GridView.count(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: const [
          _Badge(title: "Starter", unlocked: true),
          _Badge(title: "1 KM Walk", unlocked: true),
          _Badge(title: "Early Bird", unlocked: true),
          _Badge(title: "5 KM Walk", unlocked: false),
          _Badge(title: "10 KM Walk", unlocked: false),
          _Badge(title: "Campus King", unlocked: false),
        ],
      ),
    );
  }
}

// ---------------- Stat Widget ----------------
class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 30, color: Colors.deepPurple),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }
}

// ---------------- Badge Widget ----------------
class _Badge extends StatelessWidget {
  final String title;
  final bool unlocked;

  const _Badge({
    required this.title,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: unlocked
            ? Colors.deepPurple.shade100
            : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            unlocked ? Icons.emoji_events : Icons.lock,
            size: 36,
            color: unlocked ? Colors.deepPurple : Colors.grey,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: unlocked ? Colors.black : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
//done
