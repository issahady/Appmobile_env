import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

class CitizenDashboard extends StatefulWidget {
  @override
  _CitizenDashboardState createState() => _CitizenDashboardState();
}

class _CitizenDashboardState extends State<CitizenDashboard> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  File? pickedImage;
  Position? currentPosition;

  final ImagePicker _picker = ImagePicker();

  // Liste statique des signalements
  List<Map<String, dynamic>> reports = [];

  // Sélection photo
  void pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        pickedImage = File(image.path);
      });
    }
  }

  // Récupérer localisation GPS
  Future<void> getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Veuillez activer la localisation")),
      );
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Permission de localisation refusée")),
        );
        return;
      }
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    setState(() {
      currentPosition = position;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              "Localisation récupérée : ${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}")),
    );
  }

  // Ajouter signalement
  void submitReport() {
    if (nameController.text.isEmpty ||
        descriptionController.text.isEmpty ||
        pickedImage == null ||
        currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Remplir tous les champs et prendre photo/localisation")));
      return;
    }

    String formattedDate = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());

    setState(() {
      reports.add({
        "name": nameController.text,
        "description": descriptionController.text,
        "image": pickedImage,
        "latitude": currentPosition!.latitude,
        "longitude": currentPosition!.longitude,
        "date": formattedDate,
      });

      // reset champs
      nameController.clear();
      descriptionController.clear();
      pickedImage = null;
      currentPosition = null;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Signalement envoyé ✅")));
  }

  void logout() {
    Navigator.pushReplacementNamed(context, '/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Citoyen - Signalements"),
        backgroundColor: Colors.green.shade700,
        actions: [
          IconButton(onPressed: logout, icon: Icon(Icons.logout)),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              "Signaler un déchet plastique",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Nom du lieu",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.place, color: Colors.green),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description, color: Colors.orange),
              ),
              maxLines: 2,
            ),
            SizedBox(height: 10),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: pickImage,
                  icon: Icon(Icons.camera_alt),
                  label: Text("Photo"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade700),
                ),
                SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: getLocation,
                  icon: Icon(Icons.location_on),
                  label: Text("Localisation"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700),
                ),
              ],
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: submitReport,
              child: Text("Envoyer signalement"),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15)),
            ),
            SizedBox(height: 20),
            Text(
              "Mes signalements",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report = reports[index];
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 6),
                  elevation: 4,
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
                    title: Text("${report["name"]}"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Description : ${report["description"]}"),
                        Text("Date : ${report["date"]}"),
                        Text(
                            "Localisation : ${report["latitude"]?.toStringAsFixed(5)}, ${report["longitude"]?.toStringAsFixed(5)}"),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
