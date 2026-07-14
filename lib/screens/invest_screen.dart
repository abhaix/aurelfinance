import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import '../main.dart';
import '../models/app_state.dart';
import '../widgets/aurel_logo.dart';

class InvestScreen extends StatefulWidget {
  const InvestScreen({super.key});

  @override
  State<InvestScreen> createState() => _InvestScreenState();
}

class _InvestScreenState extends State<InvestScreen> {
  // --- Text Controllers for Gold Trading in Bottom Sheet ---
  final _goldRupeesController = TextEditingController();
  final _goldGramsController = TextEditingController();

  // Mock Funds List
  final List<Map<String, dynamic>> _mockFunds = [
    {
      'name': 'Nifty India Manufacturing Index Fund',
      'category': 'Equity: Sectoral / Manufacturing',
      'returns3Y': '+21.13%',
      'returns1Y': '+28.4%',
      'expenseRatio': '0.06%',
      'expectedReturn': 21.13,
    },
    {
      'name': 'Nifty Midcap 150 Index Fund',
      'category': 'Equity: Mid Cap Index',
      'returns3Y': '+20.44%',
      'returns1Y': '+29.2%',
      'expenseRatio': '0.08%',
      'expectedReturn': 20.44,
    },
    {
      'name': 'Nifty Next 50 Index Fund',
      'category': 'Equity: Large Cap Index',
      'returns3Y': '+18.60%',
      'returns1Y': '+24.5%',
      'expenseRatio': '0.07%',
      'expectedReturn': 18.60,
    },
    {
      'name': 'Aurel Nifty 50 Index Fund',
      'category': 'Equity: Large Cap',
      'returns3Y': '+18.20%',
      'returns1Y': '+26.4%',
      'expenseRatio': '0.06%',
      'expectedReturn': 18.20,
    },
    {
      'name': 'Aurel Nasdaq 100 Fund of Fund',
      'category': 'Equity: International FoF',
      'returns3Y': '+21.50%',
      'returns1Y': '+32.8%',
      'expenseRatio': '0.12%',
      'expectedReturn': 21.50,
    },
  ];

  @override
  void dispose() {
    _goldRupeesController.dispose();
    _goldGramsController.dispose();
    super.dispose();
  }

