import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class StepService {
  static final StepService _instance = StepService._internal();
  factory StepService() => _instance;
  StepService._internal();

  StreamController<int> _stepController = StreamController<int>.broadcast();
  Stream<int> get stepStream => _stepController.stream;

  int _lastStepCount = 0;

  Future<void> init() async {
    await _requestPermissions();

    Pedometer.stepCountStream.listen(
      _onStepCount,
      onError: _onError,
    );
  }

  void _onStepCount(StepCount event) {
    if (_lastStepCount == 0) {
      _lastStepCount = event.steps;
      return;
    }

    int delta = event.steps - _lastStepCount;
    _lastStepCount = event.steps;

    if (delta > 0) {
      _stepController.add(delta);
    }
  }

  void _onError(error) {
    print("Step counter error: $error");
  }

  Future<void> _requestPermissions() async {
    await Permission.activityRecognition.request();
  }
}
