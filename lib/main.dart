import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(MaterialApp(debugShowCheckedModeBanner: false, home: DigitalPetApp()));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  //state variables

  String petName = "Your Pet";

  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 80;

  bool gameOver = false;
  bool win = false;

  Timer? hungerTimer;
  Timer? winTimer;

  final TextEditingController nameController = TextEditingController();



  @override
  void initState() {
    super.initState();

    // hunger timer 
    hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      setState(() {
        hungerLevel += 5;
        happinessLevel -= 5;
        _clampStats();
      });
    });

    // Win if happiness > 80 for 3 minutes
    winTimer = Timer.periodic(const Duration(minutes: 3), (_) {
      if (happinessLevel > 80) {
        setState(() {
          win = true;
        });
      }
    });
  }

  @override
  void dispose() {
    hungerTimer?.cancel();
    winTimer?.cancel();
    nameController.dispose();
    super.dispose();
  }


  //play with the pet

  void _playWithPet() {
    if (gameOver) return;

    setState(() {
      happinessLevel += 10;
      hungerLevel += 5;
      energyLevel -= 10;
      _clampStats();
    });
  }

  void _feedPet() {
    if (gameOver) return;

    setState(() {
      hungerLevel -= 15;
      happinessLevel += 5;
      energyLevel += 5;
      _clampStats();
    });
  }


  void _clampStats() {
    happinessLevel = happinessLevel.clamp(0, 100);
    hungerLevel = hungerLevel.clamp(0, 100);
    energyLevel = energyLevel.clamp(0, 100);

    _checkLoss();
  }

  void _checkLoss() {
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      gameOver = true;
    }
  }


  Color _moodColor() {
    if (happinessLevel > 70) return Colors.green;
    if (happinessLevel >= 30) return Colors.yellow; 
    return Colors.red;
  }

  String _moodText() {
    if (happinessLevel > 70) return "Happy";
    if (happinessLevel >= 30) return "Neutral";
    return "Unhappy";
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Digital Pet")),

      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // changing the pet color
              ColorFiltered(
                colorFilter: ColorFilter.mode(_moodColor(), BlendMode.modulate),
                child: Image.asset('assets/cat.png', height: 160),
              ),

              const SizedBox(height: 12),

              // Mood text
              Text(_moodText(), style: const TextStyle(fontSize: 22)),

              const SizedBox(height: 20),

              Text("Name: $petName", style: const TextStyle(fontSize: 20)),
              Text("Happiness: $happinessLevel"),
              Text("Hunger: $hungerLevel"),

              const SizedBox(height: 15),

              // ENERGY BAR
              const Text("Energy"),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: LinearProgressIndicator(value: energyLevel / 100),
              ),

              const SizedBox(height: 25),

              // PLAY BUTTON
              ElevatedButton(
                onPressed: _playWithPet,
                child: const Text("Play with Pet"),
              ),

              const SizedBox(height: 10),

              // FEED BUTTON
              ElevatedButton(
                onPressed: _feedPet,
                child: const Text("Feed Pet"),
              ),

              const SizedBox(height: 25),

              // NAME INPUT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: "Enter Pet Name",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () {
                  setState(() {
                    petName = nameController.text;
                  });
                },
                child: const Text("Set Name"),
              ),

              const SizedBox(height: 30),

              if (gameOver)
                const Text(
                  "Game Over",
                  style: TextStyle(fontSize: 28, color: Colors.red),
                ),

              if (win)
                const Text(
                  "You Win",
                  style: TextStyle(fontSize: 28, color: Colors.green),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
