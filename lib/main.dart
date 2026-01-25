import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:walkquest1/services/user_service.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Screens
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/mission_screen.dart';
import 'screens/rewards_screen.dart';

// Models & Services
import 'models/mission.dart';
import 'models/player_state.dart';
import 'services/step_service.dart';
import 'services/xp_service.dart';
import 'services/user_service.dart';
import 'utils/mock_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const WalkQuestApp());
}

class WalkQuestApp extends StatelessWidget {
  const WalkQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = AuthController();

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // Logged in
          if (snapshot.hasData) {
            final user = snapshot.data!;
            UserService().createUser(user.uid, user.email ?? "");
            return const MainScaffold();
          }

          // Logged out
          return const LoginScreen();
        },
      ),
    );
  }
}

// ======================= MAIN GAME SHELL =======================

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // MissionService().expireOldMissionsAndGenerateNew();
  }

  // -------- GAMEPLAY STATE (SINGLE SOURCE OF TRUTH) --------
  late final StepService stepService;
  late final XpService xpService;
  late final PlayerState player;
  late final List<Mission> missions;

  @override
  void initState() {
    super.initState();

    stepService = StepService();
    xpService = XpService();
    player = PlayerState();
    missions = mockMissions;

    // Listen to live step updates
    stepService.stepStream.listen((deltaSteps) {
      _onStepsUpdated(deltaSteps);
    });
  }

  // ---------------- GAMEPLAY LOOP ----------------
  void _onStepsUpdated(int deltaSteps) {
    setState(() {
      // 1. Update total steps
      player.totalSteps += deltaSteps;

      // 2. Gain XP from walking
      xpService.addXp(deltaSteps);

      // 3. Check missions
      for (final mission in missions) {
        if (!mission.isCompleted &&
            player.totalSteps >= mission.requiredSteps) {
          mission.isCompleted = true;
          xpService.addXp(mission.xp);
        }
      }
    });
  }

  // ---------------- NAVIGATION ----------------
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(
        player: player,
        xpService: xpService,
      ),
      MapScreen(
        player: player,
      ),
      MissionScreen(
        missions: missions,
      ),
      const RewardsScreen(),
    ];

    return Scaffold(
      body: screens[_selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: "Map",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flag),
            label: "Missions",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.stars),
            label: "Rewards",
          ),
        ],
      ),
    );
  }
}
