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
  // Weekly menu, Monday first.
  static const weekMenu = [
    {
      'Breakfast': 'Tea, Coffee, Kashaya, Hotmilk, Bread, Butter, Jam, Bhatura, Chole Masala, Pudina Bath, Chutney, Oats, Cut Fruits (limited), Boiled Egg (01 nos)',
      'Lunch': 'Pickle, Curd, Folding Chapathi, Steam Rice, Papad, Aloo Capsicum Dry, Bread Pulav, Pumpkin Sambar, Hyd Handi Masala, Badam Puri (01 nos), Ragi Malt',
      'Snacks': 'Tea, Coffee, Masala Puri (limited)',
      'Dinner': 'Pickle, Hot & Sour Soup, Curd, Steam Rice, Palak Chapathi, Udupi Rasam, Tomato Dal, Fried Egg Masala (02 nos), Soya Corn Masala',
    },
    {
      'Breakfast': 'Tea, Coffee, Kashaya, Hotmilk, Bread, Butter, Jam, Rava Idli, Bombay Saagu, Kara Pongal, Chutney, Cornflakes, Cut Fruits (limited), Boiled Egg (01 nos)',
      'Lunch': 'Pickle, Curd, Wheat Chapathi/ Ragi Ball, Steam Rice, Green Salad, Soppu Kalu Palya, Lemon Rice, Upsaaru, Avarebele Masala, Semiya Payasa (limited), Pudina Lime Juice',
      'Snacks': 'Tea, Coffee, Dal Vada (2nos)',
      'Dinner': 'Pickle, Curd, Steam Rice, Masala Chapathi, Pepper Rasam, Plain Dal, Pahadi Chicken Curry (03 Piece), Paneer Lababdar',
    },
    {
      'Breakfast': 'Tea, Coffee, Kashaya, Hotmilk, Bread, Butter, Jam, Semiya Bath, Chutney, Veg Pulav, Raita, Oats, Cut Fruits (limited), Boiled Egg (01 nos)',
      'Lunch': 'Pickle, Curd, Ragi Roti, Steam Rice, Papad, Coconut Chutney, Ghee Rice, Dal Tadka, Bhindi Masala, Sooji Halwa (limited), Buttermilk',
      'Snacks': 'Tea, Coffee, Ragda Chat (limited)',
      'Dinner': 'Pickle, Veg Clear Soup, Curd, Steam Rice, Beetroot Chapathi, Tomato Rasam, Palak Dal, Egg Paddu Curry (02 nos), Rajma Masala',
    },
    {
      'Breakfast': 'Tea, Coffee, Kashaya, Hotmilk, Bread, Butter, Jam, Set Dosa, Mix Veg Kurma, Lemon Rice, Chutney, Cornflakes, Cut Fruits (limited), Boiled Egg (01 nos)',
      'Lunch': 'Pickle, Curd, Methi Poori, Steam Rice, Cucumber Salad, Mix Veg Palya, Coriander Rice, Mangaluru Southekayi Sambar, Mix Kalu Gravy, Godikhadi Payasa (limited), Sweet & Salt Lime Juice',
      'Snacks': 'Tea, Coffee, Pav Bhaji (limited)',
      'Dinner': 'Pickle, Curd, Steam Rice, Wheat Chapathi, Mint Rasam, Dal Adraki, Kundapura Chicken Masala (03 Piece), Mutter Paneer',
    },
    {
      'Breakfast': 'Tea, Coffee, Kashaya, Hotmilk, Bread, Butter, Jam, Gobi Paratha, Curd, Vangi Bath, Chutney, Oats, Cut Fruits (limited), Boiled Egg (01 nos)',
      'Lunch': 'Pickle, Curd, Wheat Chapathi, Steam Rice, Papad, Aloo Methi Dry, Veg Biriyani, Radish Sambar, Mushroom Masala, Jamun (01 nos), Jeera Buttermilk',
      'Snacks': 'Tea, Coffee, Aloo Samosa (01nos)',
      'Dinner': 'Pickle, Tomato Soup, Raita, Steam Rice, Salan, Methi Dal, Egg Dum Biriyani (02 nos), Veg Biriyani',
    },
    {
      'Breakfast': 'Tea, Coffee, Kashaya, Hotmilk, Bread, Butter, Jam, Idli, Curd, Puliyogare, Chutney, Cornflakes, Cut Fruits (limited), Boiled Egg (01 nos)',
      'Lunch': 'Pickle, Curd, Wheat Chapathi/ Ragi Ball, Steam Rice, Katta Mitta Salad, Beetroot Palya, Dal Kichadi, Soppu Sambar, Green Moong Masala, Sabudana Payasa (limited), Shikanji Juice',
      'Snacks': 'Tea, Coffee, Bread Pakoda (01 no)',
      'Dinner': 'Pickle, Raita, Steam Rice, Methi Chapathi, Jeera Rasam, Dal Makhni, Mushroom Kadai Masala',
    },
    {
      'Breakfast': 'Tea, Coffee, Kashaya, Hotmilk, Bread, Butter, Jam, Masala Dosa (03 nos), Sambar, Veg Karabath, Chutney, Oats, Cut Fruits (limited), Boiled Egg (01 nos)',
      'Lunch': 'Pickle, Curd, Jeera Chapathi, Steam Rice, Papad, Raw Banana Channa Palya, Curd Rice, Mix Veg Sambar, Soya Masala, Rava Laddu (01 nos), Buttermilk',
      'Snacks': 'Tea, Coffee, White Sauce Pasta (limited)',
      'Dinner': 'Pickle, Raita, Steam Rice, Salan, Pepper Rasam, Chicken Donne Biriyani (03 Piece), Paneer Tawa Biriyani',
    },
  ];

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
    final day = DateTime.now().weekday - 1;
    final menu = weekMenu[day];
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday',
      'Saturday', 'Sunday'];
    return Scaffold(
      appBar: AppBar(title: Text("SkipOrEat - ${days[day]}")),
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
