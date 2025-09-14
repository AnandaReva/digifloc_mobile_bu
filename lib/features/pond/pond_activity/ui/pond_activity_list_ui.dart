import 'package:digifloc_mobile_service/components/parts/pondActivityList.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:flutter/material.dart';

class PondActivityListPage extends StatelessWidget {
  const PondActivityListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aktivitas Kolam', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: GlobalVar.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: PondActivityListUI(),
      ),
      backgroundColor: GlobalVar.backgroundColor,
    );
  }
}
