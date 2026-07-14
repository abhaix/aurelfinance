import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/app_state.dart';
import '../widgets/aurel_logo.dart';

class InsuranceScreen extends StatefulWidget {
  const InsuranceScreen({super.key});

  @override
  State<InsuranceScreen> createState() => _InsuranceScreenState();
}

class _InsuranceScreenState extends State<InsuranceScreen> {
  // --- Tab Selection ---
  String _activeTab = 'Health'; // 'Car / Bike' or 'Health' (default 'Health' as requested)

  // --- Number Plate Controller ---
  final _numberPlateController = TextEditingController();

  // --- Accordion Expansion State ---
  final List<bool> _faqExpanded = [false, false, false, false];

  // --- Health Estimator Inputs (reused from original code) ---
  double _coverAmountIndex = 1.0; // 0: 5L, 1: 10L, 2: 25L, 3: 50L, 4: 1Cr, 5: 3Cr
  double _age = 30.0;
  String _familySetup = 'Individual';

  final List<double> _coverOptions = [500000, 1000000, 2500000, 5000000, 10000000, 30000000];
  final List<String> _coverLabels = ["5 Lakhs", "10 Lakhs", "25 Lakhs", "50 Lakhs", "1 Crore", "3 Crore"];

  // Calculate annual health premium cost based on selections
  double _calculateHealthPremium() {
    double basePremium = 2800.0;
    double ageMultiplier = 1.0;
    if (_age > 30 && _age <= 45) {
      ageMultiplier = 1.35;
    } else if (_age > 45 && _age <= 60) {
      ageMultiplier = 2.10;
    } else if (_age > 60) {
      ageMultiplier = 3.45;
    }

    double coverMultiplier = 1.0;
    int idx = _coverAmountIndex.round();
    if (idx == 1) coverMultiplier = 1.30;
    if (idx == 2) coverMultiplier = 1.75;
    if (idx == 3) coverMultiplier = 2.30;
    if (idx == 4) coverMultiplier = 3.20;
    if (idx == 5) coverMultiplier = 4.80;

    double familyMultiplier = 1.0;
    if (_familySetup == 'Couple') familyMultiplier = 1.65;
    if (_familySetup == 'Family') familyMultiplier = 2.15;

    return double.parse((basePremium * ageMultiplier * coverMultiplier * familyMultiplier).toStringAsFixed(0));
  }

