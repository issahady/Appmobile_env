import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:io';

// Deux signalements statiques pour test
final List<Map<String, dynamic>> citizenReports = [
  {
    "name": "Plage de Nouakchott",
    "description": "Déchets plastiques sur le sable",
    "category": "Plastique",
    "severity": "Élevée",
    "image": null, // tu peux mettre File si photo réelle
    "latitude": 18.0733,
    "longitude": -15.9820,
    "date": "2026-02-05 10:30",
    "status": "En attente",
  },
  {
    "name": "Quartier Darbewa",
    "description": "Bouteilles et sacs plastiques autour de la rivière",
    "category": "Plastique",
    "severity": "Moyenne",
    "image": null,
    "latitude": 18.0750,
    "longitude": -15.9805,
    "date": "2026-02-05 11:00",
    "status": "En attente",
  },
];

class MinisterDashboard extends StatelessWidget {
  void logout(BuildContext context) {
    Navigator.pushReplacementNamed(context, '/');
  }

  void viewOnMap(BuildContext context, double lat, double lng) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text("Localisation")),
          body: GoogleMap(
            initialCameraPosition: CameraPosition(
              target: LatLng(lat, lng),
              zoom: 16,
            ),
            markers: {
              Marker(markerId: MarkerId("$lat$lng"), position: LatLng(lat, lng)),
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Ministre"),
        backgroundColor: Colors.green.shade700,
        actions: [
          IconButton(onPressed: () => logout(context), icon: Icon(Icons.logout))
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              "Signalements Citoyens",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Expanded(
              child: citizenReports.isEmpty
                  ? Center(child: Text("Aucun signalement pour le moment"))
                  : ListView.builder(
                itemCount: citizenReports.length,
                itemBuilder: (context, index) {
                  final report = citizenReports[index];
                  return Card(
                    elevation: 4,
                    margin: EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: report["image"] != null
                          ? Image.file(
                        report["image"],
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      )
                          : Icon(Icons.report, color: Colors.orange),
                      title: Text(report["name"] ?? "Lieu inconnu"),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Description : ${report["description"]}"),
                          Text("Catégorie : ${report["category"]}"),
                          Text("Gravité : ${report["severity"]}"),
                          Text("Date : ${report["date"]}"),
                          Text(
                              "Localisation : ${report["latitude"]?.toStringAsFixed(5)}, ${report["longitude"]?.toStringAsFixed(5)}"),
                          Text("Status : ${report["status"]}"),
                        ],
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.map, color: Colors.blue),
                        onPressed: () => viewOnMap(
                            context,
                            report["latitude"],
                            report["longitude"]),
                        tooltip: "Voir sur la carte",
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