  // --- SIP Formula ---
  double _calculateSIPFutureValue(double monthly, double annualRate, int years) {
    double monthlyRate = (annualRate / 12) / 100;
    int months = years * 12;
    if (monthlyRate == 0) return monthly * months;
    return monthly * ((pow(1 + monthlyRate, months) - 1) / monthlyRate) * (1 + monthlyRate);
  }

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- TOP HEADER BLOCK (Soft Tinted Background) ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 24, bottom: 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFF2F2F2), Color(0xFFF2F2F2)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Stylized Aurel logo
                        const AurelLogo(size: 40),
                        const SizedBox(width: 8),
                        Text(
                          'Aurel',
                          style: GoogleFonts.outfit(
                            color: const Color(0xFFD1AA68), // Aurel Gold
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 56,
                              height: 2.2,
                              color: const Color(0xFFE8CB8F),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              'MUTUAL FUND',
                              style: GoogleFonts.outfit(
                                color: const Color(0xFFD1AA68),
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Header Titles
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "We'll help you get started",
                          style: GoogleFonts.outfit(
                            color: const Color(0xFF8A8F96),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "How much to invest?",
                          style: GoogleFonts.outfit(
                            color: const Color(0xFF7A4E1A),
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header Badges Row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        _buildHeaderBadge(
                          icon: const Icon(Icons.bolt, color: Color(0xFF7A4E1A), size: 14),
                          label: "Just 3 steps",
                        ),
                        const SizedBox(width: 12),
                        _buildHeaderBadge(
                          icon: const Text("₹", style: TextStyle(color: Color(0xFF7A4E1A), fontWeight: FontWeight.bold, fontSize: 11)),
                          label: "Start with just ₹100",
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Onboarding Stepper Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildOnboardingCard(context, state),
                  ),
                ],
              ),
            ),

            // --- MAIN CONTENT AREA ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Highest return funds header
                  Text(
                    "Highest return funds",
                    style: GoogleFonts.outfit(
                      color: const Color(0xFF7A4E1A),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Horizontal Cards Carousel
                  SizedBox(
                    height: 140,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _buildHighestReturnCard(
                          context,
                          state,
                          title: "Nifty India\nManufacturing I...",
                          fundName: "Nifty India Manufacturing Index Fund",
                          returns: "+21.13%",
                          estReturn: 21.13,
                        ),
                        const SizedBox(width: 14),
                        _buildHighestReturnCard(
                          context,
                          state,
                          title: "Nifty Midcap 150\nIndex Fund",
                          fundName: "Nifty Midcap 150 Index Fund",
                          returns: "+20.44%",
                          estReturn: 20.44,
                        ),
                        const SizedBox(width: 14),
                        _buildHighestReturnCard(
                          context,
                          state,
                          title: "Nifty Next 50\nIndex Fund",
                          fundName: "Nifty Next 50 Index Fund",
                          returns: "+18.60%",
                          estReturn: 18.60,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Fund Categories Header
                  Text(
                    "Fund categories",
                    style: GoogleFonts.outfit(
                      color: const Color(0xFF7A4E1A),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Categories Grid
                  _buildCategoriesGrid(context, state),
                  const SizedBox(height: 24),

                  // Explore all funds button
                  InkWell(
                    onTap: () => _showAllFundsSheet(context, state),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Explore all funds",
                            style: GoogleFonts.outfit(
                              color: const Color(0xFFD1AA68),
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 14, color: Color(0xFFD1AA68)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Explore More Section
                  Text(
                    "Explore more",
                    style: GoogleFonts.outfit(
                      color: const Color(0xFF7A4E1A),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Digital Gold Card
                  _buildGoldCard(context, state),
                  const SizedBox(height: 36),

                  // SEBI Registered Financial Advisor consultation bookings
                  _buildAdvisorSection(context, state),
                  const SizedBox(height: 36),

                  // Sponsored Products Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Sponsored products",
                        style: GoogleFonts.outfit(
                          color: const Color(0xFF7A4E1A),
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      // Carousel Indicator
                      Row(
                        children: [
                          Container(width: 10, height: 4, decoration: BoxDecoration(color: const Color(0xFFD1AA68), borderRadius: BorderRadius.circular(2))),
                          const SizedBox(width: 3),
                          Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle)),
                          const SizedBox(width: 3),
                          Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle)),
                          const SizedBox(width: 3),
                          Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // BigBasket slide
                  _buildBigBasketCard(context, state),
                  const SizedBox(height: 36),

                  // Why invest with Aurel (Centered Header)
                  Center(
                    child: Text(
                      "Why invest with Aurel?",
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF8A8F96),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Three cards row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildWhyInvestCard(
                        "Fastest\nredemption",
                        _buildRedemptionIllustration(),
                      ),
                      _buildWhyInvestCard(
                        "3:00 PM\nadvantage",
                        _buildAdvantageIllustration(),
                      ),
                      _buildWhyInvestCard(
                        "Zero\ncommission",
                        const Icon(Icons.percent_rounded, color: Color(0xFFD1AA68), size: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Security notice
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        "Aurel provides top-tier financial security to ensure your money is safe!",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          color: const Color(0xFF8A8F96),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Regulator trust badges row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // SEBI Column
                      Column(
                        children: [
                          Text(
                            "Mutual fund regulator",
                            style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF2F2F2),
                              border: Border.all(color: Colors.blue[300]!, width: 1.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "SEBI",
                              style: GoogleFonts.outfit(
                                color: const Color(0xFF7A4E1A),
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Augmont Column
                      Column(
                        children: [
                          Text(
                            "Gold partner",
                            style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Swapped for Custom Aurel Gold Logo
                              SizedBox(height: 18, child: buildAurelGoldLogo()),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildAurelGoldLogo() {
    return const AurelLogo(size: 32);
  }

  // --- HEADER BADGE WIDGET ---
  Widget _buildHeaderBadge({required Widget icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: const Color(0xFF7A4E1A),
              fontWeight: FontWeight.bold,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }

  // --- STEPPER ONBOARDING CARD ---
  Widget _buildOnboardingCard(BuildContext context, AppState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Row of Stepper Steps
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStepItem(
                isActive: true,
                icon: const Icon(Icons.access_time_filled, color: Color(0xFFE8CB8F), size: 16),
                title: "Learn about\nfunds",
              ),
              Expanded(child: _buildDottedConnector()),
              _buildStepItem(
                isActive: false,
                icon: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF8A8F96), width: 1.5),
                  ),
                ),
                title: "Setup your\naccount",
              ),
              Expanded(child: _buildDottedConnector()),
              _buildStepItem(
                isActive: false,
                icon: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF8A8F96), width: 1.5),
                  ),
                ),
                title: "Start\ninvesting",
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Start now Button
          ElevatedButton(
            onPressed: () => _showKYCOnboardingSheet(context, state),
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
                Text(
                  "Start now",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.double_arrow_rounded, size: 14, color: Colors.white),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Rewards Promo
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: const BoxDecoration(
                  color: Color(0xFFF2F2F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.local_offer, color: Color(0xFFD1AA68), size: 10),
              ),
              const SizedBox(width: 4),
              RichText(
                text: TextSpan(
                  style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 11, fontWeight: FontWeight.bold),
                  children: const [
                    TextSpan(text: "Get up to "),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Icon(Icons.monetization_on, color: Color(0xFFE8CB8F), size: 12),
                    ),
                    TextSpan(text: " 2,500 on paying via Aurel UPI"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem({required bool isActive, required Widget icon, required String title}) {
    return SizedBox(
      width: 74,
      child: Column(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: isActive ? const Color(0xFFF2F2F2) : const Color(0xFFF2F2F2),
            child: icon,
          ),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              color: isActive ? const Color(0xFF7A4E1A) : const Color(0xFF8A8F96),
              fontSize: 9.5,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.bold,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDottedConnector() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          6,
          (index) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            width: 3.5,
            height: 1.5,
            color: const Color(0xFFD9D9D9),
          ),
        ),
      ),
    );
  }

  // --- HIGHEST RETURN CARD WIDGET ---
  Widget _buildHighestReturnCard(
    BuildContext context,
    AppState state, {
    required String title,
    required String fundName,
    required String returns,
    required double estReturn,
  }) {
    return InkWell(
      onTap: () => _showSIPSetupSheet(context, state, fundName, estReturn),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 154,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD9D9D9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.outfit(
                  color: const Color(0xFF7A4E1A),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  height: 1.2,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "3Y returns",
                  style: GoogleFonts.outfit(
                    color: const Color(0xFF8A8F96),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      returns,
                      style: GoogleFonts.outfit(
                        color: const Color(0xFFD1AA68),
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 14, color: Color(0xFF8A8F96)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- CATEGORIES GRID WIDGET ---
  Widget _buildCategoriesGrid(BuildContext context, AppState state) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      childAspectRatio: 0.9,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildCategoryTile(
          context,
          state,
          label: "Large cap",
          color: const Color(0xFFF2F2F2),
          iconWidget: _buildSkyscraperIllustration(),
        ),
        _buildCategoryTile(
          context,
          state,
          label: "Mid cap",
          color: const Color(0xFFF2F2F2),
          iconWidget: _buildStorefrontIllustration(),
        ),
        _buildCategoryTile(
          context,
          state,
          label: "Multi cap",
          color: const Color(0xFFF2F2F2),
          iconWidget: _buildPieChartIllustration(),
        ),
        _buildCategoryTile(
          context,
          state,
          label: "Index",
          color: const Color(0xFFF2F2F2),
          iconWidget: _buildTrendIllustration(),
        ),
        _buildCategoryTile(
          context,
          state,
          label: "Sectoral",
          color: const Color(0xFFF2F2F2),
          iconWidget: _buildFactoryIllustration(),
        ),
        _buildCategoryTile(
          context,
          state,
          label: "Tax saver",
          color: const Color(0xFFF2F2F2),
          iconWidget: _buildDocumentIllustration(),
        ),
      ],
    );
  }

  Widget _buildCategoryTile(BuildContext context, AppState state, {required String label, required Color color, required Widget iconWidget}) {
    return InkWell(
      onTap: () => _showAllFundsSheet(context, state, categoryFilter: label),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: iconWidget,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              color: const Color(0xFF7A4E1A),
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // --- EXPLORE MORE (GOLD CARD) ---
  Widget _buildGoldCard(BuildContext context, AppState state) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: ListTile(
        onTap: () => _showGoldTradingSheet(context, state),
        leading: _buildGoldBarsIllustration(),
        title: Text(
          "Digital Gold",
          style: GoogleFonts.outfit(
            color: const Color(0xFF7A4E1A),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF8A8F96)),
      ),
    );
  }

  // --- SPONSORED BIGBASKET CARD ---
  Widget _buildBigBasketCard(BuildContext context, AppState state) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: Row(
        children: [
          // Left coupon block
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: const Color(0xFFD1AA68), // lime green
              borderRadius: BorderRadius.circular(8),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // apples/grocery icons custom drawn
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(width: 22, height: 22, decoration: const BoxDecoration(color: Color(0x30F2F2F2), shape: BoxShape.circle)),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(width: 32, height: 32, decoration: const BoxDecoration(color: Color(0x20F2F2F2), shape: BoxShape.circle)),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Flat",
                      style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                    Text(
                      "₹125",
                      style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18, height: 1.0),
                    ),
                    Text(
                      "OFF",
                      style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),

          // Right text details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // bigbasket tiny logo box
                    Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text("bb", style: TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "BigBasket",
                      style: GoogleFonts.outfit(color: const Color(0xFF8A8F96), fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  "Enjoy flat ₹125 off your grocery bill!",
                  style: GoogleFonts.outfit(
                    color: const Color(0xFF7A4E1A),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () {
                    state.earnCoins(50);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Discount Code BBNAV125 copied! +50 reward coins added!"),
                        backgroundColor: Color(0xFFD1AA68),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Text(
                        "Claim Discount",
                        style: GoogleFonts.outfit(
                          color: const Color(0xFFD1AA68),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.chevron_right, size: 12, color: Color(0xFFD1AA68)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WHY INVEST CARD ---
  Widget _buildWhyInvestCard(String title, Widget icon) {
    return Container(
      width: 100,
      height: 96,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF2F2F2), width: 1.2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              color: const Color(0xFFD1AA68),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  // --- CUSTOM VECTOR ILLUSTRATIONS ---

  Widget _buildSkyscraperIllustration() {
    return SizedBox(
      width: 32,
      height: 32,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 2,
            child: Container(
              width: 8,
              height: 18,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFD1AA68), width: 1.5),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          Positioned(
            left: 11,
            child: Container(
              width: 10,
              height: 26,
              decoration: BoxDecoration(
                color: const Color(0xFFE8CB8F),
                border: Border.all(color: const Color(0xFFD1AA68), width: 1.5),
                borderRadius: BorderRadius.circular(1),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Container(width: 4, height: 2, color: Colors.white),
                  Container(width: 4, height: 2, color: Colors.white),
                  Container(width: 4, height: 2, color: Colors.white),
                ],
              ),
            ),
          ),
          Positioned(
            right: 2,
            child: Container(
              width: 8,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFD1AA68), width: 1.5),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStorefrontIllustration() {
    return SizedBox(
      width: 32,
      height: 32,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 24,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFD1AA68), width: 1.5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Positioned(
            top: 4,
            child: Container(
              width: 26,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFE8CB8F),
                border: Border.all(color: const Color(0xFFD1AA68), width: 1.5),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              width: 6,
              height: 10,
              decoration: const BoxDecoration(
                color: Color(0xFFD1AA68),
                borderRadius: BorderRadius.vertical(top: Radius.circular(2)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChartIllustration() {
    return SizedBox(
      width: 30,
      height: 30,
      child: CustomPaint(
        painter: CustomPieChartPainter(),
      ),
    );
  }

  Widget _buildTrendIllustration() {
    return SizedBox(
      width: 32,
      height: 32,
      child: CustomPaint(
        size: const Size(32, 32),
        painter: TrendLinePainter(),
      ),
    );
  }

  Widget _buildFactoryIllustration() {
    return SizedBox(
      width: 32,
      height: 32,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 26,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFD1AA68), width: 1.5),
            ),
            child: CustomPaint(
              painter: FactoryRoofPainter(),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 12,
            child: Container(
              width: 5,
              height: 12,
              decoration: BoxDecoration(
                color: const Color(0xFFE8CB8F),
                border: Border.all(color: const Color(0xFFD1AA68), width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentIllustration() {
    return SizedBox(
      width: 32,
      height: 32,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 20,
            height: 25,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFD1AA68), width: 1.5),
              borderRadius: BorderRadius.circular(2),
            ),
            padding: const EdgeInsets.all(2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(height: 1.5, color: const Color(0xFFD1AA68)),
                Container(height: 1.5, color: const Color(0xFFD1AA68)),
                Container(height: 1.5, color: const Color(0xFFD1AA68)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 2.5),
            decoration: BoxDecoration(
              color: const Color(0xFFE8CB8F),
              border: Border.all(color: const Color(0xFFD1AA68), width: 1.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              "₹",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD1AA68),
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoldBarsIllustration() {
    return SizedBox(
      width: 40,
      height: 32,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 2,
            bottom: 2,
            child: Transform.rotate(
              angle: -0.1,
              child: _buildSingleGoldBar(),
            ),
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: Transform.rotate(
              angle: 0.1,
              child: _buildSingleGoldBar(),
            ),
          ),
          Positioned(
            top: 4,
            child: _buildSingleGoldBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleGoldBar() {
    return Container(
      width: 24,
      height: 10,
      decoration: BoxDecoration(
        color: const Color(0xFFE8CB8F),
        border: Border.all(color: const Color(0xFFD1AA68), width: 1.2),
        borderRadius: BorderRadius.circular(1.5),
        gradient: const LinearGradient(
          colors: [Color(0xFFE8CB8F), Color(0xFFD1AA68)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  Widget _buildRedemptionIllustration() {
    return SizedBox(
      width: 32,
      height: 24,
      child: Stack(
        children: [
          Container(
            width: 24,
            height: 16,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              border: Border.all(color: const Color(0xFFD1AA68), width: 1.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              padding: const EdgeInsets.all(1.5),
              decoration: const BoxDecoration(
                color: Colors.orange,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bolt, color: Colors.white, size: 10),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAdvantageIllustration() {
    return SizedBox(
      width: 32,
      height: 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(Icons.access_time_filled, color: Color(0xFFE8CB8F), size: 22),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              decoration: BoxDecoration(
                color: const Color(0xFFD1AA68),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.0),
              ),
              child: const Text("₹", style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  // --- INTERACTIVE DIALOGS & SHEET MODALS ---

  // Onboarding Setup / KYC Modal Flow
  void _showKYCOnboardingSheet(BuildContext context, AppState state) {
    int onboardingStep = 1;
    final nameController = TextEditingController();
    final panController = TextEditingController();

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
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Setup Account (Step $onboardingStep of 3)",
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFFD1AA68)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (onboardingStep == 1) ...[
                    Text("Verify Personal Details", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: "Full Name (as per PAN)", border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: panController,
                      decoration: const InputDecoration(labelText: "PAN Card Number", border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: () {
                        if (nameController.text.isNotEmpty && panController.text.length == 10) {
                          setModalState(() => onboardingStep = 2);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Please fill in valid name and 10-char PAN"), backgroundColor: Colors.red),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD1AA68), minimumSize: const Size(double.infinity, 44)),
                      child: const Text("PROCEED", style: TextStyle(color: Colors.white)),
                    ),
                  ] else if (onboardingStep == 2) ...[
                    Text("Link Bank Account via UPI", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F2),
                        border: Border.all(color: const Color(0xFFD9D9D9)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.account_balance, color: Color(0xFFD1AA68)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Aurel Payments Bank", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13)),
                                const Text("Savings Account linked to UPI", style: TextStyle(fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                          ),
                          Text(
                            "₹${state.upiWalletBalance.toStringAsFixed(0)}",
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD1AA68)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: () {
                        setModalState(() => onboardingStep = 3);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD1AA68), minimumSize: const Size(double.infinity, 44)),
                      child: const Text("LINK & VERIFY", style: TextStyle(color: Colors.white)),
                    ),
                  ] else ...[
                    Center(
                      child: Column(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFFD1AA68), size: 64),
                          const SizedBox(height: 12),
                          Text("Setup Complete!", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
                          const SizedBox(height: 6),
                          const Text("You are now fully eligible to invest.", style: TextStyle(color: Colors.grey)),
                          const Text("We have credited 100 Reward Coins to your wallet!", style: TextStyle(color: Color(0xFFD1AA68), fontWeight: FontWeight.bold, fontSize: 12)),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              state.earnCoins(100);
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD1AA68), minimumSize: const Size(double.infinity, 44)),
                            child: const Text("START INVESTING", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Explore all funds sheet
  void _showAllFundsSheet(BuildContext context, AppState state, {String? categoryFilter}) {
    List<Map<String, dynamic>> displayedFunds = _mockFunds;
    if (categoryFilter != null) {
      // simulate category filtering
      if (categoryFilter.contains("Large")) {
        displayedFunds = _mockFunds.where((f) => f['category'].contains("Large")).toList();
      } else if (categoryFilter.contains("Mid")) {
        displayedFunds = _mockFunds.where((f) => f['category'].contains("Mid")).toList();
      } else if (categoryFilter.contains("Index")) {
        displayedFunds = _mockFunds.where((f) => f['category'].contains("Index")).toList();
      } else if (categoryFilter.contains("Sectoral")) {
        displayedFunds = _mockFunds.where((f) => f['category'].contains("Sectoral")).toList();
      }
    }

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
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.75,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          categoryFilter == null ? "Direct Mutual Funds" : "$categoryFilter Funds",
                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: const Color(0xFFD1AA68)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Text("0% Brokerage & 0% Commissions", style: TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 14),
                    Expanded(
                      child: ListView.builder(
                        itemCount: displayedFunds.length,
                        itemBuilder: (context, index) {
                          final fund = displayedFunds[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFD9D9D9)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        fund['name'],
                                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13.5, color: const Color(0xFF7A4E1A)),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF2F2F2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        fund['returns3Y'] + " (3Y)",
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFD1AA68)),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(fund['category'], style: const TextStyle(fontSize: 10, color: Color(0xFF8A8F96))),
                                const Divider(height: 18, color: Color(0xFFF2F2F2)),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Expense Ratio: ${fund['expenseRatio']}", style: const TextStyle(fontSize: 10, color: Color(0xFF8A8F96))),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(context); // Close search
                                        _showSIPSetupSheet(context, state, fund['name'], fund['expectedReturn']);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFD1AA68),
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(80, 28),
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                      ),
                                      child: const Text("INVEST", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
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

  // Detailed SIP Setup Sheet (Compounding Simulator Sliders + Disburse)
  void _showSIPSetupSheet(BuildContext context, AppState state, String fundName, double expectedReturn) {
    double sipAmount = 5000.0;
    int sipYears = 10;
    double sipRate = expectedReturn;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            double futureValue = _calculateSIPFutureValue(sipAmount, sipRate, sipYears);
            double totalInvested = sipAmount * sipYears * 12;
            double wealthGain = futureValue - totalInvested;

            final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Heading details
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Setup Monthly SIP",
                                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: const Color(0xFFD1AA68)),
                              ),
                              const SizedBox(height: 2),
                              Text(fundName, style: const TextStyle(fontSize: 12, color: Color(0xFF8A8F96))),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Portfolio Growth Indicator Box
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD9D9D9)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Future Portfolio Value Estimate", style: TextStyle(color: Color(0xFF8A8F96), fontSize: 11)),
                          const SizedBox(height: 2),
                          Text(
                            NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2).format(futureValue),
                            style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: const Color(0xFFD1AA68)),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Invested: ${currencyFormatter.format(totalInvested)}", style: const TextStyle(fontSize: 11, color: Color(0xFF8A8F96))),
                              Text("Est. Gain: ${currencyFormatter.format(wealthGain)}", style: const TextStyle(fontSize: 11, color: Color(0xFFD1AA68), fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Sliders
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Monthly Investment Amount", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF7A4E1A))),
                        Text(currencyFormatter.format(sipAmount), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD1AA68))),
                      ],
                    ),
                    Slider(
                      value: sipAmount,
                      min: 100,
                      max: 50000,
                      divisions: 499,
                      activeColor: const Color(0xFFD1AA68),
                      onChanged: (val) {
                        setModalState(() {
                          sipAmount = val;
                        });
                      },
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Expected Returns (p.a.)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF7A4E1A))),
                        Text("${sipRate.toStringAsFixed(1)}%", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD1AA68))),
                      ],
                    ),
                    Slider(
                      value: sipRate,
                      min: 5,
                      max: 30,
                      divisions: 250,
                      activeColor: const Color(0xFFD1AA68),
                      onChanged: (val) {
                        setModalState(() {
                          sipRate = val;
                        });
                      },
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Investment Duration", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF7A4E1A))),
                        Text("$sipYears Years", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD1AA68))),
                      ],
                    ),
                    Slider(
                      value: sipYears.toDouble(),
                      min: 1,
                      max: 40,
                      divisions: 39,
                      activeColor: const Color(0xFFD1AA68),
                      onChanged: (val) {
                        setModalState(() {
                          sipYears = val.round();
                        });
                      },
                    ),
                    const SizedBox(height: 18),

                    // Notice text
                    const Text(
                      "First month payment of your SIP will be debited immediately from your wallet balance. Recurring logs simulate monthly.",
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),

                    // Confirm disburse button
                    ElevatedButton(
                      onPressed: () {
                        if (state.upiWalletBalance >= sipAmount) {
                          state.startSIP(fundName, sipAmount, sipRate);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("SIP started successfully! First monthly deduction of ₹${sipAmount.toStringAsFixed(0)} logged."),
                              backgroundColor: const Color(0xFFD1AA68),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Insufficient wallet balance! Top up from Home screen."), backgroundColor: Colors.red),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD1AA68),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("CONFIRM & DISBURSE", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Gold Trading Bottom Sheet (Live rate, fl_chart, Buy and Sell controls)
  void _showGoldTradingSheet(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            double goldBalanceValue = state.goldGramsBalance * state.liveGoldRate;
            final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.8,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Digital Gold Trading",
                            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: const Color(0xFFD1AA68)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Live Rate Gradient Balance Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFE8CB8F), // Light Gold Highlight
                              Color(0xFFD1AA68), // Primary Gold
                              Color(0xFFA97733), // Dark Gold
                              Color(0xFF7A4E1A), // Deep Bronze Shadow
                            ],
                            stops: [0.0, 0.4, 0.75, 1.0],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF7A4E1A).withOpacity(0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Your Gold Balance", style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 2),
                                Text(
                                  NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2).format(goldBalanceValue),
                                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "${state.goldGramsBalance.toStringAsFixed(4)} grams",
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 4),
                                    const Text("LIVE RATE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 9)),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "₹${state.liveGoldRate.toStringAsFixed(2)} / g",
                                  style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                                ),
                                const Text("+3% GST applicable", style: TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Chart
                      const Text(
                        "Gold Rate Trend (24K, 99.9% Pure)",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF7A4E1A)),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 120,
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(show: false),
                            titlesData: FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: state.goldPriceHistory
                                    .asMap()
                                    .entries
                                    .map((e) => FlSpot(e.key.toDouble(), e.value))
                                    .toList(),
                                isCurved: true,
                                color: const Color(0xFFD1AA68),
                                barWidth: 3,
                                dotData: FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: const Color(0xFFE8CB8F).withOpacity(0.15),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Buy Gold Section
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFD9D9D9)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Buy Digital Gold", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _goldRupeesController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(fontSize: 13),
                              decoration: const InputDecoration(
                                labelText: "Enter Amount in Rupees (₹)",
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.currency_rupee, size: 16),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                double amt = double.tryParse(_goldRupeesController.text) ?? 0.0;
                                if (amt >= 10) {
                                  if (state.buyGold(amt)) {
                                    _goldRupeesController.clear();
                                    setModalState(() {});
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("Gold purchased successfully for ${currencyFormatter.format(amt)}!"), backgroundColor: const Color(0xFFD1AA68)),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Insufficient UPI wallet balance!"), backgroundColor: Colors.red),
                                    );
                                  }
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Minimum purchase amount is ₹10"), backgroundColor: Colors.red),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE8CB8F),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 40),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                elevation: 0,
                              ),
                              child: const Text("PROCEED TO BUY", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Sell Gold Section
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFD9D9D9)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Sell Digital Gold", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _goldGramsController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              style: const TextStyle(fontSize: 13),
                              decoration: const InputDecoration(
                                labelText: "Enter Gold in Grams (g)",
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.savings, size: 16),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                double grams = double.tryParse(_goldGramsController.text) ?? 0.0;
                                if (grams > 0) {
                                  if (state.sellGold(grams)) {
                                    _goldGramsController.clear();
                                    setModalState(() {});
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Gold sold and funds added to UPI balance!"), backgroundColor: Color(0xFFD1AA68)),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Insufficient gold balance to sell!"), backgroundColor: Colors.red),
                                    );
                                  }
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Enter a valid weight in grams"), backgroundColor: Colors.red),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD1AA68),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 40),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                elevation: 0,
                              ),
                              child: const Text("PROCEED TO SELL", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- ADVISOR CONSULTATION HUB ---
  Widget _buildAdvisorSection(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "SEBI Registered Advisors",
              style: GoogleFonts.outfit(
                color: const Color(0xFF7A4E1A),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F2),
                border: Border.all(color: Colors.blue[300]!, width: 1.0),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                "SEBI REGISTERED",
                style: GoogleFonts.outfit(
                  color: const Color(0xFF7A4E1A),
                  fontWeight: FontWeight.w900,
                  fontSize: 8,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          "Get personalized financial advisory, customized asset allocation, and direct video consultations with SEBI registered investment advisors.",
          style: GoogleFonts.outfit(
            color: const Color(0xFF8A8F96),
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 16),
        
        // Horizontal list of advisors
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: state.advisors.length,
            itemBuilder: (context, index) {
              final advisor = state.advisors[index];
              final id = advisor['id']?.toString() ?? '';
              final name = advisor['name'] ?? '';
              final sebiReg = advisor['sebiReg'] ?? '';
              final expertise = advisor['expertise'] ?? '';
              final fee = (advisor['fee'] as num?)?.toDouble() ?? 0.0;
              final rating = (advisor['rating'] as num?)?.toDouble() ?? 4.5;
              
              // Check if user has a booking with this advisor
              final booking = state.advisorBookings.firstWhere(
                (b) => b['advisorId']?.toString() == id,
                orElse: () => <String, dynamic>{},
              );
              final hasBooked = booking.isNotEmpty;

              return Container(
                width: 250,
                margin: const EdgeInsets.only(right: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: hasBooked ? const Color(0xFFD1AA68) : const Color(0xFFD9D9D9),
                    width: hasBooked ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: const Color(0xFFF2F2F2),
                          radius: 20,
                          child: Icon(Icons.person, color: hasBooked ? const Color(0xFFD1AA68) : const Color(0xFFD1AA68)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                  color: const Color(0xFF7A4E1A),
                                ),
                              ),
                              Text(
                                sebiReg,
                                style: const TextStyle(
                                  color: Color(0xFF8A8F96),
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 12),
                            const SizedBox(width: 2),
                            Text(
                              rating.toStringAsFixed(1),
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      expertise,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF8A8F96),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Fee", style: TextStyle(color: Colors.grey, fontSize: 8)),
                            Text(
                              "₹${fee.toStringAsFixed(0)}",
                              style: GoogleFonts.outfit(
                                color: const Color(0xFF7A4E1A),
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        if (hasBooked)
                          ElevatedButton(
                            onPressed: () => _startVideoSession(context, state, advisor, booking),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD1AA68),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.video_call, size: 14),
                                SizedBox(width: 4),
                                Text("Join Call", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          )
                        else
                          ElevatedButton(
                            onPressed: () => _showBookingDialog(context, state, advisor),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD1AA68),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            child: const Text("Book Now", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showBookingDialog(BuildContext context, AppState state, Map<String, dynamic> advisor) {
    final id = advisor['id']?.toString() ?? '';
    final name = advisor['name'] ?? '';
    final fee = (advisor['fee'] as num?)?.toDouble() ?? 0.0;
    
    // Choose date (e.g. Next 5 days starting today)
    DateTime today = DateTime.now();
    List<DateTime> dates = List.generate(5, (index) => today.add(Duration(days: index)));
    DateTime? selectedDate = dates.first;
    
    List<String> slots = ["10:00 AM", "11:30 AM", "02:00 PM", "04:30 PM", "06:00 PM"];
    String? selectedSlot = slots.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final formattedDate = DateFormat('dd MMM, yyyy').format(selectedDate!);
            
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Book Consultation",
                        style: GoogleFonts.outfit(
                          color: const Color(0xFFD1AA68),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFFF2F2F2)),
                  const SizedBox(height: 8),
                  
                  // Advisor info summary
                  Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xFFF2F2F2),
                        child: Icon(Icons.person, color: Color(0xFFD1AA68)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            advisor['expertise'] ?? '',
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Date Picker Row
                  const Text(
                    "Select Date",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF7A4E1A)),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 54,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: dates.length,
                      itemBuilder: (context, index) {
                        final date = dates[index];
                        final isSelected = date.day == selectedDate?.day;
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              selectedDate = date;
                            });
                          },
                          child: Container(
                            width: 64,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFFD1AA68) : const Color(0xFFF2F2F2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected ? const Color(0xFFD1AA68) : const Color(0xFFD9D9D9),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('E').format(date).toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                    color: isSelected ? Colors.white70 : const Color(0xFF8A8F96),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  date.day.toString(),
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : const Color(0xFF7A4E1A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Slot Picker Grid
                  const Text(
                    "Select Time Slot",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF7A4E1A)),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: slots.map((slot) {
                      final isSelected = slot == selectedSlot;
                      return GestureDetector(
                        onTap: () {
                          setModalState(() {
                            selectedSlot = slot;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFD1AA68) : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? const Color(0xFFD1AA68) : const Color(0xFFD9D9D9),
                            ),
                          ),
                          child: Text(
                            slot,
                            style: GoogleFonts.outfit(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : const Color(0xFF8A8F96),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  
                  const SizedBox(height: 28),
                  
                  // Booking Summary and Confirm Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Fee payable:", style: TextStyle(color: Colors.grey, fontSize: 9)),
                          Text(
                            "₹${fee.toStringAsFixed(0)}",
                            style: GoogleFonts.outfit(
                              color: const Color(0xFFD1AA68),
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () {
                          if (state.upiWalletBalance >= fee) {
                            bool success = state.bookAdvisor(
                              id,
                              formattedDate,
                              selectedSlot!,
                              fee,
                            );
                            if (success) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Booking confirmed with $name for $formattedDate!"),
                                  backgroundColor: const Color(0xFFD1AA68),
                                ),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Insufficient main account balance to pay booking fee! Please add money to upi wallet first."),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD1AA68),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        child: Text(
                          "Pay & Confirm",
                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _startVideoSession(BuildContext context, AppState state, Map<String, dynamic> advisor, Map<String, dynamic> booking) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        bool consentGranted = false;
        bool micEnabled = true;
        bool videoEnabled = true;
        
        return StatefulBuilder(
          builder: (context, setSessionState) {
            return Scaffold(
              backgroundColor: const Color(0xFF7A4E1A),
              body: SafeArea(
                child: Stack(
                  children: [
                    // --- 1. MAIN ADVISOR CAMERA VIEW (Full Screen Background) ---
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1AA68).withOpacity(0.15),
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFD1AA68), width: 2),
                            ),
                            child: const Icon(Icons.person, color: Color(0xFFD1AA68), size: 64),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            advisor['name'] ?? '',
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1AA68).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.videocam, color: Color(0xFFD1AA68), size: 12),
                                SizedBox(width: 4),
                                Text(
                                  "Connected (Live Session)",
                                  style: TextStyle(color: Color(0xFFD1AA68), fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (consentGranted)
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.symmetric(horizontal: 32),
                              decoration: BoxDecoration(
                                color: const Color(0xFF7A4E1A),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFF7A4E1A)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Color(0xFFD1AA68), size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "${advisor['name']} is reviewing your splits:",
                                          style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        // Show current wallet balances dynamically
                                        ...state.virtualWallets.map((w) {
                                          final name = w['name'] ?? '';
                                          final balance = (w['balance'] as num?)?.toDouble() ?? 0.0;
                                          final value = (w['value'] as num?)?.toDouble() ?? 0.0;
                                          final type = w['type'] ?? 'remainder';
                                          String desc = "";
                                          if (type == 'fixed') {
                                            desc = "₹${value.toStringAsFixed(0)} Fixed";
                                          } else if (type == 'percentage') {
                                            desc = "${value.toStringAsFixed(0)}%";
                                          } else {
                                            desc = "Remainder";
                                          }
                                          return Padding(
                                            padding: const EdgeInsets.only(bottom: 2),
                                            child: Text(
                                              "• $name: ₹${balance.toStringAsFixed(0)} ($desc)",
                                              style: const TextStyle(color: Colors.white70, fontSize: 9.5),
                                            ),
                                          );
                                        }).toList(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                "Grant read-only split consent so that the advisor can analyze your virtual wallet allocations.",
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey[500], fontSize: 11),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // --- 2. LOCAL CAMERA PREVIEW (Floating PIP overlay, bottom right) ---
                    Positioned(
                      right: 16,
                      bottom: 120,
                      child: Container(
                        width: 90,
                        height: 120,
                        decoration: BoxDecoration(
                          color: const Color(0xFF7A4E1A),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white24, width: 1.5),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: videoEnabled
                            ? Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Mock grid background indicating local camera feed
                                  Positioned.fill(
                                    child: Container(
                                      color: const Color(0xFF7A4E1A),
                                      child: const Icon(Icons.face, color: Colors.white54, size: 28),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 4,
                                    child: Text(
                                      "You (Live)",
                                      style: GoogleFonts.outfit(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              )
                            : const Center(
                                child: Icon(Icons.videocam_off, color: Colors.white38, size: 20),
                              ),
                      ),
                    ),

                    // --- 3. CONSENT CONTROL DRAWER (Floating overlay card at top) ---
                    Positioned(
                      top: 16,
                      left: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7A4E1A).withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF7A4E1A)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.security, color: Color(0xFFE8CB8F), size: 18),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "SEBI Split Sharing Consent",
                                      style: GoogleFonts.outfit(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                    Text(
                                      consentGranted ? "Sharing active (Read-only)" : "Not shared yet",
                                      style: TextStyle(
                                        color: consentGranted ? const Color(0xFFD1AA68) : Colors.grey,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Switch(
                              value: consentGranted,
                              activeColor: const Color(0xFFD1AA68),
                              onChanged: (val) {
                                setSessionState(() {
                                  consentGranted = val;
                                });
                                if (val) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Read-only wallet splits shared with advisor!"),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    // --- 4. CALL CONTROLS (Bottom Fixed Panel) ---
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: const BoxDecoration(
                          color: Color(0xFF7A4E1A),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            // Mute button
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: micEnabled ? const Color(0xFF7A4E1A) : Colors.red,
                              child: IconButton(
                                icon: Icon(micEnabled ? Icons.mic : Icons.mic_off, color: Colors.white, size: 18),
                                onPressed: () {
                                  setSessionState(() {
                                    micEnabled = !micEnabled;
                                  });
                                },
                              ),
                            ),
                            // End Call button
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: Colors.red,
                              child: IconButton(
                                icon: const Icon(Icons.call_end, color: Colors.white, size: 24),
                                onPressed: () {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Video consultation session ended.")),
                                  );
                                },
                              ),
                            ),
                            // Video toggle button
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: videoEnabled ? const Color(0xFF7A4E1A) : Colors.red,
                              child: IconButton(
                                icon: Icon(videoEnabled ? Icons.videocam : Icons.videocam_off, color: Colors.white, size: 18),
                                onPressed: () {
                                  setSessionState(() {
                                    videoEnabled = !videoEnabled;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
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
}

// --- CUSTOM PAINTERS ---

class CustomPieChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFD1AA68)
      ..strokeWidth = 1.5;
    
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    
    // Purple segment
    paint.color = const Color(0xFF8A8F96);
    canvas.drawArc(rect, -pi/2, 2.2, true, paint);
    
    // Orange segment
    paint.color = const Color(0xFFE8CB8F);
    canvas.drawArc(rect, -pi/2 + 2.2, 2.0, true, paint);
    
    // Yellow segment
    paint.color = const Color(0xFFE8CB8F);
    canvas.drawArc(rect, -pi/2 + 4.2, 2.1, true, paint);
    
    // Draw borders
    canvas.drawArc(rect, -pi/2, 2.2, true, borderPaint);
    canvas.drawArc(rect, -pi/2 + 2.2, 2.0, true, borderPaint);
    canvas.drawArc(rect, -pi/2 + 4.2, 2.1, true, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class TrendLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(2, size.height - 4)
      ..lineTo(10, size.height - 10)
      ..lineTo(16, size.height - 8)
      ..lineTo(24, 6)
      ..lineTo(30, 4);
    
    final paint = Paint()
      ..color = const Color(0xFFD1AA68)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    
    canvas.drawPath(path, paint);
    
    final dotPaint = Paint()
      ..color = const Color(0xFFD1AA68)
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(const Offset(30, 4), 3.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FactoryRoofPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height - 12)
      ..lineTo(6, size.height - 6)
      ..lineTo(6, size.height - 12)
      ..lineTo(12, size.height - 6)
      ..lineTo(12, size.height)
      ..close();
    
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final strokePaint = Paint()
      ..color = const Color(0xFFD1AA68)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    canvas.drawPath(path, paint);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
