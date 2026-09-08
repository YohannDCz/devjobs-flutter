import 'package:flutter/material.dart';

import '../appbar/app_bar.dart';
import '../../model/json_model.dart';
import 'businesses.dart';

class BusinessPage extends StatefulWidget {
  final int id;
  const BusinessPage({super.key, required this.id});

  @override
  State<BusinessPage> createState() => _BusinessPageState();
}

class _BusinessPageState extends State<BusinessPage> {
  late Future<Business?> futureBusiness;

  @override
  void initState() {
    super.initState();
    // Cache the future so rebuilds (e.g. window resizes) don't re-trigger
    // the JSON load/parse on every build.
    futureBusiness = fetchDataById(widget.id);
  }

  Future<Business?> fetchDataById(int id) async {
    final businesses = await fetchData();
    for (final business in businesses) {
      if (business.id == id) return business;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: ListView(children: [
        const appBar(),
        FutureBuilder<Business?>(
          future: futureBusiness,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(snapshot.error.toString());
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final business = snapshot.data;
            if (business == null) {
              return const Center(child: Text('Job not found.'));
            }
            return Businesses(item: business);
          },
        ),
      ]),
    );
  }
}