  @override
  void dispose() {
    _numberPlateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    bool hasActiveHealth = state.hasActiveInsurance &&
        (state.insurancePlanName.contains("Protect") || state.insurancePlanName.contains("Health"));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Main scrollable content
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- HEADER brand block ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Aurel Logo
                        const AurelLogo(size: 36),
                        const SizedBox(width: 6),
                        Text(
                          'Aurel',
                          style: GoogleFonts.outfit(
                            color: const Color(0xFFD1AA68),
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'GENERAL INSURANCE',
                          style: GoogleFonts.outfit(
                            color: const Color(0xFFD1AA68),
                            fontWeight: FontWeight.w900,
                            fontSize: 11.5,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // --- TAB TOGGLE CONTROLLER ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F2),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Row(
                        children: [
                          // Car / Bike Tab Toggle
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _activeTab = 'Car / Bike';
                                });
                              },
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _activeTab == 'Car / Bike' ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: _activeTab == 'Car / Bike'
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.05),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          )
                                        ]
                                      : [],
                                ),
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.directions_car_outlined,
                                      size: 14,
                                      color: _activeTab == 'Car / Bike' ? const Color(0xFFD1AA68) : const Color(0xFF8A8F96),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      "Car / Bike",
                                      style: GoogleFonts.outfit(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: _activeTab == 'Car / Bike' ? const Color(0xFFD1AA68) : const Color(0xFF8A8F96),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Health Tab Toggle
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _activeTab = 'Health';
                                });
                              },
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _activeTab == 'Health' ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: _activeTab == 'Health'
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.05),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          )
                                        ]
                                      : [],
                                ),
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.verified_user_outlined,
                                      size: 14,
                                      color: _activeTab == 'Health' ? const Color(0xFFD1AA68) : const Color(0xFF8A8F96),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "Health",
                                      style: GoogleFonts.outfit(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: _activeTab == 'Health' ? const Color(0xFFD1AA68) : const Color(0xFF8A8F96),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- CONTEXT VIEWS ---
                  _activeTab == 'Car / Bike'
                      ? _buildCarBikeView(state, currencyFormatter)
                      : _buildHealthView(state, currencyFormatter),

                  // Spacer at the bottom to avoid overlapping with sticky button
                  if (_activeTab == 'Health' && !hasActiveHealth)
                    const SizedBox(height: 76),
                ],
              ),
            ),

            // --- Sticky Bottom Button (Health estimator trigger) ---
            if (_activeTab == 'Health' && !hasActiveHealth)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () => _showHealthEstimatorSheet(context, state),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7A4E1A),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Check price", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(width: 6),
                        const Icon(Icons.double_arrow_rounded, size: 14, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),

            // --- Floating Ask Expert Pill ---
            Positioned(
              bottom: (_activeTab == 'Health' && !hasActiveHealth) ? 82 : 20,
              right: 16,
              child: FloatingActionButton.extended(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Routing you to a medical insurance specialist... Please wait!"),
                      backgroundColor: Color(0xFFD1AA68),
                    ),
                  );
                },
                backgroundColor: const Color(0xFFD1AA68),
                elevation: 6,
                icon: const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 16),
                label: Text(
                  "Ask expert",
                  style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // --- CAR / BIKE VIEW ---
  // ==========================================
  Widget _buildCarBikeView(AppState state, NumberFormat currencyFormatter) {
    bool hasActiveMotor = state.hasActiveInsurance &&
        (state.insurancePlanName.contains("Motor") ||
            state.insurancePlanName.contains("Car") ||
            state.insurancePlanName.contains("Bike") ||
            state.insurancePlanName.contains("MH"));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasActiveMotor) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _buildActiveMotorCard(state, currencyFormatter),
          ),
        ] else ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(left: 18, right: 18, top: 16, bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF2F2F2), Color(0xFFF2F2F2)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "7 Lakh+ vehicles",
                        style: GoogleFonts.outfit(
                          color: const Color(0xFFD1AA68),
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Insured successfully",
                        style: GoogleFonts.outfit(
                          color: const Color(0xFF7A4E1A),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Starting at just ₹407/year",
                        style: GoogleFonts.outfit(
                          color: const Color(0xFF8A8F96),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFD9D9D9), width: 1.2),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: double.infinity,
                              decoration: const BoxDecoration(
                                color: Color(0xFF7A4E1A),
                                borderRadius: BorderRadius.horizontal(left: Radius.circular(5)),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "IND",
                                    style: GoogleFonts.outfit(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: TextField(
                                  controller: _numberPlateController,
                                  style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFD1AA68)),
                                  decoration: const InputDecoration(
                                    hintText: "Eg. MH99AB1234",
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                _showMotorQuoteSheet(context, state);
                              },
                              child: Container(
                                width: 44,
                                height: double.infinity,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF7A4E1A),
                                  borderRadius: BorderRadius.horizontal(right: Radius.circular(5)),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(Icons.double_arrow_rounded, color: Colors.white, size: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _buildCarScooterIllustration(),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFD9D9D9)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF2F2F2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.stars, color: Color(0xFFD1AA68), size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Upto ₹500 off",
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w900, fontSize: 13, color: const Color(0xFF7A4E1A)),
                      ),
                      Text(
                        "On your first Aurel motor policy",
                        style: GoogleFonts.outfit(fontSize: 10.5, color: const Color(0xFF8A8F96), fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Vouchers: [AurelMOTOR500] and [FREESHIELD] are active!")),
                    );
                  },
                  child: Row(
                    children: [
                      Text(
                        "2 offers",
                        style: GoogleFonts.outfit(color: const Color(0xFFD1AA68), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.keyboard_arrow_down, size: 14, color: Color(0xFFD1AA68)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Why choose Aurel?",
            style: GoogleFonts.outfit(
              color: const Color(0xFF7A4E1A),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildWhyChooseGrid(),
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    "Understand Aurel claims",
                    style: GoogleFonts.outfit(
                      color: const Color(0xFF7A4E1A),
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Color(0xFF7A4E1A),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.chevron_right, size: 12, color: Colors.white),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(width: 14, height: 4, decoration: BoxDecoration(color: const Color(0xFF7A4E1A), borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 3),
                  Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle)),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 16, top: 4),
          child: Text(
            "With 4 easy steps",
            style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 144,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildStepCard(
                stepNum: "1",
                title: "Start your claim",
                desc: "Right on the app",
                illustration: _buildManWithPhoneIllustration(),
              ),
              const SizedBox(width: 12),
              _buildStepCard(
                stepNum: "2",
                title: "Submit documents",
                desc: "100% digitally",
                illustration: _buildSubmitDocsIllustration(),
              ),
              const SizedBox(width: 12),
              _buildStepCard(
                stepNum: "3",
                title: "Choose a garage",
                desc: "Across India",
                illustration: _buildGarageIllustration(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Garages near you",
            style: GoogleFonts.outfit(
              color: const Color(0xFF7A4E1A),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFD9D9D9)),
            ),
            child: Column(
              children: [
                _buildGarageRow("Maruti Suzuki ARENA", "10.84 km"),
                const Divider(height: 1, color: Color(0xFFF2F2F2)),
                _buildGarageRow("Maruti Suzuki ARENA", "8.70 km"),
                const Divider(height: 1, color: Color(0xFFF2F2F2)),
                _buildGarageRow("Shreegopinathji Honda", "3.06 km"),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(9)),
                  ),
                  alignment: Alignment.center,
                  child: InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Displaying 14+ partner garages within 15km.")),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search, size: 14, color: Color(0xFFD1AA68)),
                        const SizedBox(width: 4),
                        Text(
                          "Search garages",
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFD1AA68),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 36),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Frequently asked questions",
            style: GoogleFonts.outfit(
              color: const Color(0xFF7A4E1A),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _buildFAQTile(
                0,
                "Does Aurel sell the policy directly, or does it act as a broker?",
                "Aurel sells insurance policies directly to customers, offering a direct-to-consumer digital experience without any broker commissions!",
              ),
              _buildFAQTile(
                1,
                "Will Aurel handle my claims directly?",
                "Yes! All claims are processed and settled directly by the Aurel General Insurance team, ensuring cashless settlements at partner service points in under 20 minutes.",
              ),
              _buildFAQTile(
                2,
                "What if I drive with an expired policy?",
                "Driving with an expired policy is illegal. You can easily renew your motor policy on the Aurel app within minutes with zero inspection requirements.",
              ),
              _buildFAQTile(
                3,
                "Does Aurel offer Zero Depreciation?",
                "Yes! You can purchase our Zero Depreciation add-on cover, which secures 100% payouts on parts (like plastic, glass, and rubber) without any age depreciation deductions.",
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF2F2F2), Color(0xFFF2F2F2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildFamilyIllustration(),
                const SizedBox(height: 14),
                Text(
                  "Cover your family members health",
                  style: GoogleFonts.outfit(
                    color: const Color(0xFFD1AA68),
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _activeTab = 'Health';
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFD1AA68), width: 1.2),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Explore health insurance",
                        style: GoogleFonts.outfit(
                          color: const Color(0xFFD1AA68),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, size: 14, color: Color(0xFFD1AA68)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 36),
        Center(
          child: Column(
            children: [
              Text(
                "Aurel General Insurance",
                style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 11, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                "CIN: U66000KA2016PLC148551",
                style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 9, fontWeight: FontWeight.bold),
              ),
              Text(
                "IRDAI registration no - 155",
                style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  // Active Motor Policy Card
  Widget _buildActiveMotorCard(AppState state, NumberFormat currencyFormatter) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD1AA68), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.check_circle, color: Color(0xFFD1AA68), size: 18),
                  SizedBox(width: 6),
                  Text("Motor Insurance Active", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFD1AA68))),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFFF2F2F2), borderRadius: BorderRadius.circular(4)),
                child: const Text("MH-12-AB-1234", style: TextStyle(color: Color(0xFFD1AA68), fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const Divider(height: 16, color: Color(0xFFF2F2F2)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Plan Details", style: TextStyle(color: Colors.grey, fontSize: 11)),
              Text(state.insurancePlanName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Sum Insured IDV", style: TextStyle(color: Colors.grey, fontSize: 11)),
              Text(currencyFormatter.format(state.insuranceCoverAmount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Premium Paid (Annual)", style: TextStyle(color: Colors.grey, fontSize: 11)),
              Text(currencyFormatter.format(state.insurancePremiumPaid), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              state.cancelInsurance();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Motor Insurance policy cancelled.")),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              minimumSize: const Size(double.infinity, 36),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: const Text("CANCEL POLICY", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // Why choose grid
  Widget _buildWhyChooseGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: [
        _buildFeatureCard("24/7", "Claims support", const Icon(Icons.headset_mic_outlined, color: Color(0xFFD1AA68), size: 22)),
        _buildFeatureCard("24 Hr road side", "assistance", _buildTowTruckIllustration()),
        _buildFeatureCard("Instant", "Policy issuance", const Icon(Icons.timer_outlined, color: Colors.orange, size: 22)),
        _buildFeatureCard("0%", "Commission", const Icon(Icons.percent_rounded, color: Colors.indigo, size: 22)),
        _buildFeatureCard("No claim bonus", "upto 50%", const Icon(Icons.shield_outlined, color: Colors.teal, size: 22)),
        _buildFeatureCard("No paperwork", "required", const Icon(Icons.description_outlined, color: Colors.blueAccent, size: 22)),
      ],
    );
  }

  Widget _buildFeatureCard(String val, String desc, Widget icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(val, style: GoogleFonts.outfit(fontWeight: FontWeight.w900, fontSize: 11, color: const Color(0xFFD1AA68))),
                Text(desc, style: GoogleFonts.outfit(fontSize: 9.5, color: const Color(0xFF8A8F96), fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCard({required String stepNum, required String title, required String desc, required Widget illustration}) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: illustration),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F2F2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  stepNum,
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFFD1AA68)),
              ),
              Text(
                desc,
                style: GoogleFonts.outfit(fontSize: 9.5, color: const Color(0xFF8A8F96), fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGarageRow(String name, String dist) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFD1AA68)),
          ),
          Text(
            dist,
            style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFF8A8F96), fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQTile(int index, String question, String answer) {
    bool isExpanded = _faqExpanded[index];
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF2F2F2))),
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(
              question,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF7A4E1A),
              ),
            ),
            trailing: Icon(
              isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: const Color(0xFF8A8F96),
              size: 16,
            ),
            onTap: () {
              setState(() {
                _faqExpanded[index] = !isExpanded;
              });
            },
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  answer,
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    color: const Color(0xFF8A8F96),
                    height: 1.35,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Quote Bottom Sheet modal for Car/Bike
  void _showMotorQuoteSheet(BuildContext context, AppState state) {
    String plateNum = _numberPlateController.text.toUpperCase();
    if (plateNum.isEmpty) plateNum = "MH-12-AB-1234";

    double quotePremium = 2450.0;
    double idvCoverValue = 480000.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Vehicle Quote Sourced!", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFFD1AA68))),
                          Text("Plate: $plateNum", style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      border: Border.all(color: const Color(0xFFD9D9D9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        _buildQuoteDetailRow("Vehicle Make/Model", "Maruti Swift LXI (Petrol)"),
                        const SizedBox(height: 4),
                        _buildQuoteDetailRow("Insured Declared Value (IDV)", "₹4,80,000"),
                        const SizedBox(height: 4),
                        _buildQuoteDetailRow("Third Party Coverage", "Unlimited Cover"),
                        const SizedBox(height: 4),
                        _buildQuoteDetailRow("Zero Depreciation", "Included Add-on"),
                        const Divider(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Estimated Annual Premium", style: TextStyle(color: Colors.grey, fontSize: 11)),
                            Text("₹2,450", style: GoogleFonts.outfit(color: const Color(0xFF7A4E1A), fontWeight: FontWeight.w900, fontSize: 15)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    "Payment of ₹2,450 will be debited from your linked UPI Savings wallet. Cover policy initiates instantly.",
                    style: GoogleFonts.outfit(fontSize: 10, color: Colors.grey),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () {
                      if (state.upiWalletBalance >= quotePremium) {
                        state.purchaseInsurance("Aurel Motor Policy ($plateNum)", idvCoverValue, quotePremium);
                        Navigator.pop(context);
                        _numberPlateController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Motor Insurance purchased successfully! MH-12-AB-1234 is fully insured."),
                            backgroundColor: Color(0xFFD1AA68),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Insufficient funds in your wallet!"), backgroundColor: Colors.red),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD1AA68),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text("CONFIRM & RECHARGE INSURANCE", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildQuoteDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFFD1AA68))),
      ],
    );
  }

  // ==========================================
  // --- HEALTH VIEW (cloned from new screenshots) ---
  // ==========================================
  Widget _buildHealthView(AppState state, NumberFormat currencyFormatter) {
    bool hasActiveHealth = state.hasActiveInsurance &&
        (state.insurancePlanName.contains("Protect") || state.insurancePlanName.contains("Health"));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasActiveHealth) ...[
          // Show Active Health Policy Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _buildActiveHealthCard(state, currencyFormatter),
          ),
        ] else ...[
          // Hero Block
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(left: 18, right: 18, top: 16, bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF2F2F2), Color(0xFFF2F2F2)], // Soft blue-tint gradient
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w900, color: const Color(0xFF7A4E1A), height: 1.25),
                          children: const [
                            TextSpan(text: "Health insurance ", style: TextStyle(color: Color(0xFFD1AA68))),
                            TextSpan(text: "for you and\nyour loved ones, with "),
                            TextSpan(text: "0% GST", style: TextStyle(color: Color(0xFFD1AA68))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Starting at just ₹522/month",
                        style: GoogleFonts.outfit(
                          color: const Color(0xFF8A8F96),
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => _showHealthEstimatorSheet(context, state),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7A4E1A),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(150, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("Check price", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13)),
                            const SizedBox(width: 6),
                            const Icon(Icons.double_arrow_rounded, size: 12, color: Colors.white),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _buildCircularFamilyIllustration(),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),

        // Promo badging horizontal scroll row
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildPromoBadgeCard(
                icon: const Icon(Icons.percent_outlined, color: Color(0xFFD1AA68), size: 18),
                title: "No GST",
                desc: "on premiums",
              ),
              const SizedBox(width: 10),
              _buildPromoBadgeCard(
                icon: const Icon(Icons.credit_card_outlined, color: Color(0xFFD1AA68), size: 18),
                title: "20 min",
                desc: "cashless claims",
              ),
              const SizedBox(width: 10),
              _buildPromoBadgeCard(
                icon: const Icon(Icons.local_hospital_outlined, color: Colors.blue, size: 18),
                title: "12,000+",
                desc: "network hospitals",
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),

        // Aurel health plans header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Aurel health plans",
                style: GoogleFonts.outfit(
                  color: const Color(0xFF7A4E1A),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Comparing Gold and Suraksha plans side-by-side.")),
                  );
                },
                child: Text(
                  "Compare plans",
                  style: GoogleFonts.outfit(
                    color: const Color(0xFF8A8F96),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Plan Cards horizontal carousel
        SizedBox(
          height: 210,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              // Gold Card
              _buildPlanCard(
                context,
                state,
                planName: "GOLD",
                color: const Color(0xFF7A4E1A),
                borderColor: const Color(0xFFE8CB8F),
                badge: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Color(0xFFF2F2F2), shape: BoxShape.circle),
                  child: const Icon(Icons.workspace_premium, color: Color(0xFFD1AA68), size: 16),
                ),
                benefits: [
                  "No limit on room rent",
                  "100% hospital bill covered",
                  "200% guaranteed bonus",
                ],
              ),
              const SizedBox(width: 14),

              // Suraksha Card
              _buildPlanCard(
                context,
                state,
                planName: "SURAKSHA",
                color: const Color(0xFF7A4E1A),
                borderColor: const Color(0xFFD9D9D9),
                badge: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Color(0xFFF2F2F2), shape: BoxShape.circle),
                  child: const Icon(Icons.shield, color: Colors.blueAccent, size: 16),
                ),
                benefits: [
                  "Limit up to ₹5,000 room rent",
                  "90% hospital bill covered",
                  "Basic claim bonus protection",
                ],
                isGold: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // "More benefits, less price" header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "More benefits, less price",
            style: GoogleFonts.outfit(
              color: const Color(0xFF7A4E1A),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Comparison Grid Table
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildComparisonTable(),
        ),
        const SizedBox(height: 32),

        // Hospitals near you
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Hospitals near you",
                style: GoogleFonts.outfit(
                  color: const Color(0xFF7A4E1A),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F2F2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "Cashless",
                  style: GoogleFonts.outfit(
                    color: const Color(0xFFD1AA68),
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Hospital list container
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFD9D9D9)),
            ),
            child: Column(
              children: [
                _buildGarageRow("Shreeji hospital", "1.21 km"),
                const Divider(height: 1, color: Color(0xFFF2F2F2)),
                _buildGarageRow("Care multispeciality hospital", "1.28 km"),
                const Divider(height: 1, color: Color(0xFFF2F2F2)),
                _buildGarageRow("Sanjivani hospital", "4.20 km"),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(9)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "12,000 more",
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFD1AA68),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Displaying 12,000+ cashless network hospitals nationwide.")),
                          );
                        },
                        child: Row(
                          children: [
                            Text(
                              "Search hospitals",
                              style: GoogleFonts.outfit(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFD1AA68),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.chevron_right, size: 14, color: Color(0xFFD1AA68)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Pay ₹0 bills banner
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFF2F2F2), width: 1.0),
            ),
            alignment: Alignment.center,
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.outfit(color: const Color(0xFF7A4E1A), fontSize: 11, fontWeight: FontWeight.bold),
                children: const [
                  TextSpan(text: "Pay "),
                  TextSpan(text: "₹0", style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFA97733))),
                  TextSpan(text: " bills at these hospitals with "),
                  TextSpan(text: "Aurel", style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFD1AA68))),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),

        // "Aurel cares for you" header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Aurel cares for you",
                style: GoogleFonts.outfit(
                  color: const Color(0xFF7A4E1A),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Get free additional health benefits",
                style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Care grid
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildCaresGrid(),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Included with GOLD",
            style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 10.5, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 32),

        // Trusted by 2L+ people
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Trusted by 2L+ people",
            style: GoogleFonts.outfit(
              color: const Color(0xFF7A4E1A),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Video Play Review Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildVideoReviewCard(),
        ),
        const SizedBox(height: 16),

        // Customer Reviews horizontal scroll
        SizedBox(
          height: 130,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildReviewCard(
                text: "Pre-OP claim approval and post-op clearance in 1 hour. Aurel is a different class altogether!",
                name: "Deb Pramanik",
                date: "Feb 2026",
              ),
              const SizedBox(width: 12),
              _buildReviewCard(
                text: "Cashless settlement completed smoothly in 15 minutes. Best support experience ever!",
                name: "Amit Sharma",
                date: "Jan 2026",
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // dots
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 14, height: 4, decoration: BoxDecoration(color: const Color(0xFF7A4E1A), borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 3),
              Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle)),
              const SizedBox(width: 3),
              Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle)),
            ],
          ),
        ),
        const SizedBox(height: 36),

        // Footer Registry
        Center(
          child: Column(
            children: [
              Text(
                "Aurel General Insurance",
                style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 11, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                "CIN: U66000KA2016PLC148551",
                style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 9, fontWeight: FontWeight.bold),
              ),
              Text(
                "IRDAI registration no - 155",
                style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  // Active Health Policy details Card
  Widget _buildActiveHealthCard(AppState state, NumberFormat currencyFormatter) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD1AA68), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.verified_user, color: Color(0xFFD1AA68), size: 22),
              SizedBox(width: 8),
              Text("Health Protect Active", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFD1AA68))),
            ],
          ),
          const Divider(height: 16, color: Color(0xFFF2F2F2)),
          _buildPolicyDetailRow("Policy Name", state.insurancePlanName),
          const SizedBox(height: 4),
          _buildPolicyDetailRow("Sum Insured Cover", currencyFormatter.format(state.insuranceCoverAmount)),
          const SizedBox(height: 4),
          _buildPolicyDetailRow("Premium Paid", "${currencyFormatter.format(state.insurancePremiumPaid)} / yr"),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    state.cancelInsurance();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Health Insurance policy cancelled successfully.")),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: const Text("CANCEL PLAN", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Downloading health certificate PDF..."), backgroundColor: Color(0xFFD1AA68)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD1AA68),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    elevation: 0,
                  ),
                  child: const Text("DOWNLOAD COPY", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBadgeCard({required Widget icon, required String title, required String desc}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: GoogleFonts.outfit(fontSize: 10.5, fontWeight: FontWeight.w900, color: const Color(0xFFD1AA68)),
              ),
              Text(
                desc,
                style: GoogleFonts.outfit(fontSize: 9, color: const Color(0xFF8A8F96), fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(
    BuildContext context,
    AppState state, {
    required String planName,
    required Color color,
    required Color borderColor,
    required Widget badge,
    required List<String> benefits,
    bool isGold = true,
  }) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              badge,
              const SizedBox(width: 8),
              Text(
                planName,
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // bullet rows
          Column(
            children: benefits
                .map((b) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check, color: Color(0xFFD1AA68), size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              b,
                              style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.9), fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Benefits list of $planName: Room covers, cashless settlements & maternity logs.")),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.12),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 36),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("View benefits", style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    _showHealthEstimatorSheet(context, state);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFD1AA68),
                    minimumSize: const Size(0, 36),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("Check price", style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Comparison Grid
  Widget _buildComparisonTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: Column(
        children: [
          // Header Row
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            decoration: const BoxDecoration(
              color: Color(0xFFF2F2F2),
              borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Aurel Logo
                Row(
                  children: [
                    const AurelLogo(size: 28),
                    const SizedBox(width: 4),
                    Text("Aurel", style: GoogleFonts.outfit(fontWeight: FontWeight.w900, color: const Color(0xFFD1AA68), fontSize: 12.5)),
                  ],
                ),
                Text("Others", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF8A8F96), fontSize: 12)),
              ],
            ),
          ),
          // Subheader row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Starts at ₹522/mo", style: GoogleFonts.outfit(color: const Color(0xFFD1AA68), fontWeight: FontWeight.bold, fontSize: 11)),
                Text("40% costlier", style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontWeight: FontWeight.bold, fontSize: 11)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF2F2F2)),

          // Rows
          _buildComparisonRow("Zero", "Co-pay", "Fixed", "Co-pay"),
          const Divider(height: 1, color: Color(0xFFF2F2F2)),
          _buildComparisonRow("No", "Commission", "Up to 40%", "Commission"),
          const Divider(height: 1, color: Color(0xFFF2F2F2)),
          _buildComparisonRow("No limit for", "Single AC room", "Has limit on", "Room rent"),

          // view more link
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Comparing OPD limits, loading checks, and claim ratios.")),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("View more", style: GoogleFonts.outfit(color: const Color(0xFFD1AA68), fontSize: 11.5, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right, size: 14, color: Color(0xFFD1AA68)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(String AurelBold, String AurelLight, String othersBold, String othersLight) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text("$AurelBold ", style: GoogleFonts.outfit(color: const Color(0xFFD1AA68), fontWeight: FontWeight.w900, fontSize: 11)),
              Text(AurelLight, style: GoogleFonts.outfit(color: const Color(0xFFD1AA68), fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
          Row(
            children: [
              Text("$othersBold ", style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontWeight: FontWeight.bold, fontSize: 11)),
              Text(othersLight, style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontWeight: FontWeight.w500, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  // Cares grid
  Widget _buildCaresGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.5,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: [
        _buildCareTile("Health", "check-up", _buildCheckupIllustration(), () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Scheduling diagnostic home blood collection checkup.")));
        }),
        _buildCareTile("Talk to a", "doctor", _buildDoctorAvatarIllustration(), () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Connecting to active doctor video consultation...")));
        }),
        _buildCareTile("Talk to a", "psychologist", _buildPsychIllustration(), () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Scheduling private therapy consult...")));
        }),
        _buildCareTile("Talk to a", "nutritionist", _buildNutriIllustration(), () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Opening nutrition diet logging charts...")));
        }),
      ],
    );
  }

  Widget _buildCareTile(String firstLine, String boldLine, Widget illustration, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFD9D9D9)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(firstLine, style: GoogleFonts.outfit(fontSize: 10.5, color: const Color(0xFF8A8F96), fontWeight: FontWeight.bold)),
                  Text(boldLine, style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFFD1AA68), fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(color: Color(0xFF7A4E1A), shape: BoxShape.circle),
                    child: const Icon(Icons.chevron_right, size: 10, color: Colors.white),
                  ),
                ],
              ),
            ),
            illustration,
          ],
        ),
      ),
    );
  }

  // Video card
  Widget _buildVideoReviewCard() {
    return Container(
      width: double.infinity,
      height: 150,
      decoration: BoxDecoration(
        color: const Color(0xFF7A4E1A),
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Color(0xFF7A4E1A), Color(0xFF7A4E1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Woman portrait silhouette backdrop
          Positioned(
            right: 10,
            bottom: 0,
            top: 0,
            child: Icon(Icons.person, color: Colors.white.withOpacity(0.08), size: 130),
          ),
          // Heading / Play logo
          Positioned(
            left: 16,
            top: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(color: Color(0xFFD1AA68), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "Aurel HEALTH INSURANCE",
                      style: GoogleFonts.outfit(color: const Color(0xFFD1AA68), fontSize: 9.5, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  "HONEST\nINSURANCE REVIEW",
                  style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, height: 1.15),
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: Text(
              "\"This company will provide you all the support I feel...\"",
              style: GoogleFonts.outfit(color: Colors.white70, fontSize: 9.5, fontStyle: FontStyle.italic),
            ),
          ),
          // Play Button
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const Icon(Icons.play_arrow, color: Color(0xFF7A4E1A), size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard({required String text, required String name, required String date}) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: const Color(0xFFD1AA68), borderRadius: BorderRadius.circular(3)),
                alignment: Alignment.center,
                child: const Text("n", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, height: 1.0)),
              ),
              const SizedBox(width: 4),
              Text("Aurel", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFFD1AA68), fontSize: 12)),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFF7A4E1A), height: 1.25),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: GoogleFonts.outfit(fontSize: 9.5, fontWeight: FontWeight.bold, color: const Color(0xFF8A8F96)),
              ),
              Text(
                date,
                style: GoogleFonts.outfit(fontSize: 9, color: const Color(0xFF8A8F96), fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // --- ESTIMATOR SHEET & DIALOGS ---
  // ==========================================

  // Interactive Health premium estimator bottom sheet calculator
  void _showHealthEstimatorSheet(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            double calculatedPremium = _calculateHealthPremium();
            double coverValue = _coverOptions[_coverAmountIndex.round()];
            final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Health Premium Estimator", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFFD1AA68))),
                            const Text("Adjust details to customize your quote", style: TextStyle(color: Colors.grey, fontSize: 10)),
                          ],
                        ),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Estimator Result Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F2),
                        border: Border.all(color: const Color(0xFFD9D9D9)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Estimated Annual Premium", style: TextStyle(color: Colors.grey, fontSize: 11)),
                              Text(currencyFormatter.format(calculatedPremium), style: GoogleFonts.outfit(color: const Color(0xFF7A4E1A), fontWeight: FontWeight.w900, fontSize: 18)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Sum Insured Cover Limit", style: TextStyle(color: Colors.grey, fontSize: 11)),
                              Text(currencyFormatter.format(coverValue), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFFD1AA68))),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Cover Slider
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Coverage Amount", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFFD1AA68))),
                        Text(_coverLabels[_coverAmountIndex.round()], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF7A4E1A))),
                      ],
                    ),
                    Slider(
                      value: _coverAmountIndex,
                      min: 0,
                      max: 5,
                      divisions: 5,
                      activeColor: const Color(0xFF7A4E1A),
                      onChanged: (val) {
                        setModalState(() {
                          _coverAmountIndex = val;
                        });
                      },
                    ),

                    // Age Slider
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Age of Eldest Member", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFFD1AA68))),
                        Text("${_age.round()} Years", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF7A4E1A))),
                      ],
                    ),
                    Slider(
                      value: _age,
                      min: 18,
                      max: 75,
                      divisions: 57,
                      activeColor: const Color(0xFF7A4E1A),
                      onChanged: (val) {
                        setModalState(() {
                          _age = val;
                        });
                      },
                    ),
                    const SizedBox(height: 10),

                    // Family Setup
                    const Text("Family Coverage Option", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFFD1AA68))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setModalState(() => _familySetup = 'Individual'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _familySetup == 'Individual' ? const Color(0xFFF2F2F2) : Colors.white,
                                border: Border.all(color: _familySetup == 'Individual' ? const Color(0xFF7A4E1A) : const Color(0xFFD9D9D9)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: const Text("Individual", style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () => setModalState(() => _familySetup = 'Couple'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _familySetup == 'Couple' ? const Color(0xFFF2F2F2) : Colors.white,
                                border: Border.all(color: _familySetup == 'Couple' ? const Color(0xFF7A4E1A) : const Color(0xFFD9D9D9)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: const Text("Couple", style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () => setModalState(() => _familySetup = 'Family'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _familySetup == 'Family' ? const Color(0xFFF2F2F2) : Colors.white,
                                border: Border.all(color: _familySetup == 'Family' ? const Color(0xFF7A4E1A) : const Color(0xFFD9D9D9)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: const Text("Family", style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    ElevatedButton(
                      onPressed: () {
                        if (state.upiWalletBalance >= calculatedPremium) {
                          state.purchaseInsurance(
                            _familySetup == 'Individual' ? "Aurel Protect Individual" : "Aurel Protect Multi-Member Plan",
                            coverValue,
                            calculatedPremium,
                          );
                          Navigator.pop(context);
                          setState(() {}); // refresh screen
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Health Insurance policy purchased successfully! Family covered."),
                              backgroundColor: Color(0xFFD1AA68),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Insufficient wallet balance to pay premium!"), backgroundColor: Colors.red),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD1AA68),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("PROCEED & SECURE HEALTH", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ==========================================
  // --- VECTOR ILLUSTRATIONS DRAWINGS ---
  // ==========================================

  Widget _buildCircularFamilyIllustration() {
    return SizedBox(
      width: 100,
      height: 90,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Circle frame
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.blue[50],
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFF2F2F2), width: 2.0),
            ),
          ),
          // Family Stacked
          Positioned(
            bottom: 4,
            child: SizedBox(
              width: 80,
              height: 60,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  // Father
                  Positioned(
                    left: 10,
                    child: Container(
                      width: 26,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.blue[200],
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                      alignment: Alignment.topCenter,
                      child: const Icon(Icons.face, size: 16, color: Colors.blue),
                    ),
                  ),
                  // Mother
                  Positioned(
                    right: 10,
                    child: Container(
                      width: 24,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.pink[200],
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                      alignment: Alignment.topCenter,
                      child: const Icon(Icons.face_3, size: 15, color: Colors.pink),
                    ),
                  ),
                  // Child
                  Positioned(
                    left: 30,
                    child: Container(
                      width: 20,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.orange[200],
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                      alignment: Alignment.topCenter,
                      child: const Icon(Icons.child_care, size: 12, color: Colors.orange),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckupIllustration() {
    return SizedBox(
      width: 48,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 26,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.blueGrey, width: 1.2),
              borderRadius: BorderRadius.circular(2),
            ),
            padding: const EdgeInsets.all(2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(width: 16, height: 2, color: Colors.blueGrey[200]),
                Container(width: 16, height: 2, color: Colors.blueGrey[200]),
                Container(width: 16, height: 2, color: Colors.blueGrey[200]),
              ],
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(1.5),
              decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
              child: const Icon(Icons.science_outlined, color: Colors.white, size: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorAvatarIllustration() {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.blue[50],
        shape: BoxShape.circle,
        border: Border.all(color: Colors.blueAccent, width: 1.2),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.local_hospital_outlined, color: Colors.blueAccent, size: 20),
    );
  }

  Widget _buildPsychIllustration() {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.purple[50],
        shape: BoxShape.circle,
        border: Border.all(color: Colors.purple, width: 1.2),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.forum_outlined, color: Colors.purple, size: 20),
    );
  }

  Widget _buildNutriIllustration() {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.green[50],
        shape: BoxShape.circle,
        border: Border.all(color: Colors.green, width: 1.2),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.restaurant_menu, color: Colors.green, size: 18),
    );
  }

  // Remaining visual blocks
  Widget _buildCarScooterIllustration() {
    return SizedBox(
      width: 130,
      height: 90,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Positioned(
            right: 15,
            top: 10,
            child: Container(
              width: 54,
              height: 54,
              decoration: const BoxDecoration(color: Color(0xFFF2F2F2), shape: BoxShape.circle),
            ),
          ),
          Positioned(
            left: 10,
            bottom: 12,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Colors.blueAccent,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(5),
                      bottomLeft: Radius.circular(6),
                      bottomRight: Radius.circular(6),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -5,
                  left: 3,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.2),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -5,
                  right: 3,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.2),
                    ),
                  ),
                ),
                Positioned(
                  top: -10,
                  left: 5,
                  child: Container(width: 2.5, height: 14, color: Colors.grey[700]),
                ),
                Positioned(
                  top: -12,
                  left: 1,
                  child: Container(width: 8, height: 3, color: Colors.grey[800]),
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            bottom: 6,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 74,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: const Color(0xFFD9D9D9), width: 1.0),
                    boxShadow: const [BoxShadow(color: Color(0x0F8A8F96), blurRadius: 3)],
                  ),
                ),
                Positioned(
                  top: -10,
                  left: 14,
                  child: Container(
                    width: 40,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFD9D9D9), width: 1.0),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                    ),
                  ),
                ),
                Positioned(
                  top: -8,
                  left: 18,
                  child: Container(
                    width: 32,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -7,
                  left: 10,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -7,
                  right: 10,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 46,
            top: 15,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F2),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFD1AA68), width: 1.2),
              ),
              child: const Icon(Icons.verified, color: Color(0xFFD1AA68), size: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTowTruckIllustration() {
    return SizedBox(
      width: 24,
      height: 20,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 18,
            height: 9,
            decoration: BoxDecoration(
              color: Colors.blueGrey,
              borderRadius: BorderRadius.circular(1),
              border: Border.all(color: const Color(0xFFD1AA68), width: 1.0),
            ),
          ),
          Positioned(
            left: 1,
            bottom: 6,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFD1AA68), width: 1.0),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(1.5)),
              ),
            ),
          ),
          Positioned(
            bottom: -3,
            left: 3,
            child: Container(width: 5, height: 5, decoration: const BoxDecoration(color: Color(0xFFD1AA68), shape: BoxShape.circle)),
          ),
          Positioned(
            bottom: -3,
            right: 3,
            child: Container(width: 5, height: 5, decoration: const BoxDecoration(color: Color(0xFFD1AA68), shape: BoxShape.circle)),
          ),
          Positioned(
            right: -2,
            top: 2,
            child: Transform.rotate(
              angle: -0.5,
              child: Container(width: 10, height: 2.2, color: const Color(0xFFD1AA68)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManWithPhoneIllustration() {
    return SizedBox(
      width: 80,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: 0,
            bottom: 4,
            child: Container(
              width: 50,
              height: 20,
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(3)),
              child: const Center(child: Text("🚗💥", style: TextStyle(fontSize: 12))),
            ),
          ),
          Positioned(
            left: 2,
            bottom: 0,
            child: Container(
              width: 24,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
              alignment: Alignment.topCenter,
              child: const Icon(Icons.person, size: 18, color: Colors.blue),
            ),
          ),
          Positioned(
            left: 14,
            bottom: 8,
            child: Container(
              width: 10,
              height: 18,
              decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(1.5)),
              alignment: Alignment.center,
              child: Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(color: Color(0xFFD1AA68), shape: BoxShape.circle),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitDocsIllustration() {
    return SizedBox(
      width: 80,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 28,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border.all(color: const Color(0xFFD9D9D9), width: 1.2),
              borderRadius: BorderRadius.circular(3),
            ),
            padding: const EdgeInsets.all(3),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(width: 18, height: 3, color: Colors.grey[300]),
                Container(width: 18, height: 3, color: Colors.grey[300]),
                Container(width: 18, height: 3, color: Colors.grey[300]),
              ],
            ),
          ),
          Positioned(
            bottom: 6,
            right: 18,
            child: Container(
              padding: const EdgeInsets.all(1.5),
              decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
              child: const Icon(Icons.check, color: Colors.white, size: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGarageIllustration() {
    return SizedBox(
      width: 80,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(Icons.map_outlined, color: Colors.blueGrey, size: 36),
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
            child: const Icon(Icons.location_on, color: Colors.white, size: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyIllustration() {
    return SizedBox(
      width: 120,
      height: 56,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 20,
            child: Container(
              width: 30,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              alignment: Alignment.topCenter,
              child: const Icon(Icons.face, size: 20, color: Colors.blue),
            ),
          ),
          Positioned(
            right: 20,
            child: Container(
              width: 28,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.pink[100],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              alignment: Alignment.topCenter,
              child: const Icon(Icons.face_3, size: 18, color: Colors.pink),
            ),
          ),
          Positioned(
            left: 46,
            child: Container(
              width: 22,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              alignment: Alignment.topCenter,
              child: const Icon(Icons.child_care, size: 14, color: Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPolicyDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
      ],
    );
  }
}

