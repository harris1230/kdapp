import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PatientDetailsPage extends StatefulWidget {
  final Map<String, dynamic> patientData;

  const PatientDetailsPage({super.key, required this.patientData});

  @override
  State<PatientDetailsPage> createState() => _PatientDetailsPageState();
}

class _PatientDetailsPageState extends State<PatientDetailsPage> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.patientData;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Details', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF3E1F99),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Patient Info
            Text("Name: ${data['name'] ?? 'N/A'}", style: const TextStyle(fontSize: 16)),
            Text("Age: ${data['age'] ?? 'N/A'}", style: const TextStyle(fontSize: 16)),
            Text("Gender: ${data['gender'] ?? 'N/A'}", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text("Medical History: ${data['medicalHistory'] ?? 'None'}"),
            Text("Current Problems: ${data['currentproblems'] ?? 'None'}"),
            Text("Allergies: ${data['allergies'] ?? 'None'}"),
            Text("Current Medications: ${data['currentmedications'] ?? 'None'}"),
            const SizedBox(height: 20),

            // Actions
            const Text(
              "Available Actions",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 12),
            _buildActionButton("View Profile", Icons.person, () {
              // Navigate to view profile
            }),
            _buildActionButton("Edit Profile", Icons.edit, () {
              // Navigate to edit profile
            }),
            _buildActionButton("Start Session", Icons.video_call, () {
              // Start session logic
            }),
            _buildActionButton("Update Health Record", Icons.health_and_safety, () {
              _updateHealthRecord();
            }),
            _buildActionButton("Call Patient", Icons.call, () {
              // Implement call feature
            }),
            _buildActionButton("Refer Patient", Icons.group_add, () {
              // Implement referral logic
            }),
            _buildActionButton("Generate Task", Icons.task, () {
              // Assign task to assistant/caregiver
            }),
            const SizedBox(height: 30),

            // Bottom Buttons
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () => _updateHealthRecord(),
              icon: const Icon(Icons.medical_services, color: Colors.white),
              label: const Text("Update Health Record", style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () {
                // Mark patient as treated
              },
              icon: const Icon(Icons.check, color: Colors.white),
              label: const Text("Mark as Treated", style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 20),
            const Text(
              "⚠️ Health data once updated cannot be edited by anyone except admin. "
              "Others can only add new medical conditions.",
              style: TextStyle(color: Colors.red, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String title, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF3E1F99)),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Future<void> _updateHealthRecord() async {
    setState(() => isLoading = true);
    try {
      final response = await http.put(
        Uri.parse("https://karuna-backend.onrender.com/api/patients/update/${widget.patientData['id']}"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          // send updated medical fields here
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Health record updated successfully"), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to update health record"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      print("💥 Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Network error"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }
}
