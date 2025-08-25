import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  int _currentStep = 0; // 👈 Track which page user is on

  // Demographic info controllers
  final TextEditingController districtController = TextEditingController();
  final TextEditingController chcController = TextEditingController();
  final TextEditingController villageController = TextEditingController();

  // Personal info controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController fatherNameController = TextEditingController();
  final TextEditingController secondNameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController abhaController = TextEditingController();
  String selectedGender = 'Male';

  // Patient assessment controllers
  String? selectedChiefComplaint;
  final List<String> complaints = [
    "Cancer",
    "Stroke",
    "Chronic respiratory disease",
    "AIDS",
    "Diabetes",
    "Kidney failure",
    "Rheumatoid arthritis",
    "Neurological disease",
    "Dementia",
    "Congenital anomalies",
    "Drug-resistant TB"
  ];

  final TextEditingController bpController = TextEditingController();
  final TextEditingController sugarController = TextEditingController();
  final TextEditingController tempController = TextEditingController();
  final TextEditingController hbController = TextEditingController();
  final TextEditingController spo2Controller = TextEditingController();

  // Other complaints
  final TextEditingController painPartController = TextEditingController();
  String? painScale;
  final TextEditingController paralysisController = TextEditingController();
  final TextEditingController weaknessController = TextEditingController();
  final TextEditingController parasthesiaPartController =
      TextEditingController();
  String? parasthesiaScale;
  final TextEditingController otherComplaintsController =
      TextEditingController();

  // Functionality
  String? functionalityScale;

  // Complications
  final TextEditingController bedSoreController = TextEditingController();
  final TextEditingController utiController = TextEditingController();
  final TextEditingController otherComplicationsController =
      TextEditingController();

  bool isLoading = false;

  // 🔹 Build Demographic Info Page
  Widget _buildDemographicPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Demographic Information",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        _buildTextField("District*", districtController),
        _buildTextField("CHC", chcController),
        _buildTextField("Ayushman Arogya Mandir Village", villageController),
      ],
    );
  }

  // 🔹 Build Personal Info Page
  Widget _buildPersonalPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Personal Information",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        _buildTextField("First Name*", nameController),
        _buildTextField("Last Name", fatherNameController),
        _buildTextField("Father's Name", secondNameController),
        _buildTextField("Age*", ageController,
            keyboardType: TextInputType.number),
        _buildDropdown("Gender*", ['Male', 'Female', 'Other'],
            (val) => setState(() => selectedGender = val ?? 'Male'),
            selectedGender),
        _buildTextField("Mobile Number*", phoneController,
            keyboardType: TextInputType.phone),
        _buildTextField("ABHA ID*", abhaController),
      ],
    );
  }

  // 🔹 Build Assessment Page
  Widget _buildAssessmentPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Patient Assessment",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

        DropdownButtonFormField<String>(
          value: selectedChiefComplaint,
          items: complaints
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: (val) => setState(() => selectedChiefComplaint = val),
          decoration: InputDecoration(
            labelText: "Chief Complaint",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        const SizedBox(height: 10),

        const Text("Vitals",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        _buildTextField("BP*", bpController),
        _buildTextField("Blood Sugar*", sugarController),
        _buildTextField("Body Temp*", tempController),
        _buildTextField("Hb", hbController),
        _buildTextField("SpO2*", spo2Controller),

        const SizedBox(height: 10),

        const Text("Other Complaints",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        _buildTextField("Pain (Part)", painPartController),
        _buildDropdown("Pain Scale", List.generate(11, (i) => "$i"),
            (val) => setState(() => painScale = val), painScale),
        _buildTextField("Paralysis (details)", paralysisController),
        _buildTextField("General Weakness", weaknessController),
        _buildTextField("Parasthesia (Part)", parasthesiaPartController),
        _buildDropdown("Parasthesia Scale", List.generate(11, (i) => "$i"),
            (val) => setState(() => parasthesiaScale = val), parasthesiaScale),
        _buildTextField("Other Complaints", otherComplaintsController),

        const SizedBox(height: 10),

        const Text("Functionality",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        _buildDropdown("Scale (0-7)", List.generate(8, (i) => "$i"),
            (val) => setState(() => functionalityScale = val),
            functionalityScale),

        const SizedBox(height: 10),

        const Text("Complications",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        _buildTextField("Bed Sore (Number & Site)", bedSoreController),
        _buildTextField("UTI", utiController),
        _buildTextField("Other", otherComplicationsController),
      ],
    );
  }

  // 🔹 Pages List
  List<Widget> get _pages =>
      [_buildDemographicPage(), _buildPersonalPage(), _buildAssessmentPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Patient Registration",
            style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF3E1F99),
        leading: const BackButton(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: _pages[_currentStep],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentStep > 0)
                  ElevatedButton(
                    onPressed: () =>
                        setState(() => _currentStep = _currentStep - 1),
                    child: const Text("Back"),
                  ),
                if (_currentStep < 2)
                  ElevatedButton(
                    onPressed: () =>
                        setState(() => _currentStep = _currentStep + 1),
                    child: const Text("Next"),
                  ),
                if (_currentStep == 2)
                  ElevatedButton(
                    onPressed: isLoading ? null : _createAccount,
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Register"),
                  ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // 🔹 Common Input Builders
  Widget _buildDropdown(String label, List<String> items,
      void Function(String?) onChanged, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        value: value,
        items:
            items.map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  // 🔹 Submit to Backend
  void _createAccount() async {
    if (nameController.text.trim().isEmpty ||
        ageController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        abhaController.text.trim().isEmpty ||
        districtController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all mandatory fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("https://karuna-backend.onrender.com/api/patients/create"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "demographics": {
            "district": districtController.text.trim(),
            "chc": chcController.text.trim(),
            "village": villageController.text.trim(),
          },
          "personalInfo": {
            "name": nameController.text.trim(),
            "fatherName": fatherNameController.text.trim(),
            "secondName": secondNameController.text.trim(),
            "age": int.tryParse(ageController.text.trim()) ?? 0,
            "gender": selectedGender,
            "phone": phoneController.text.trim(),
            "abhaId": abhaController.text.trim(),
          },
          "assessment": {
            "chiefComplaint": selectedChiefComplaint,
            "vitals": {
              "bp": bpController.text.trim(),
              "sugar": sugarController.text.trim(),
              "temp": tempController.text.trim(),
              "hb": hbController.text.trim(),
              "spo2": spo2Controller.text.trim(),
            },
            "otherComplaints": {
              "pain": {"part": painPartController.text.trim(), "scale": painScale},
              "paralysis": paralysisController.text.trim(),
              "weakness": weaknessController.text.trim(),
              "parasthesia": {
                "part": parasthesiaPartController.text.trim(),
                "scale": parasthesiaScale
              },
              "other": otherComplaintsController.text.trim(),
            },
            "functionality": functionalityScale,
            "complications": {
              "bedSore": bedSoreController.text.trim(),
              "uti": utiController.text.trim(),
              "other": otherComplicationsController.text.trim(),
            }
          }
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Patient registered successfully!"),
              backgroundColor: Colors.green),
        );
        Navigator.pushNamedAndRemoveUntil(
          context,
          "/patient-dashboard",
          (route) => false,
          arguments: {
            "id": data["patient"]["_id"],
            "name": data["patient"]["name"],
          },
        );
      } else {
        final data = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Failed: ${data['message'] ?? 'Unknown error'}"),
              backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Network error. Please check your connection."),
            backgroundColor: Colors.red),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }
}
