// lib/components/dashboard/homePage.dart

import "package:digifloc_mobile_service/globalVar.dart";
import "package:digifloc_mobile_service/logger/logger.dart";
import "package:digifloc_mobile_service/components/parts/appBar.dart";


import "package:flutter/material.dart";

class HomePageUI extends StatelessWidget {
  final HomePageLogic _logic = HomePageLogic();

  HomePageUI({super.key});

  @override
  Widget build(BuildContext context) {
    Logger.debug("HomePageUI", "📍 HomePageUI loaded");
    return Scaffold(
      appBar: AppBarUI(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
       
          const SizedBox(height: 20),

          TextButton.icon(
            onPressed: _logic._toPondPage,
            icon: const Icon(Icons.pets),
            label: const Text("Go to Pond Page"),
            style: TextButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),

          

          
          ]),
      ),
    );
  }
}

class HomePageLogic {
  // ========================== State ==========================

  // ===================== Public Interface ====================
 void  _toPondPage(){
  final router = GlobalVar.router;
    if (router != null) {
      router.go("/pond-list-page");
    } else {
      Logger.error("HomePageLogic", "Router not initialized.");
    }
  }


 

  // ===================== Business Logic =======================
}
