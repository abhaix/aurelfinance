import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/app_state.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _advisorNameController = TextEditingController();
  final _advisorRegController = TextEditingController();
  final _advisorExpertiseController = TextEditingController();
  final _advisorFeeController = TextEditingController();
  
  final _userSearchController = TextEditingController(text: "9876543210");
  bool _userFound = false;

  @override
  void dispose() {
    _advisorNameController.dispose();
    _advisorRegController.dispose();
    _advisorExpertiseController.dispose();
    _advisorFeeController.dispose();
    _userSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    // Calculate dynamic commission earnings based on advisor bookings
    double totalCommission = state.advisorBookings.length * 99.0; // Assume platform takes ₹99 cut of advisor booking fee
    for (var b in state.advisorBookings) {
      final adv = state.advisors.firstWhere((a) => a['id']?.toString() == b['advisorId']?.toString(), orElse: () => {});
      if (adv.isNotEmpty) {
        final fee = (adv['fee'] as num?)?.toDouble() ?? 0.0;
        totalCommission += fee * 0.2; // 20% platform commission cut
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        title: Text(
          'Aurel Operational Console',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white),
        ),
        backgroundColor: const Color(0xFFD1AA68), // Premium Deep Dark Indigo Navy
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECTION 1: PLATFORM HEALTH STATS ---
            Text(
              "Platform Health & Analytics",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF7A4E1A)),
            ),
            const SizedBox(height: 10),
            _buildAnalyticsGrid(state, totalCommission, currencyFormatter),
            const SizedBox(height: 24),

            // --- SECTION 1.5: SIMULATE TRANSACTION EVENTS ---
            Text(
              "Operational Event Simulators",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF7A4E1A)),
            ),
            const SizedBox(height: 10),
            _buildSimulatorCard(state),
            const SizedBox(height: 24),

            // --- SECTION 2: SEARCH USER DETAILS ---
            Text(
              "User Support Lookup",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF7A4E1A)),
            ),
            const SizedBox(height: 10),
            _buildUserLookupSection(state, currencyFormatter),
            const SizedBox(height: 24),

            // --- SECTION 3: ONBOARD NEW SEBI ADVISOR ---
            Text(
              "Onboard SEBI Advisor",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF7A4E1A)),
            ),
            const SizedBox(height: 10),
            _buildOnboardAdvisorForm(state),
            const SizedBox(height: 24),

            // --- SECTION 4: ACTIVE ADVISORS CATALOG ---
            Text(
              "Currently Registered Advisors",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF7A4E1A)),
            ),
            const SizedBox(height: 10),
            _buildAdvisorsList(state, currencyFormatter),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsGrid(AppState state, double commission, NumberFormat currencyFormatter) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _buildStatCard(
          "Active Users",
          "15,248",
          Icons.people,
          Colors.blue[700]!,
          Colors.blue[50]!,
        ),
        _buildStatCard(
          "Platform AUM Split",
          "₹4.2 Crores",
          Icons.pie_chart,
          Colors.purple[700]!,
          Colors.purple[50]!,
        ),
        _buildStatCard(
          "Comm. Revenue",
          currencyFormatter.format(commission),
          Icons.monetization_on,
          Colors.green[700]!,
          Colors.green[50]!,
        ),
        _buildStatCard(
          "Booked Sessions",
          state.advisorBookings.length.toString(),
          Icons.video_call,
          Colors.orange[700]!,
          Colors.orange[50]!,
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color mainColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10.5, fontWeight: FontWeight.bold)),
              CircleAvatar(
                radius: 12,
                backgroundColor: bgColor,
                child: Icon(icon, color: mainColor, size: 12),
              ),
            ],
          ),
          Text(
            value,
            style: GoogleFonts.outfit(
              color: const Color(0xFF7A4E1A),
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserLookupSection(AppState state, NumberFormat currencyFormatter) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _userSearchController,
                  decoration: const InputDecoration(
                    labelText: "Search User by Phone",
                    hintText: "Eg. 9876543210",
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _userFound = _userSearchController.text.trim() == "9876543210";
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD1AA68),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                child: const Icon(Icons.search),
              ),
            ],
          ),
          if (_userFound) ...[
            const SizedBox(height: 16),
            const Divider(color: Color(0xFFD9D9D9)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("Verified Name", style: TextStyle(color: Colors.grey, fontSize: 9)),
                    Text("Aditya Patel", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF7A4E1A))),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text("KYC Status", style: TextStyle(color: Colors.grey, fontSize: 9)),
                    Text(
                      state.kycComplete ? "VERIFIED" : "PENDING",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        color: state.kycComplete ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            // User virtual wallet splits lookup
            const Text(
              "Auto-Allocation Split Profile",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF8A8F96)),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFD9D9D9)),
              ),
              child: Column(
                children: state.virtualWallets.map((w) {
                  final name = w['name'] ?? '';
                  final type = w['type'] ?? '';
                  final val = (w['value'] as num?)?.toDouble() ?? 0.0;
                  final balance = (w['balance'] as num?)?.toDouble() ?? 0.0;
                  String splitStr = "";
                  if (type == 'fixed') {
                    splitStr = "₹${val.toStringAsFixed(0)} fixed";
                  } else if (type == 'percentage') {
                    splitStr = "${val.toStringAsFixed(0)}% percentage";
                  } else {
                    splitStr = "Remainder";
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11)),
                        Text("$splitStr (Bal: ₹${balance.toStringAsFixed(0)})", style: const TextStyle(color: Colors.grey, fontSize: 10)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ] else if (_userSearchController.text.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              "No active user details found for this search criteria. Use sample phone: 9876543210.",
              style: TextStyle(color: Colors.redAccent, fontSize: 11),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildOnboardAdvisorForm(AppState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          TextField(
            controller: _advisorNameController,
            decoration: const InputDecoration(labelText: "Advisor Full Name", isDense: true, border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _advisorRegController,
            decoration: const InputDecoration(labelText: "SEBI Reg Number (e.g. INA000002143)", isDense: true, border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _advisorExpertiseController,
            decoration: const InputDecoration(labelText: "Expertise Fields (comma-separated)", isDense: true, border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _advisorFeeController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Consultation Fee (₹)", isDense: true, border: OutlineInputBorder()),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () {
              String name = _advisorNameController.text.trim();
              String reg = _advisorRegController.text.trim();
              String exp = _advisorExpertiseController.text.trim();
              double? fee = double.tryParse(_advisorFeeController.text);

              if (name.isNotEmpty && reg.isNotEmpty && exp.isNotEmpty && fee != null && fee > 0) {
                state.onboardNewAdvisor(name, reg, exp, fee);
                _advisorNameController.clear();
                _advisorRegController.clear();
                _advisorExpertiseController.clear();
                _advisorFeeController.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("New SEBI advisor onboarded successfully!"), backgroundColor: Color(0xFFD1AA68)),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please fill all details correctly.")),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD1AA68),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("ONBOARD ADVISOR"),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvisorsList(AppState state, NumberFormat currencyFormatter) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: state.advisors.isEmpty
          ? const Center(child: Text("No advisors registered on the platform"))
          : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.advisors.length,
              itemBuilder: (context, index) {
                final adv = state.advisors[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 16,
                            backgroundColor: Color(0xFFF2F2F2),
                            child: Icon(Icons.person, size: 16, color: Color(0xFFD1AA68)),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(adv['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                              Text(adv['sebiReg'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 9.5)),
                            ],
                          ),
                        ],
                      ),
                      Text(currencyFormatter.format(adv['fee'] ?? 0.0), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSimulatorCard(AppState state) {
    final bonusController = TextEditingController(text: "50000");

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          ElevatedButton(
            onPressed: () {
              state.runSalaryAutoAllocation(state.expectedSalaryAmount);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Simulated credit of ₹${state.expectedSalaryAmount.toStringAsFixed(0)} salary successfully split into virtual wallets!"),
                  backgroundColor: const Color(0xFFD1AA68),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7A4E1A),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.autorenew, size: 16),
                SizedBox(width: 8),
                Text("Trigger Salary Split Credit"),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: bonusController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Bonus amount",
                    prefixText: "₹ ",
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: ElevatedButton(
                  onPressed: () {
                    double? amt = double.tryParse(bonusController.text);
                    if (amt != null && amt > 0) {
                      state.runBonusAllocation(amt);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Simulated bonus of ₹${amt.toStringAsFixed(0)} successfully split 50/30/20!"),
                          backgroundColor: const Color(0xFFD1AA68),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD1AA68),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 42),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("Trigger Bonus Credit"),
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              state.runAutoSweep();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Auto Sweep triggered! Excess Personal Spend balance moved to emergency and SIP."),
                  backgroundColor: Color(0xFFD1AA68),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF7A4E1A),
              side: const BorderSide(color: Color(0xFF7A4E1A)),
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.cleaning_services, size: 16),
                SizedBox(width: 8),
                Text("Run Month-End Auto Sweep"),
              ],
            ),
          )
        ],
      ),
    );
  }
}
