import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {

  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 50;

  Timer? hungerTimer;
  Timer? winTimer;
  int happySeconds = 0;

  final TextEditingController _nameController = TextEditingController();
  String selectedActivity = "Run";

  @override
  void initState() {
    super.initState();

    hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      setState(() {
        hungerLevel += 5;
        if (hungerLevel > 100) hungerLevel = 100;
        _checkGameOver();
      });
    });

    winTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (happinessLevel > 80) {
        happySeconds++;
        if (happySeconds >= 180) {
          _showDialog("You Win! 🎉");
          winTimer?.cancel();
        }
      } else {
        happySeconds = 0;
      }
    });
  }

  @override
  void dispose() {
    hungerTimer?.cancel();
    winTimer?.cancel();
    super.dispose();
  }

  void _playWithPet() {
    setState(() {
      happinessLevel += 10;
      energyLevel -= 10;
      hungerLevel += 5;
      _limitValues();
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel -= 10;
      happinessLevel += 5;
      _limitValues();
    });
  }

  void _performActivity() {
    setState(() {
      if (selectedActivity == "Run") {
        happinessLevel += 10;
        energyLevel -= 15;
        hungerLevel += 10;
      } else if (selectedActivity == "Sleep") {
        energyLevel += 20;
        hungerLevel += 5;
      }
      _limitValues();
    });
  }

  void _limitValues() {
    happinessLevel = happinessLevel.clamp(0, 100);
    hungerLevel = hungerLevel.clamp(0, 100);
    energyLevel = energyLevel.clamp(0, 100);
    _checkGameOver();
  }

  void _checkGameOver() {
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _showDialog("Game Over 😢");
    }
  }

  void _showDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("OK"),
          )
        ],
      ),
    );
  }

  Color _moodColor() {
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  String _moodText() {
    if (happinessLevel > 70) {
      return "Happy 😄";
    } else if (happinessLevel >= 30) {
      return "Neutral 🙂";
    } else {
      return "Unhappy 😢";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Digital Pet")),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [

              TextField(
                controller: _nameController,
                decoration: InputDecoration(labelText: "Enter Pet Name"),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    petName = _nameController.text;
                  });
                },
                child: Text("Set Name"),
              ),

              SizedBox(height: 20),

              Text("Name: $petName", style: TextStyle(fontSize: 20)),
              Text("Mood: ${_moodText()}", style: TextStyle(fontSize: 18)),

              SizedBox(height: 20),

              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  _moodColor(),
                  BlendMode.modulate,
                ),
                child: Image.asset('assets/pet_image.png', height: 200),
              ),

              SizedBox(height: 20),

              Text("Happiness: $happinessLevel"),
              Text("Hunger: $hungerLevel"),
              Text("Energy: $energyLevel"),

              SizedBox(height: 10),

              LinearProgressIndicator(
                value: energyLevel / 100,
              ),

              SizedBox(height: 20),

              ElevatedButton(
                onPressed: _playWithPet,
                child: Text("Play"),
              ),

              ElevatedButton(
                onPressed: _feedPet,
                child: Text("Feed"),
              ),

              SizedBox(height: 20),

              DropdownButton<String>(
                value: selectedActivity,
                items: ["Run", "Sleep"]
                    .map((activity) => DropdownMenuItem(
                          value: activity,
                          child: Text(activity),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedActivity = value!;
                  });
                },
              ),

              ElevatedButton(
                onPressed: _performActivity,
                child: Text("Do Activity"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}