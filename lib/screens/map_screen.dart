import 'package:flutter/material.dart';

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  int selectedArea = -1;

  double playerX = 200;
  double playerY = 200;

  // XP and score logic
  int xp = 0;
  Set<int> capturedAreas = {};

  List<Offset> trail = []; // stores movement path for drawing

  // Area definitions: [id, left, top, width, height, title]
  final List<Map<String, dynamic>> areas = [
    {"id": 1, "left": 350.0, "top": 100.0, "width": 180.0, "height": 120.0, "title": "Entry Gate / Ladies Hostel"},
    {"id": 2, "left": 180.0, "top": 140.0, "width": 150.0, "height": 110.0, "title": "Director Bungalow / Quarters"},
    {"id": 3, "left": 300.0, "top": 270.0, "width": 200.0, "height": 160.0, "title": "TS / Library / CSE Dept"},
    {"id": 4, "left": 180.0, "top": 380.0, "width": 180.0, "height": 150.0, "title": "Auditoriums / SAC / LHC"},
    {"id": 5, "left": 450.0, "top": 350.0, "width": 210.0, "height": 180.0, "title": "ECE / Maths / EE / Civil"},
    {"id": 6, "left": 500.0, "top": 500.0, "width": 200.0, "height": 150.0, "title": "NAB / Incubation Centre"},
    {"id": 7, "left": 150.0, "top": 520.0, "width": 200.0, "height": 160.0, "title": "Hostels 1.8k / 1k / IFC A / DASA"},
    {"id": 8, "left": 350.0, "top": 620.0, "width": 220.0, "height": 180.0, "title": "Chemical / MME / VLC / TLC"},
    {"id": 9, "left": 100.0, "top": 680.0, "width": 250.0, "height": 200.0, "title": "Workshop / Stadium / Dispensary"},
    {"id": 10, "left": 400.0, "top": 760.0, "width": 220.0, "height": 200.0, "title": "Old Blocks / Mess Area"},
  ];

  // Check if player is inside an area
  void detectArea() {
    for (var a in areas) {
      double ax = a["left"];
      double ay = a["top"];
      double aw = a["width"];
      double ah = a["height"];
      int id = a["id"];

      if (playerX >= ax && playerX <= ax + aw && playerY >= ay && playerY <= ay + ah) {
        setState(() {
          selectedArea = id;

          // Capture logic — XP reward if new
          if (!capturedAreas.contains(id)) {
            xp += 100; // XP per area
            capturedAreas.add(id);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Area Captured! +100 XP")),
            );
          }
        });
        return;
      }
    }

    setState(() {
      selectedArea = -1;
    });
  }

  // Draw area box
  Widget areaBox(Map<String, dynamic> area) {
    int id = area["id"];
    bool isCaptured = capturedAreas.contains(id);

    return Positioned(
      left: area["left"],
      top: area["top"],
      child: Container(
        width: area["width"],
        height: area["height"],
        decoration: BoxDecoration(
          color: isCaptured
              ? Colors.green.withOpacity(0.45) // captured
              : (selectedArea == id
                  ? Colors.orange.withOpacity(0.45) // currently inside
                  : Colors.blue.withOpacity(0.30)), // normal
          border: Border.all(color: Colors.white, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            area["title"],
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(blurRadius: 4, color: Colors.black87)],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("NITW Territory Map"),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Center(
              child: Text(
                "XP: $xp",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),

      body: InteractiveViewer(
        maxScale: 4.0,
        minScale: 0.8,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                "assets/images/nitw_map.png",
                fit: BoxFit.cover,
              ),
            ),

            // Area Boxes
            for (var area in areas) areaBox(area),

            // Movement Trail
            CustomPaint(
              size: Size.infinite,
              painter: TrailPainter(trail),
            ),

            // Player Marker
            Positioned(
              left: playerX,
              top: playerY,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    playerX += details.delta.dx;
                    playerY += details.delta.dy;

                    // Add to trail
                    trail.add(Offset(playerX + 14, playerY + 14));
                  });

                  detectArea();
                },
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.lightBlue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Painter for walk trail
class TrailPainter extends CustomPainter {
  final List<Offset> points;
  TrailPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final paint = Paint()
      ..color = Colors.yellow.withOpacity(0.8)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    Path path = Path();
    path.moveTo(points.first.dx, points.first.dy);

    for (var p in points) {
      path.lineTo(p.dx, p.dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
