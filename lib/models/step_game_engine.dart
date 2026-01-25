class StepGameEngine {
  int steps = 0;
  double distanceKm = 0.0;
  double calories = 0.0;
  int xp = 0;
  int level = 1;

  int missionTargetSteps = 500;
  bool missionCompleted = false;
  int missionRewardXP = 50;

  void addSteps(int count) {
    steps += count;

    updateDistance();
    updateCalories();
    updateXP();
    updateLevel();
    checkMission();
  }

  void updateDistance() {
    distanceKm = steps * 0.0008;
  }

  void updateCalories() {
    calories = steps * 0.04;
  }

  void updateXP() {
    xp = steps ~/ 20; // integer division
  }

  void rewardXP(int amount) {
    xp += amount;
  }

  void updateLevel() {
    level = (xp ~/ 100) + 1;
  }

  void checkMission() {
    if (!missionCompleted && steps >= missionTargetSteps) {
      missionCompleted = true;
      rewardXP(missionRewardXP);
    }
  }
}
