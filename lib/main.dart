import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const SkipOrEat());

class SkipOrEat extends StatelessWidget {
  const SkipOrEat({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SkipOrEat',
        theme: ThemeData(colorSchemeSeed: Colors.green),
        home: const HomePage(),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Change this to your mess menu.
  final menu = const {
    'Breakfast': 'Idli, sambar, chutney',
    'Lunch': 'Rice, dal, vegetable curry',
    'Dinner': 'Chapati, kurma',
  };

  SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) => setState(() => prefs = p));
  }

  String key(String meal, String type) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return '$today-$meal-$type';
  }

  @override
  Widget build(BuildContext context) {
    final p = prefs;
    if (p == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text("SkipOrEat - Today's meals")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: menu.entries.map((meal) {
          final choice = p.getString(key(meal.key, 'choice'));
          final stars = p.getInt(key(meal.key, 'stars')) ?? 0;
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meal.key, style: Theme.of(context).textTheme.titleLarge),
                  Text(meal.value),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Eating', 'Skipping'].map((option) {
                      return ChoiceChip(
                        label: Text(option),
                        selected: choice == option,
                        onSelected: (_) async {
                          await p.setString(key(meal.key, 'choice'), option);
                          setState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  Row(
                    children: List.generate(5, (i) {
                      return IconButton(
                        icon: Icon(i < stars ? Icons.star : Icons.star_border),
                        onPressed: () async {
                          await p.setInt(key(meal.key, 'stars'), i + 1);
                          setState(() {});
                        },
                      );
                    }),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
