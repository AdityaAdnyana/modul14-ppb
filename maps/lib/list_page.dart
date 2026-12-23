import 'package:flutter/material.dart';
import 'package:maps/location.dart';
import 'package:maps/main_page.dart';

class ListPage extends StatefulWidget {
  const ListPage({super.key});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  final List<CusLocation> savedLocation = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: savedLocation.isEmpty
          ? const Center(child: Text('Belum ada alamat'))
          : ListView.builder(
              itemCount: savedLocation.length,
              itemBuilder: (context, index) {
                final cusLocation = savedLocation[index];
                return ListTile(
                  title: Text(cusLocation.alamat),
                  subtitle: Text(
                    'lat : ${cusLocation.lat}; long : ${cusLocation.lng}',
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final CusLocation? alamat = await Navigator.push<CusLocation>(
            context,
            MaterialPageRoute<CusLocation>(
              builder: (context) => MainPage(savedLocation: savedLocation),
            ),
          );

          if (alamat != null) {
            setState(() {
              savedLocation.add(alamat);
            });
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
