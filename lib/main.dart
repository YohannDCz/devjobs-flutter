import 'package:devjobs/views/input/input.dart';
import 'package:flutter/material.dart';
import 'package:devjobs/views/appbar/app_bar.dart';
import 'package:devjobs/views/cards/cards.dart';
import './model/json_model.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Devjobs',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xff5964E0), brightness: Brightness.light),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
  });

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Business> initialList = [];
  List<Business> currentList = [];

  // Guards against the FutureBuilder re-seeding currentList from
  // initialList on every rebuild (e.g. every keystroke in search, which
  // calls setState and re-runs build/FutureBuilder with an already-resolved
  // future) — without this, typed search results were wiped out immediately
  // after being computed.
  bool _dataLoaded = false;

  Future<List<Business>>? futureData;

  @override
  void initState() {
    super.initState();
    futureData = fetchData();
  }

  void search(String query) {
    if (query.isEmpty) {
      setState(() {
        currentList = [...initialList];
      });
      return;
    }

    final matches = initialList.where((business) => business.company.toLowerCase().contains(query.toLowerCase())).toList();

    setState(() {
      currentList = matches;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: FutureBuilder<List<Business>>(
        future: futureData,
        builder: (BuildContext context, AsyncSnapshot<List<Business>> snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            // Seed the lists only once, the first time data arrives.
            // Re-assigning on every rebuild would clobber search results.
            if (!_dataLoaded) {
              initialList = snapshot.data!;
              currentList = [...initialList];
              _dataLoaded = true;
            }

            return ListView(children: [
              const appBar(),
              Input(search: search),
              Cards(data: currentList),
            ]);
          } else {
            // While data is loading, return a loader
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}
