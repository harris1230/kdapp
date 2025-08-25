import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:karuna_darpan/assistant/UpdateHealthRecordPage.dart';
import 'package:karuna_darpan/assistant/view_profile_page.dart';
import 'package:karuna_darpan/assistant/edit_profile_page.dart';
import 'package:karuna_darpan/assistant/start_session_page.dart';

class PatientDetailPage extends StatefulWidget {
  final Map<String, dynamic> patient;

  const PatientDetailPage({super.key, required this.patient});

  @override
  State<PatientDetailPage> createState() => _PatientDetailPageState();
}

class _PatientDetailPageState extends State<PatientDetailPage> {
  late Map<String, dynamic> patient;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    patient = Map<String, dynamic>.from(widget.patient);
    fetchPatientById(); // fetch updated data on page open
  }

  Future<void> fetchPatientById() async {
    final patientId = patient['_id'];
    final url =
        Uri.parse('https://karuna-backend.onrender.com/api/patients/$patientId');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final updatedPatient = jsonDecode(response.body);
        setState(() {
          patient = updatedPatient;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to fetch updated patient')),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> markAsTreated() async {
    final patientId = patient['_id'];
    final url =
        Uri.parse('https://karuna-backend.onrender.com/api/patients/$patientId');

    try {
      final response = await http.delete(url);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Patient marked as treated')),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete patient')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  // --------------------
  // Action button helpers (non-breaking, only show dialogs/snackbars)
  // --------------------

  void _viewProfile() {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const ViewProfilePage()),
  );
}


void _editProfile() {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const EditProfilePage()),
  );
}

void _startSession() {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const StartSessionPage()),
  );
}

  Future<void> _openUpdateHealthRecord() async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UpdateHealthRecordPage(patient: patient),
      ),
    );

    if (updated == true) {
      setState(() => isLoading = true);
      await fetchPatientById();
    }
  }

  void _callPatient() {
    final phone =
        (patient['phone'] ?? patient['personalInfo']?['phone'] ?? 'N/A')
            .toString();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Call Patient'),
        content: Text('Would you like to call $phone ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Real dialing would need url_launcher; keeping simple per request.
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Dialing $phone ...')),
              );
            },
            child: const Text('Call'),
          ),
        ],
      ),
    );
  }

  void _referPatient() {
    final TextEditingController toController = TextEditingController();
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Refer Patient'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: toController,
              decoration: const InputDecoration(
                labelText: 'Refer to (doctor/center)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason / Notes',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Referral created for ${toController.text}'),
                ),
              );
            },
            child: const Text('Refer'),
          ),
        ],
      ),
    );
  }

  void _generateTask() {
    String? assignee; // Assistant or Caregiver
    final TextEditingController taskController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('Generate Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: assignee,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'Assistant', child: Text('Assistant')),
                  DropdownMenuItem(value: 'Caregiver', child: Text('Patient Caregiver')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Assign to',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => setSt(() => assignee = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: taskController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Task details',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Task assigned to ${assignee ?? '—'}')),
                );
              },
              child: const Text('Assign'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _actionsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 3.2,
      children: [
        _actionButton(icon: Icons.person, label: 'View Profile', onTap: _viewProfile),
        _actionButton(icon: Icons.edit, label: 'Edit Profile', onTap: _editProfile),
        _actionButton(icon: Icons.video_call, label: 'Start Session', onTap: _startSession),
        _actionButton(icon: Icons.health_and_safety, label: 'Update Health', onTap: _openUpdateHealthRecord),
        _actionButton(icon: Icons.call, label: 'Call Patient', onTap: _callPatient),
        _actionButton(icon: Icons.send, label: 'Refer Patient', onTap: _referPatient),
        _actionButton(icon: Icons.task_alt, label: 'Generate Task', onTap: _generateTask),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Patient Details', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF3E1F99),
        leading: const BackButton(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        Text('Name: ${patient['name'] ?? 'N/A'}',
                            style: const TextStyle(fontSize: 16)),
                        Text('Age: ${patient['age'] ?? 'N/A'}',
                            style: const TextStyle(fontSize: 16)),
                        Text('Gender: ${patient['gender'] ?? 'N/A'}',
                            style: const TextStyle(fontSize: 16)),
                        const Divider(),
                        Text(
                            'Medical History: ${patient['medicalHistory'] ?? 'N/A'}',
                            style: const TextStyle(fontSize: 16)),
                        Text(
                            'Current Problems: ${patient['currentproblems'] ?? 'N/A'}',
                            style: const TextStyle(fontSize: 16)),
                        Text('Allergies: ${patient['allergies'] ?? 'N/A'}',
                            style: const TextStyle(fontSize: 16)),
                        Text(
                            'Current Medications: ${patient['currentmedications'] ?? 'N/A'}',
                            style: const TextStyle(fontSize: 16)),

                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 8),
                        const Text(
                          'Actions',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),

                        // ⬇️ New actions grid (does not affect your bottom buttons)
                        _actionsGrid(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Existing bottom buttons (untouched)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    icon: const Icon(Icons.edit, color: Colors.white),
                    label: const Text('Update Health Record',
                        style: TextStyle(color: Colors.white)),
                    onPressed: () async {
                      final updated = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              UpdateHealthRecordPage(patient: patient),
                        ),
                      );

                      if (updated == true) {
                        setState(() => isLoading = true);
                        await fetchPatientById();
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 91, 83, 83),
                      minimumSize: const Size.fromHeight(50),
                    ),
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: const Text('Mark as Treated',
                        style: TextStyle(color: Colors.white)),
                    onPressed: markAsTreated,
                  ),
                ],
              ),
            ),
    );
  }
}
