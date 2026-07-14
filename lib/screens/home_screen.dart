import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/app_state.dart';
import 'history_screen.dart';
import 'admin_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // controllers for UPI transfers
  final _mobileNumberController = TextEditingController();
  final _upiIdController = TextEditingController();
  final _upiAmountController = TextEditingController();
  final _upiDescController = TextEditingController();

  @override
  void dispose() {
    _mobileNumberController.dispose();
    _upiIdController.dispose();
    _upiAmountController.dispose();
    _upiDescController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- TOP HEADER BLOCK ---
            _buildTopHeader(context, state),

            // --- MAIN BODY CONTAINER ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- SECTION 0: KYC ALERT BANNER ---
                  if (!state.kycComplete) ...[
                    _buildKycBanner(context, state),
                    const SizedBox(height: 16),
                  ],

                  // --- SECTION 1: BILLS & RECHARGES BANNER ---
                  _buildBillsBanner(context, state),
                  const SizedBox(height: 16),

                  // --- SECTION 2: REWARDS ACCELERATOR TICKER ---
                  _buildRewardsTicker(context, state),
                  const SizedBox(height: 20),

                  // --- SECTION 3: PRIMARY UPI SHORTCUTS (4 GREEN CIRCLES) ---
                  _buildUpiCircles(context, state),
                  const SizedBox(height: 20),

                  // --- SECTION 4: UPI LITE & SCAN & PAY CARDS ---
                  _buildUpiLiteAndScanPay(context, state),
                  const SizedBox(height: 16),

                  // --- SECTION 5: SPLIT MY QR & UPI ID BAR ---
                  _buildQrAndUpiIdPill(context),
                  const SizedBox(height: 24),

                  // --- ACTIVE PRODUCT REMINDERS ---
                  if (state.activeLoanAmount > 0 || state.hasActiveInsurance) ...[
                    _buildActiveProducts(context, state),
                    const SizedBox(height: 20),
                  ],

                  // --- SECTION 6: NEXT FOR YOU (CIBIL GAUGE CAROUSEL) ---
                  _buildNextForYouSection(context, state),
                  const SizedBox(height: 24),

                  // --- SECTION 7: BILL PAYMENTS SHORTCUT TILES ---
                  _buildBillPaymentsSection(context, state),
                  const SizedBox(height: 20),

                  // --- SECTION 8: EXPLORE AUREL ROW ---
                  _buildExploreAurelSection(context, state),
                  const SizedBox(height: 20),

                  // --- SECTION 9: UTILITY CARDS ROW ---
                  _buildUtilityCardsRow(context, state),
                  const SizedBox(height: 20),

                  // --- SECTION 10: YOUR SPENDS CARD ---
                  _buildYourSpendsCard(context, state),
                  const SizedBox(height: 20),

                  // --- SECTION 10.5: SALARY CONTROL CENTER ---
                  _buildSalaryControlCenter(context, state),
                  const SizedBox(height: 20),

                  // --- SECTION 11: SPONSORED PRODUCTS SECTION ---
                  _buildSponsoredSection(context),
                  const SizedBox(height: 20),

                  // --- SECTION 12: SAFETY AND FOOTER SECTION ---
                  _buildSafetyAndFooterSection(context),
                  const SizedBox(height: 24),

                  // --- SECTION 13: REFER & EARN SECTION ---
                  _buildReferAndEarnSection(context, state),
                  const SizedBox(height: 20),

                  // --- SECTION 14: TRANSACTION HISTORY LONG BUTTON ---
                  _buildTransactionHistoryButton(context),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET 1: TOP HEADER ---
  Widget _buildTopHeader(BuildContext context, AppState state) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: User Icon + UPI tag badge
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const AdminScreen()),
              );
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFD9D9D9), width: 1.5),
                    color: Colors.white,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.person_outline_rounded, color: Color(0xFF8A8F96), size: 22),
                ),
                Positioned(
                  bottom: -5,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFFD9D9D9), width: 1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        "UPI",
                        style: TextStyle(
                          fontSize: 7,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFD1AA68),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Right: Coin balance and Notification Bell
          Row(
            children: [
              // Gold Coin Ticker widget (1,369 coins)
              SizedBox(
                width: 58,
                height: 42,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // Capsule text below
                    Positioned(
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F2F2),
                          border: Border.all(color: const Color(0xFFE8CB8F), width: 1.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          state.rewardCoins.toString(),
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF7A4E1A),
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                    // Gold Coin overlapping top
                    Positioned(
                      top: -4,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE8CB8F),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Color(0x20D1AA68), blurRadius: 4, offset: Offset(0, 2)),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.monetization_on, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Notification bell with red circle badge 1
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD9D9D9)),
                ),
                child: IconButton(
                  icon: const Icon(Icons.notifications_none_outlined, color: Color(0xFF7A4E1A), size: 22),
                  onPressed: () {
                    _showNotificationsDialog(context);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- WIDGET 2: BILLS BANNER ---
  Widget _buildBillsBanner(BuildContext context, AppState state) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD9D9D9)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "BILLS & RECHARGES",
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF8A8F96),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Win up to badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F2),
                        border: Border.all(color: const Color(0xFFBFC3C8)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.stars, color: Colors.purple[400], size: 9),
                          const SizedBox(width: 2),
                          Text(
                            "Win up to 1,000",
                            style: TextStyle(color: Colors.purple[700], fontSize: 8, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "Quick and reliable payments",
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFD1AA68), // Green text
                  ),
                ),
                const Text(
                  "for all recharges & monthly bills",
                  style: TextStyle(fontSize: 12, color: Color(0xFF8A8F96)),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    _showBillPaymentsSheet(context, state);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF7A4E1A),
                    side: const BorderSide(color: Color(0xFFD9D9D9)),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Pay bill", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      SizedBox(width: 4),
                      Icon(Icons.double_arrow, size: 10, color: Color(0xFF7A4E1A)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Illustration layout on right
          _buildBillsBannerIllustration(),
        ],
      ),
    );
  }

  Widget _buildBillsBannerIllustration() {
    return SizedBox(
      width: 90,
      height: 90,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Background circle
          Container(
            width: 78,
            height: 78,
            decoration: const BoxDecoration(
              color: Color(0xFFF2F2F2),
              shape: BoxShape.circle,
            ),
          ),
          // Document folder/bill illustration
          Positioned(
            right: 8,
            bottom: 8,
            child: Container(
              width: 50,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFD9D9D9)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6),
                ],
              ),
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 24, height: 4, color: const Color(0xFFD9D9D9)),
                  const SizedBox(height: 4),
                  Container(width: 32, height: 4, color: const Color(0xFFD9D9D9)),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Lightning circle inside bill
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF2F2F2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.bolt, color: Color(0xFFD1AA68), size: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Rupee coin overlapping top left of document
          Positioned(
            left: 4,
            top: 10,
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: Color(0xFFD1AA68),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Color(0x30D1AA68), blurRadius: 4),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                "₹",
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET 3: REWARDS ACCELERATOR TICKER ---
  Widget _buildRewardsTicker(BuildContext context, AppState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Color(0xFFF2F2F2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.stars_rounded, color: Color(0xFFD1AA68), size: 14),
            ),
            const SizedBox(width: 4),
            const Text(
              "Win up to ",
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A)),
            ),
            const Icon(Icons.monetization_on, color: Color(0xFFD1AA68), size: 13),
            const SizedBox(width: 2),
            const Text(
              "1,000 on every payment",
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A)),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F2F2),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFF2F2F2)),
          ),
          child: const Text(
            "100 = ₹1",
            style: TextStyle(fontSize: 9, color: Color(0xFFD1AA68), fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }

  // --- WIDGET 4: PRIMARY UPI SHORTCUTS ---
  Widget _buildUpiCircles(BuildContext context, AppState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCircularShortcut(
          label: "Pay mobile\nnumber",
          iconWidget: Container(
            width: 18,
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFFD1AA68),
              borderRadius: BorderRadius.circular(3),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.person, color: Colors.white, size: 10),
          ),
          onTap: () {
            _showMobilePaySheet(context, state);
          },
        ),
        _buildCircularShortcut(
          label: "Pay to UPI\nID or bank",
          iconWidget: const Icon(Icons.account_balance_rounded, color: Color(0xFFD1AA68), size: 22),
          onTap: () {
            _showBankTransferSheet(context, state);
          },
        ),
        _buildCircularShortcut(
          label: "Self\ntransfer",
          iconWidget: Stack(
            alignment: Alignment.center,
            children: const [
              Icon(Icons.cached, color: Color(0xFFD1AA68), size: 24),
              Positioned(
                child: Icon(Icons.person, color: Color(0xFFD1AA68), size: 11),
              ),
            ],
          ),
          onTap: () {
            _showSelfTransferSheet(context, state);
          },
        ),
        _buildCircularShortcut(
          label: "Check\nbalance",
          iconWidget: const Icon(Icons.credit_card_rounded, color: Color(0xFFD1AA68), size: 22),
          onTap: () {
            _showWalletBalanceDialog(context, state);
          },
        ),
      ],
    );
  }

  Widget _buildCircularShortcut({required String label, required Widget iconWidget, required VoidCallback onTap}) {
    return Expanded(
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(30),
            child: CircleAvatar(
              radius: 27,
              backgroundColor: const Color(0xFFF2F2F2), // Light mint green
              child: CircleAvatar(
                radius: 25,
                backgroundColor: Colors.white,
                child: iconWidget,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF7A4E1A),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET 5: UPI LITE & SCAN & PAY CARDS ---
  Widget _buildUpiLiteAndScanPay(BuildContext context, AppState state) {
    return Row(
      children: [
        // Left: UPI LITE Box
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFD9D9D9)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.bolt, color: Color(0xFFE8CB8F), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      "UPI LITE",
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text("Pay super-fast!", style: TextStyle(fontSize: 10, color: Color(0xFF8A8F96))),
                const SizedBox(height: 4),
                const Text(
                  "TRY UPI LITE >",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10, color: Color(0xFF7A4E1A)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Right: Scan & pay dark button
        Expanded(
          child: InkWell(
            onTap: () {
              _showScanQRSheet(context, state);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFD1AA68), // Aurel Gold background
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.qr_code_scanner, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    "Scan & pay",
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- WIDGET 6: SPLIT QR & UPI ID PILL ---
  Widget _buildQrAndUpiIdPill(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // My QR code
          Expanded(
            child: InkWell(
              onTap: () {
                _showMyQrDialog(context);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.grid_view, size: 14, color: Color(0xFFD1AA68)),
                    const SizedBox(width: 4),
                    Text(
                      "My QR code >",
                      style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFFD1AA68)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Vertical divider line
          Container(width: 1, height: 18, color: const Color(0xFFF2F2F2)),
          // UPI ID copyable
          Expanded(
            child: InkWell(
              onTap: () {
                Clipboard.setData(const ClipboardData(text: "6353279323@nyes"));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("UPI ID copied to clipboard!")),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "UPI ID: 6353279323@nyes",
                      style: TextStyle(fontSize: 10, color: Color(0xFF8A8F96)),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.copy, size: 12, color: Color(0xFF8A8F96)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET 7: NEXT FOR YOU (CIBIL SCORE GAUGE) ---
  Widget _buildNextForYouSection(BuildContext context, AppState state) {
    int currentScore = state.loanEligibilityChecked ? (state.loanApproved ? 785 : 520) : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Text(
                  "Next for you",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF7A4E1A)),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1AA68),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    "New",
                    style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            // Slider dots
            Row(
              children: [
                Container(width: 10, height: 4, decoration: BoxDecoration(color: const Color(0xFF7A4E1A), borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 3),
                Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              // Coins Waiting Card
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Redeemed! Current coins balance: ${state.rewardCoins}")),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 254,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFD9D9D9)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      // Purple chest vector representation
                      _buildPurpleChestIllustration(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Coins waiting",
                              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF7A4E1A)),
                            ),
                            const Text(
                              "Redeem now",
                              style: TextStyle(fontSize: 11, color: Color(0xFF8A8F96), fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFF7A4E1A),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.chevron_right, size: 14, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // CIBIL score card
              InkWell(
                onTap: () {
                  _showCibilCheckDialog(context, state);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 254,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFD9D9D9)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        child: CustomPaint(
                          size: const Size(36, 36),
                          painter: CibilGaugePainter(score: currentScore),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentScore == 0 ? "CIBIL Score Check" : "CIBIL Score: $currentScore",
                              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF7A4E1A)),
                            ),
                            const Text(
                              "Check for free",
                              style: TextStyle(fontSize: 11, color: Color(0xFF8A8F96), fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 16, color: Color(0xFF8A8F96)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPurpleChestIllustration() {
    return SizedBox(
      width: 48,
      height: 36,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Coins behind
          Positioned(
            left: 2,
            top: 2,
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(color: Color(0xFFE8CB8F), shape: BoxShape.circle),
            ),
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(color: Color(0xFFE8CB8F), shape: BoxShape.circle),
            ),
          ),
          // Purple purse
          Container(
            width: 32,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFFD1AA68),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Coin symbol or logo
                const Icon(Icons.stars, color: Color(0xFFE8CB8F), size: 16),
                // Lock / clasp representation
                Positioned(
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 4,
                    color: const Color(0xFFE8CB8F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET 8: BILL PAYMENTS SECTION ---
  Widget _buildBillPaymentsSection(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Bill payments",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF7A4E1A)),
            ),
            TextButton(
              onPressed: () {
                _showBillPaymentsSheet(context, state);
              },
              child: const Text("My bills", style: TextStyle(color: Color(0xFF8A8F96), fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBillTile(
              "Mobile\nrecharge",
              Stack(
                alignment: Alignment.center,
                children: const [
                  Icon(Icons.phone_android_outlined, color: Color(0xFF7A4E1A), size: 20),
                  Positioned(
                    child: Icon(Icons.bolt, color: Color(0xFF7A4E1A), size: 10),
                  ),
                ],
              ),
              () => _showPayBillFlow(context, state, "Mobile Recharge", 399.0),
            ),
            _buildBillTile(
              "Electricity\nbill",
              Stack(
                alignment: Alignment.center,
                children: const [
                  Icon(Icons.lightbulb_outline, color: Color(0xFF7A4E1A), size: 20),
                  Positioned(
                    bottom: 4,
                    child: Icon(Icons.bolt, color: Color(0xFF7A4E1A), size: 8),
                  ),
                ],
              ),
              () => _showPayBillFlow(context, state, "Electricity Bill", 1250.0),
            ),
            _buildBillTile(
              "Credit card",
              const Icon(Icons.credit_card_outlined, color: Color(0xFF7A4E1A), size: 20),
              () => _showPayBillFlow(context, state, "Credit Card Bill", 4500.0),
            ),
            _buildBillTile(
              "More",
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF7A4E1A), size: 14),
                  const SizedBox(height: 2),
                  Text(
                    "Bharat Connect",
                    style: TextStyle(fontSize: 5, color: Colors.blue[800], fontWeight: FontWeight.w900, letterSpacing: -0.2),
                  ),
                ],
              ),
              () => _showBillPaymentsSheet(context, state),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildUseCoinsBanner(context, state),
      ],
    );
  }

  Widget _buildBillTile(String label, Widget iconWidget, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: const Color(0xFFF2F2F2),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFD9D9D9)),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: iconWidget,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF8A8F96)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUseCoinsBanner(BuildContext context, AppState state) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2), // Light grey
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Use ",
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF7A4E1A)),
          ),
          const Icon(Icons.monetization_on, color: Color(0xFFD1AA68), size: 14),
          const SizedBox(width: 2),
          const Text(
            " to save ₹13",
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A)),
          ),
          const SizedBox(width: 8),
          Container(
            width: 1,
            height: 14,
            color: const Color(0xFFD9D9D9),
          ),
          const SizedBox(width: 8),
          // offers badge
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F2F2),
                  border: Border.all(color: const Color(0xFFBFC3C8)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(Icons.stars, color: Colors.purple[400], size: 10),
                    const SizedBox(width: 3),
                    Text(
                      "5 offers",
                      style: TextStyle(color: Colors.purple[700], fontSize: 9, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.keyboard_arrow_down, size: 14, color: Color(0xFF8A8F96)),
            ],
          ),
        ],
      ),
    );
  }

  // --- ACTIONS & DIALOGS ---

  void _showWalletBalanceDialog(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.account_balance_wallet, color: Color(0xFFD1AA68)),
              SizedBox(width: 8),
              Text("Wallet Balance"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Available UPI Savings Account Balance:"),
              const SizedBox(height: 8),
              Text(
                NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2).format(state.upiWalletBalance),
                style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFFD1AA68)),
              ),
              const SizedBox(height: 8),
              const Text("Linked to: Aurel Payments Bank", style: TextStyle(color: Colors.grey, fontSize: 11)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void _showMyQrDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Center(child: Text("My QR Code")),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFD1AA68), width: 3),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(16),
                child: const Icon(Icons.qr_code, size: 140, color: Color(0xFF7A4E1A)),
              ),
              const SizedBox(height: 12),
              const Text("Scan to pay UPI: 6353279323@nyes", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("CLOSE"),
            ),
          ],
        );
      },
    );
  }


  // UPI PIN Prompt overlaid modal
  void _promptUPIPinAndPay(BuildContext context, AppState state, VoidCallback onPinSuccess) {
    String pin = "";
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF7A4E1A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("ENTER 4-DIGIT PIN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      Icon(Icons.shield, color: Colors.green[400], size: 18),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (index) {
                      bool isFilled = pin.length > index;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: isFilled ? const Color(0xFFD1AA68) : Colors.white24),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 2.2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: 12,
                    itemBuilder: (context, index) {
                      String val = "";
                      if (index < 9) val = (index + 1).toString();
                      if (index == 9) val = "C";
                      if (index == 10) val = "0";
                      if (index == 11) val = "✔";

                      return InkWell(
                        onTap: () {
                          if (val == "C") {
                            setModalState(() => pin = "");
                          } else if (val == "✔") {
                            if (pin.length == 4) {
                              Navigator.pop(context);
                              _showProcessingDialog(context, onPinSuccess);
                            }
                          } else {
                            if (pin.length < 4) {
                              setModalState(() => pin += val);
                            }
                          }
                        },
                        child: Center(child: Text(val, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showProcessingDialog(BuildContext context, VoidCallback onSuccess) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.pop(context); // close spinner
          onSuccess();
          _showPaymentSuccess(context);
        });

        return const AlertDialog(
          backgroundColor: Colors.white,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xFFD1AA68)),
              SizedBox(height: 16),
              Text("Contacting Bank...", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("Please wait securely", style: TextStyle(color: Colors.grey, fontSize: 10)),
            ],
          ),
        );
      },
    );
  }

  void _showPaymentSuccess(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_outline, color: Color(0xFFD1AA68), size: 54),
              const SizedBox(height: 14),
              Text("Transfer Successful!", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
              const Text("Earned +50 Gold Reward Coins!", style: TextStyle(color: Color(0xFFD1AA68), fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK")),
          ],
        );
      },
    );
  }

  // Pay mobile sheet
  void _showMobilePaySheet(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Pay Mobile Contact", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              TextField(
                controller: _mobileNumberController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: "Mobile Number (10 Digits)", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _upiAmountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Amount (₹)", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  double amt = double.tryParse(_upiAmountController.text) ?? 0.0;
                  String phone = _mobileNumberController.text;
                  if (phone.length >= 10 && amt > 0) {
                    final personalWallet = state.virtualWallets.firstWhere(
                      (w) => w['name'] == 'Personal Spend',
                      orElse: () => {'balance': 0.0},
                    );
                    double personalSpendBalance = (personalWallet['balance'] as num).toDouble();
                    if (personalSpendBalance >= amt) {
                      Navigator.pop(context);
                      _promptUPIPinAndPay(context, state, () {
                        state.makeUpiPayment("Phone: $phone", amt, "Mobile UPI", "Contact Transfer");
                        _mobileNumberController.clear();
                        _upiAmountController.clear();
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Insufficient funds in Personal Spend wallet!"), backgroundColor: Colors.red));
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Enter a valid mobile and amount"), backgroundColor: Colors.red));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A4E1A), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 44)),
                child: const Text("PROCEED TO PAY"),
              ),
            ],
          ),
        );
      },
    );
  }

  // Pay Bank / UPI ID Sheet
  void _showBankTransferSheet(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Pay to UPI ID or Bank", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              TextField(
                controller: _upiIdController,
                decoration: const InputDecoration(labelText: "UPI ID or Bank Account No", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _upiAmountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Amount (₹)", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  double amt = double.tryParse(_upiAmountController.text) ?? 0.0;
                  String upi = _upiIdController.text;
                  if (upi.isNotEmpty && amt > 0) {
                    final personalWallet = state.virtualWallets.firstWhere(
                      (w) => w['name'] == 'Personal Spend',
                      orElse: () => {'balance': 0.0},
                    );
                    double personalSpendBalance = (personalWallet['balance'] as num).toDouble();
                    if (personalSpendBalance >= amt) {
                      Navigator.pop(context);
                      _promptUPIPinAndPay(context, state, () {
                        state.makeUpiPayment(upi, amt, "UPI / Bank Transfer", "Direct transfer");
                        _upiIdController.clear();
                        _upiAmountController.clear();
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Insufficient funds in Personal Spend wallet!"), backgroundColor: Colors.red));
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter details"), backgroundColor: Colors.red));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A4E1A), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 44)),
                child: const Text("PROCEED TO PAY"),
              ),
            ],
          ),
        );
      },
    );
  }

  // Self account transfer
  void _showSelfTransferSheet(BuildContext context, AppState state) {
    double selfAmt = 2000.0;
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Self Account Transfer", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  const Text("Top up your Aurel UPI wallet from your HDFC Linked Bank Account", style: TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Top up Amount:"),
                      Text("₹${selfAmt.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD1AA68))),
                    ],
                  ),
                  Slider(
                    value: selfAmt,
                    min: 500,
                    max: 10000,
                    divisions: 19,
                    activeColor: const Color(0xFFD1AA68),
                    onChanged: (val) {
                      setModalState(() => selfAmt = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _promptUPIPinAndPay(context, state, () {
                        state.receiveUpiPayment("HDFC Linked Bank", selfAmt, "Self Topup");
                      });
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A4E1A), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 44)),
                    child: const Text("TOP UP WALLET"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // QR scanner simulation
  void _showScanQRSheet(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Mock Scan & Pay QR", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(border: Border.all(color: const Color(0xFFD1AA68), width: 3), borderRadius: BorderRadius.circular(10)),
                alignment: Alignment.center,
                child: Icon(Icons.qr_code, size: 60, color: Colors.grey[400]),
              ),
              const SizedBox(height: 16),
              const Text("Simulate scanning a merchant sticker to pay ₹250 for food.", style: TextStyle(color: Colors.grey, fontSize: 11)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  final personalWallet = state.virtualWallets.firstWhere(
                    (w) => w['name'] == 'Personal Spend',
                    orElse: () => {'balance': 0.0},
                  );
                  double personalSpendBalance = (personalWallet['balance'] as num).toDouble();
                  if (personalSpendBalance >= 250) {
                    Navigator.pop(context);
                    _promptUPIPinAndPay(context, state, () {
                      state.makeUpiPayment("Merchant Store QR", 250, "Merchant Pay", "Food payment");
                    });
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Insufficient funds in Personal Spend wallet!"), backgroundColor: Colors.red));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD1AA68), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 44)),
                child: const Text("SCAN MOCK MERCHANT QR"),
              ),
            ],
          ),
        );
      },
    );
  }

  // Pay custom bill
  void _showPayBillFlow(BuildContext context, AppState state, String billType, double billAmount) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Pay $billType", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              Text("Pay secure invoice billed via Bharat BillPay System (BBPS).", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Billed Amount:", style: TextStyle(color: Colors.grey)),
                  Text("₹${billAmount.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF7A4E1A))),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  final personalWallet = state.virtualWallets.firstWhere(
                    (w) => w['name'] == 'Personal Spend',
                    orElse: () => {'balance': 0.0},
                  );
                  double personalSpendBalance = (personalWallet['balance'] as num).toDouble();
                  if (personalSpendBalance >= billAmount) {
                    Navigator.pop(context);
                    _promptUPIPinAndPay(context, state, () {
                      state.makeUpiPayment("Bill: $billType", billAmount, "Utilities", "BBPS Bill settle");
                    });
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Insufficient funds in Personal Spend wallet!"), backgroundColor: Colors.red));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A4E1A), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 44)),
                child: const Text("SECURELY PAY BILL"),
              ),
            ],
          ),
        );
      },
    );
  }

  // Multi bill payments sheets
  void _showBillPaymentsSheet(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("My Bills & Subscriptions", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.phone_android, color: Color(0xFFD1AA68)),
                title: const Text("Mobile Recharge"),
                subtitle: const Text("JIO Postpaid • Billed ₹399"),
                trailing: ElevatedButton(onPressed: () => _showPayBillFlow(context, state, "Mobile Recharge", 399.0), child: const Text("PAY")),
              ),
              ListTile(
                leading: const Icon(Icons.lightbulb, color: Color(0xFF7A4E1A)),
                title: const Text("Electricity Bill"),
                subtitle: const Text("BEST Power • Billed ₹1,250"),
                trailing: ElevatedButton(onPressed: () => _showPayBillFlow(context, state, "Electricity Bill", 1250.0), child: const Text("PAY")),
              ),
              ListTile(
                leading: const Icon(Icons.credit_card, color: Colors.blue),
                title: const Text("Credit Card"),
                subtitle: const Text("HDFC Visa • Billed ₹4,500"),
                trailing: ElevatedButton(onPressed: () => _showPayBillFlow(context, state, "Credit Card Bill", 4500.0), child: const Text("PAY")),
              ),
            ],
          ),
        );
      },
    );
  }

  // CIBIL check modal
  void _showCibilCheckDialog(BuildContext context, AppState state) {
    final nameCtrl = TextEditingController();
    final panCtrl = TextEditingController();
    final incomeCtrl = TextEditingController();

    if (state.loanEligibilityChecked) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("CIBIL Score Summary"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.loanApproved ? "Excellent CIBIL Rating" : "Needs Improvement",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text("Your Score: ${state.loanApproved ? 785 : 520}"),
              const SizedBox(height: 8),
              const Text("Check again later to see if your rating changes.", style: TextStyle(color: Colors.grey, fontSize: 11)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Check Credit Score"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Full Name (as on PAN)")),
              TextField(controller: panCtrl, decoration: const InputDecoration(labelText: "PAN Card Number")),
              TextField(controller: incomeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Monthly Income (₹)")),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                double inc = double.tryParse(incomeCtrl.text) ?? 0.0;
                state.checkLoanEligibility(nameCtrl.text, panCtrl.text, inc, "Salaried");
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Credit Bureau Checked! +200 Reward Coins earned!"), backgroundColor: Color(0xFFD1AA68)),
                );
              },
              child: const Text("CHECK FREE"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActiveProducts(BuildContext context, AppState state) {
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Your Active Products",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF8A8F96)),
        ),
        const SizedBox(height: 8),
        if (state.activeLoanAmount > 0)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              border: Border.all(color: const Color(0xFFF2F2F2)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Cash Loan Active", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A), fontSize: 13)),
                    Text("Remaining: ${currencyFormatter.format(state.remainingLoanBalance)}", style: const TextStyle(fontSize: 11, color: Color(0xFF8A8F96))),
                  ],
                ),
                ElevatedButton(
                  onPressed: () {
                    if (state.payEMI()) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("EMI Payment Successful!"), backgroundColor: Color(0xFFD1AA68)));
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Insufficient wallet balance!"), backgroundColor: Colors.red));
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A4E1A), foregroundColor: Colors.white, elevation: 0),
                  child: Text("Pay EMI: ${currencyFormatter.format(state.activeLoanEMI)}"),
                ),
              ],
            ),
          ),
        if (state.hasActiveInsurance) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              border: Border.all(color: const Color(0xFFF2F2F2)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Health Insurance Active", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A), fontSize: 13)),
                    Text("Plan: ${state.insurancePlanName}", style: const TextStyle(fontSize: 11, color: Color(0xFF8A8F96))),
                  ],
                ),
                ElevatedButton(
                  onPressed: () {
                    _showCertificateDialog(context, state);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A4E1A), foregroundColor: Colors.white, elevation: 0),
                  child: const Text("View Copy"),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _showCertificateDialog(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.verified, color: Color(0xFFD1AA68)),
              SizedBox(width: 8),
              Text("Insurance Certificate"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Aurel Protect Health Cover", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              Text("Plan: ${state.insurancePlanName}"),
              Text("Cover Sum: ₹${(state.insuranceCoverAmount / 100000).toStringAsFixed(0)} Lakhs"),
              Text("Premium Paid: ₹${state.insurancePremiumPaid.toStringAsFixed(0)} / yr"),
              Text("Status: ACTIVE"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  // --- EXPLORE AUREL ROW ---
  Widget _buildExploreAurelSection(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Explore Aurel",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF7A4E1A)),
            ),
            Container(
              width: 16,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD1AA68),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildExploreCard(
                title: "Cash Loan",
                hasAd: true,
                footer: "By Aurel Finserv",
                illustration: _buildCashLoanIllustration(),
                onTap: () {
                  _showCibilCheckDialog(context, state);
                },
              ),
              const SizedBox(width: 12),
              _buildExploreCard(
                title: "Car & Bike\nInsurance",
                illustration: _buildInsuranceIllustration(),
                onTap: () {
                  _showBuyInsuranceFlow(context, state, "Car & Bike Insurance", 4500.0);
                },
              ),
              const SizedBox(width: 12),
              _buildExploreCard(
                title: "Mutual\nFund",
                illustration: _buildMutualFundIllustration(),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Explore Mutual Funds in the Investment tab!")),
                  );
                },
              ),
              const SizedBox(width: 12),
              _buildExploreCard(
                title: "Health\nInsurance",
                badgeText: "0% GST",
                badgeColor: const Color(0xFFD1AA68),
                illustration: _buildHealthIllustration(),
                onTap: () {
                  _showBuyInsuranceFlow(context, state, "Health Insurance Complete", 9500.0);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExploreCard({
    required String title,
    bool hasAd = false,
    String? footer,
    String? badgeText,
    Color? badgeColor,
    required Widget illustration,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 104,
        height: 154,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFD9D9D9)),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: Stack(
          children: [
            if (hasAd)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9D9D9),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: const Text(
                    "Ad",
                    style: TextStyle(fontSize: 8, color: Color(0xFF8A8F96), fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            if (badgeText != null)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: badgeColor ?? const Color(0xFFD1AA68),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF7A4E1A),
                    height: 1.2,
                  ),
                ),
                const Spacer(),
                Center(child: illustration),
                if (footer != null) ...[
                  const Spacer(),
                  Text(
                    footer,
                    style: const TextStyle(fontSize: 7, color: Color(0xFF8A8F96), fontWeight: FontWeight.w500),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashLoanIllustration() {
    return SizedBox(
      height: 52,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 48,
            height: 24,
            decoration: const BoxDecoration(
              color: Color(0xFFF2F2F2),
              borderRadius: BorderRadius.vertical(top: Radius.elliptical(24, 12)),
            ),
          ),
          Positioned(
            bottom: 2,
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFF7A4E1A),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                "₹",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsuranceIllustration() {
    return SizedBox(
      height: 52,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 2,
            bottom: 2,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: 22,
                  height: 14,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1AA68),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Container(width: 4, height: 12, color: const Color(0xFFD1AA68)),
              ],
            ),
          ),
          Positioned(
            right: 2,
            bottom: 0,
            child: Container(
              width: 28,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFF7A4E1A),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMutualFundIllustration() {
    return SizedBox(
      height: 52,
      width: 52,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(width: 8, height: 16, decoration: BoxDecoration(color: const Color(0xFFE8CB8F), borderRadius: BorderRadius.circular(2))),
              Container(width: 8, height: 26, decoration: BoxDecoration(color: const Color(0xFFE8CB8F), borderRadius: BorderRadius.circular(2))),
              Container(width: 8, height: 36, decoration: BoxDecoration(color: const Color(0xFFD1AA68), borderRadius: BorderRadius.circular(2))),
            ],
          ),
          Positioned(
            right: 0,
            top: 4,
            child: const Icon(Icons.trending_up, color: Color(0xFFD1AA68), size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthIllustration() {
    return SizedBox(
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 48,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          const Icon(Icons.shield_outlined, color: Color(0xFFD1AA68), size: 36),
          const Icon(Icons.add, color: Color(0xFFD1AA68), size: 16),
        ],
      ),
    );
  }

  void _showBuyInsuranceFlow(BuildContext context, AppState state, String planName, double cost) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Buy $planName", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 10),
              Text("Instant insurance cover, 100% paperless approval.", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Premium per Year:", style: TextStyle(color: Colors.grey)),
                  Text("₹${cost.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFD1AA68))),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (state.upiWalletBalance >= cost) {
                    state.purchaseInsurance(planName, 500000.0, cost);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("$planName activated successfully!"), backgroundColor: const Color(0xFFD1AA68)),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Insufficient wallet balance!"), backgroundColor: Colors.red),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A4E1A), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 44)),
                child: const Text("PROCEED TO SECURE COVER"),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- UTILITY CARDS ROW ---
  Widget _buildUtilityCardsRow(BuildContext context, AppState state) {
    return Row(
      children: [
        // Money Manager Card
        Expanded(
          child: InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Money Manager: Tracking your transactions dynamically.")),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD9D9D9)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFD9D9D9)),
                    ),
                    child: const Icon(Icons.saved_search, color: Color(0xFF7A4E1A), size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Money Manager",
                          style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A)),
                        ),
                        const Text(
                          "Get insights",
                          style: TextStyle(fontSize: 10, color: Color(0xFF8A8F96)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // CIBIL Score Card
        Expanded(
          child: InkWell(
            onTap: () {
              _showCibilCheckDialog(context, state);
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD9D9D9)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFD9D9D9)),
                    ),
                    child: const Icon(Icons.speed, color: Color(0xFF7A4E1A), size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "CIBIL Score",
                          style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A)),
                        ),
                        const Text(
                          "Check for free",
                          style: TextStyle(fontSize: 10, color: Color(0xFF8A8F96)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- YOUR SPENDS CARD ---
  Widget _buildYourSpendsCard(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Your spends",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF7A4E1A)),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD9D9D9)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F2F2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF8A8F96), size: 24),
                        ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Color(0xFFD1AA68),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_downward, color: Colors.white, size: 8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Text(
                                "₹3,339.72 less ",
                                style: TextStyle(color: Color(0xFFD1AA68), fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                            ],
                          ),
                          const Text(
                            "Spends than last month",
                            style: TextStyle(color: Color(0xFF8A8F96), fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Color(0xFF8A8F96)),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const BoxDecoration(
                  color: Color(0xFFF2F2F2),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
                ),
                child: const Text(
                  "Total spends in June: ₹5,372.39",
                  style: TextStyle(color: Color(0xFF8A8F96), fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- SPONSORED PRODUCTS SECTION ---
  Widget _buildSponsoredSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Sponsored products",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF7A4E1A)),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          height: 160,
          decoration: BoxDecoration(
            color: const Color(0xFFE8CB8F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD9D9D9)),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFE8CB8F),
                Color(0xFFE8CB8F),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F2F2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFD1AA68)),
                        ),
                        child: const Text(
                          "GADGET LANE",
                          style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: Color(0xFF7A4E1A)),
                        ),
                      ),
                      const Spacer(),
                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w900, color: const Color(0xFF7A4E1A)),
                          children: const [
                            TextSpan(text: "MINI\n", style: TextStyle(color: Color(0xFF7A4E1A))),
                            TextSpan(text: "DESK FAN", style: TextStyle(fontSize: 22, color: Color(0xFF7A4E1A))),
                          ],
                        ),
                      ),
                      const Text(
                        "7 SPEED MODES",
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF7A4E1A)),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: const [
                          Text(
                            "Ad",
                            style: TextStyle(fontSize: 8, color: Color(0xFF8A8F96), fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 16,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: SizedBox(
                      width: 100,
                      height: 120,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(color: const Color(0xFFD9D9D9), width: 3),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                ...List.generate(5, (index) {
                                  return Transform.rotate(
                                    angle: (index * 2 * pi / 5) + 0.5,
                                    child: Container(
                                      width: 8,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF7A4E1A).withOpacity(0.8),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  );
                                }),
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE8CB8F),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            child: Column(
                              children: [
                                Container(
                                  width: 6,
                                  height: 36,
                                  color: const Color(0xFFD9D9D9),
                                ),
                                Container(
                                  width: 44,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF7A4E1A),
                                    borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
                                  ),
                                ),
                              ],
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
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFD9D9D9)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                "Gadget Lane",
                style: TextStyle(fontSize: 11, color: Color(0xFF8A8F96)),
              ),
              Text(
                "LED Fan Only at ₹399 >",
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 14, height: 4, decoration: BoxDecoration(color: Colors.purple[700], borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 4),
            Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildSubAdCard(
                title: "Credit\ncards",
                logoWidget: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 20,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.orange[200],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 20,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.blue[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSubAdCard(
                title: "Sponsored\nproducts",
                logoWidget: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: const [
                    Icon(Icons.stars, color: Color(0xFFD1AA68), size: 14),
                    SizedBox(width: 2),
                    Icon(Icons.bolt, color: Color(0xFFD1AA68), size: 14),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubAdCard({required String title, required Widget logoWidget}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F2),
                borderRadius: BorderRadius.circular(2),
              ),
              child: const Text("Ad", style: TextStyle(fontSize: 7, color: Color(0xFF8A8F96), fontWeight: FontWeight.bold)),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF7A4E1A),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(),
                  logoWidget,
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- SAFETY AND FOOTER SECTION ---
  Widget _buildSafetyAndFooterSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("UPI Safety: Avoid sharing PINs with anyone.")),
            );
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: const [
                Icon(Icons.shield_outlined, color: Color(0xFF8A8F96), size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Learn about UPI safety",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A)),
                  ),
                ),
                Icon(Icons.chevron_right, color: Color(0xFF8A8F96), size: 18),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_circle_fill, color: Colors.grey[700], size: 32),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Trusted by",
                        style: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const Text(
                        "over 4 Cr Indians",
                        style: TextStyle(color: Color(0xFF7A4E1A), fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Icon(Icons.verified_outlined, color: Colors.grey[500], size: 14),
                      const SizedBox(width: 4),
                      Text("PCI DSS COMPLIANT", style: TextStyle(color: Colors.grey[600], fontSize: 9, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Container(width: 1, height: 10, color: Colors.grey[400]),
                  const SizedBox(width: 16),
                  Row(
                    children: [
                      Icon(Icons.lock_outline, color: Colors.grey[500], size: 14),
                      const SizedBox(width: 4),
                      Text("ISO 27001 CERTIFIED", style: TextStyle(color: Colors.grey[600], fontSize: 9, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- REFER & EARN SECTION ---
  Widget _buildReferAndEarnSection(BuildContext context, AppState state) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 24, left: 16, right: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "Refer & Earn",
            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w900, color: const Color(0xFF7A4E1A)),
          ),
          const SizedBox(height: 4),
          const Text(
            "Refer your friends and earn coins!",
            style: TextStyle(fontSize: 12, color: Color(0xFF8A8F96), fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              state.earnCoins(10000);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Coins added! +10,000 Aurel Coins received!"), backgroundColor: Color(0xFFD1AA68)),
              );
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFD9D9D9)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              backgroundColor: Colors.white,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Get flat ",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A)),
                ),
                const Icon(Icons.monetization_on, color: Color(0xFFD1AA68), size: 16),
                const SizedBox(width: 4),
                const Text(
                  "10,000 ",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A)),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFF8A8F96), size: 16),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 140,
                  height: 100,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFF2F2F2), width: 2),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildDrawingAvatar(Icons.person_outline),
                      const SizedBox(width: 32),
                      Transform.translate(
                        offset: const Offset(0, -30),
                        child: _buildDrawingAvatar(Icons.person_outline, isHighlighted: true),
                      ),
                      const SizedBox(width: 32),
                      _buildDrawingAvatar(Icons.person_outline),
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

  Widget _buildDrawingAvatar(IconData icon, {bool isHighlighted = false}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFD9D9D9) : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD9D9D9), width: 1.5),
        boxShadow: isHighlighted
            ? [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 2))]
            : [],
      ),
      child: Icon(icon, color: const Color(0xFF8A8F96), size: 20),
    );
  }

  Widget _buildKycBanner(BuildContext context, AppState state) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF2F2F2), // Silver Highlight
            Color(0xFFD9D9D9), // Light Silver
            Color(0xFFBFC3C8), // Medium Silver
            Color(0xFF8A8F96), // Dark Silver Shadow
          ],
          stops: [0.0, 0.35, 0.70, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF7A4E1A), width: 1.0),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Color(0xFFD9D9D9), shape: BoxShape.circle),
            child: const Icon(Icons.verified_user_outlined, color: Color(0xFF7A4E1A), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "RBI KYC Verification Pending",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF7A4E1A)),
                ),
                const SizedBox(height: 2),
                const Text(
                  "Verify identity to unlock auto-salary splits & wallet auto-budget rules.",
                  style: TextStyle(fontSize: 10, color: Color(0xFF7A4E1A), fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _showKycStepperSheet(context, state),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7A4E1A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              minimumSize: const Size(60, 30),
              elevation: 0,
            ),
            child: Text(
              "Verify Now",
              style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showKycStepperSheet(BuildContext context, AppState state) {
    int currentStep = 0;
    final aadhaarController = TextEditingController();
    final otpController = TextEditingController();
    final panController = TextEditingController();
    final accountController = TextEditingController();
    final ifscController = TextEditingController();
    
    bool showOtpField = false;
    bool isVerifyingAadhaar = false;
    bool isVerifyingPAN = false;
    bool isPennyDropping = false;
    bool pennyDropSuccess = false;
    bool isScanningFace = false;
    bool faceScanSuccess = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            Widget stepContent;
            
            if (currentStep == 0) {
              stepContent = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Step 1 of 4: Verify Aadhaar Identity", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF7A4E1A))),
                  const SizedBox(height: 12),
                  TextField(
                    controller: aadhaarController,
                    keyboardType: TextInputType.number,
                    maxLength: 12,
                    decoration: const InputDecoration(
                      hintText: "Enter 12-Digit Aadhaar Number",
                      prefixIcon: Icon(Icons.fingerprint),
                      border: OutlineInputBorder(),
                      isDense: true,
                      counterText: "",
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (showOtpField) ...[
                    TextField(
                      controller: otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        hintText: "Enter 6-Digit SMS OTP",
                        prefixIcon: Icon(Icons.lock_open),
                        border: OutlineInputBorder(),
                        isDense: true,
                        counterText: "",
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (isVerifyingAadhaar)
                    const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
                  else
                    ElevatedButton(
                      onPressed: () {
                        if (!showOtpField) {
                          if (aadhaarController.text.length == 12) {
                            setModalState(() {
                              isVerifyingAadhaar = true;
                            });
                            Future.delayed(const Duration(milliseconds: 1200), () {
                              setModalState(() {
                                isVerifyingAadhaar = false;
                                showOtpField = true;
                              });
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Aadhaar must be exactly 12 digits.")));
                          }
                        } else {
                          if (otpController.text.length == 6) {
                            setModalState(() {
                              isVerifyingAadhaar = true;
                            });
                            Future.delayed(const Duration(milliseconds: 1000), () {
                              setModalState(() {
                                isVerifyingAadhaar = false;
                                currentStep = 1;
                              });
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter a valid 6-digit OTP.")));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7A4E1A),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(showOtpField ? "VERIFY OTP" : "REQUEST OTP"),
                    ),
                ],
              );
            }
            else if (currentStep == 1) {
              stepContent = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Step 2 of 4: RBI PAN Verification", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF7A4E1A))),
                  const SizedBox(height: 12),
                  TextField(
                    controller: panController,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 10,
                    decoration: const InputDecoration(
                      hintText: "Enter 10-Digit PAN (e.g. ABCDE1234F)",
                      prefixIcon: Icon(Icons.credit_card),
                      border: OutlineInputBorder(),
                      isDense: true,
                      counterText: "",
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (isVerifyingPAN)
                    const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
                  else
                    ElevatedButton(
                      onPressed: () {
                        if (panController.text.length == 10) {
                          setModalState(() {
                            isVerifyingPAN = true;
                          });
                          Future.delayed(const Duration(milliseconds: 1200), () {
                            setModalState(() {
                              isVerifyingPAN = false;
                              currentStep = 2;
                            });
                          });
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("PAN must be exactly 10 characters.")));
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7A4E1A),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("VALIDATE PAN"),
                    ),
                ],
              );
            }
            else if (currentStep == 2) {
              stepContent = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Step 3 of 4: Primary Bank Account & Penny-Drop", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF7A4E1A))),
                  const SizedBox(height: 12),
                  if (!pennyDropSuccess) ...[
                    TextField(
                      controller: accountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: "Enter Bank Account Number",
                        prefixIcon: Icon(Icons.account_balance),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: ifscController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        hintText: "Enter Bank IFSC Code (e.g. HDFC0001234)",
                        prefixIcon: Icon(Icons.code),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (isPennyDropping)
                      const Center(
                        child: Column(
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 6),
                            Text("Initiating ₹1 penny-drop verification...", style: TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                      )
                    else
                      ElevatedButton(
                        onPressed: () {
                          if (accountController.text.isNotEmpty && ifscController.text.isNotEmpty) {
                            setModalState(() {
                              isPennyDropping = true;
                            });
                            Future.delayed(const Duration(milliseconds: 1800), () {
                              setModalState(() {
                                isPennyDropping = false;
                                pennyDropSuccess = true;
                              });
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all bank details.")));
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7A4E1A),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("LINK & VERIFY BANK ACCOUNT"),
                      ),
                  ] else ...[
                    Center(
                      child: Column(
                        children: [
                          const Icon(Icons.check_circle, color: Color(0xFFD1AA68), size: 56),
                          const SizedBox(height: 10),
                          Text("Penny-Drop Success!", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: const Color(0xFF7A4E1A))),
                          const SizedBox(height: 4),
                          const Text(
                            "₹1 successfully deposited in your account. Account Holder: PATEL K. Bank verified via Account Aggregator.",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11, color: Color(0xFF8A8F96)),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              setModalState(() {
                                currentStep = 3;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7A4E1A),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 44),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text("PROCEED TO VIDEO KYC"),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            }
            else {
              stepContent = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Step 4 of 4: Live Video KYC Selfie Check", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF7A4E1A))),
                  const SizedBox(height: 12),
                  if (!faceScanSuccess) ...[
                    Center(
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.blueAccent, width: 2),
                          color: Colors.black12,
                        ),
                        child: isScanningFace
                            ? Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Icon(Icons.face, size: 64, color: Colors.blueAccent),
                                  Positioned(
                                    top: 30,
                                    child: Container(
                                      width: 120,
                                      height: 2,
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ],
                              )
                            : const Icon(Icons.videocam_outlined, size: 48, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Center(
                      child: Text(
                        "Read aloud: \"My name is Patel and digits: 9 8 4 1\"",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (isScanningFace)
                      const Center(
                        child: Column(
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 4),
                            Text("Analyzing facial coordinates...", style: TextStyle(fontSize: 9, color: Colors.grey)),
                          ],
                        ),
                      )
                    else
                      ElevatedButton(
                        onPressed: () {
                          setModalState(() {
                            isScanningFace = true;
                          });
                          Future.delayed(const Duration(milliseconds: 2000), () {
                            setModalState(() {
                              isScanningFace = false;
                              faceScanSuccess = true;
                            });
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7A4E1A),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("START VIDEO RECORDING"),
                      ),
                  ] else ...[
                    Center(
                      child: Column(
                        children: [
                          const Icon(Icons.check_circle, color: Color(0xFFD1AA68), size: 56),
                          const SizedBox(height: 10),
                          Text("Video KYC Approved!", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: const Color(0xFF7A4E1A))),
                          const SizedBox(height: 4),
                          const Text(
                            "Live face match: 99.4%. SEBI compliant profile generated successfully.",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11, color: Color(0xFF8A8F96)),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              state.completeKYC(
                                panController.text.isNotEmpty ? panController.text : "ABCDE1234F",
                                aadhaarController.text.isNotEmpty ? aadhaarController.text : "123456789012",
                                "Patel K.",
                              );
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("KYC Verified! Account activated."), backgroundColor: Color(0xFFD1AA68)),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD1AA68),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 44),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text("FINISH & ACTIVATE ACCOUNT"),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            }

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
                        Text(
                          "RBI/SEBI Onboarding KYC",
                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF7A4E1A)),
                        ),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                      ],
                    ),
                    const Divider(height: 20, color: Color(0xFFF2F2F2)),
                    stepContent,
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSalaryControlCenter(BuildContext context, AppState state) {
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.account_balance_wallet, color: Color(0xFFD1AA68), size: 20),
                  SizedBox(width: 8),
                  Text(
                    "Salary Control Center",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF7A4E1A)),
                  ),
                ],
              ),
              InkWell(
                onTap: () => _showSalarySetupSheet(context, state),
                child: Text(
                  "Configure rules",
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFFD1AA68), decoration: TextDecoration.underline),
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: Color(0xFFF2F2F2)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("EXPECTED SALARY", style: TextStyle(color: Colors.grey, fontSize: 10)),
                  const SizedBox(height: 2),
                  Text(
                    currencyFormatter.format(state.expectedSalaryAmount),
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w900, fontSize: 15, color: const Color(0xFF7A4E1A)),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("CREDIT DAY", style: TextStyle(color: Colors.grey, fontSize: 10)),
                  const SizedBox(height: 2),
                  Text(
                    "Day ${state.expectedSalaryDate}",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF7A4E1A)),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("DETECTION KEYWORD", style: TextStyle(color: Colors.grey, fontSize: 10)),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFFF2F2F2), borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      state.salaryKeyword,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFD1AA68)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: state.kycComplete
                ? () {
                    state.runSalaryAutoAllocation(state.expectedSalaryAmount);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Simulated credit of ₹${state.expectedSalaryAmount.toStringAsFixed(0)} salary successfully split into virtual wallets!"),
                        backgroundColor: const Color(0xFFD1AA68),
                      ),
                    );
                  }
                : () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please complete KYC first to simulate salary split allocation!"), backgroundColor: Colors.red),
                    );
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: state.kycComplete ? const Color(0xFF7A4E1A) : const Color(0xFFD9D9D9),
              foregroundColor: state.kycComplete ? Colors.white : Colors.grey,
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.autorenew_outlined, size: 16),
                const SizedBox(width: 6),
                Text(
                  "Simulate Salary Credit",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSalarySetupSheet(BuildContext context, AppState state) {
    double tempAmount = state.expectedSalaryAmount;
    double tempDate = state.expectedSalaryDate.toDouble();
    final keywordController = TextEditingController(text: state.salaryKeyword);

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
                  Text(
                    "Salary Detection Settings",
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF7A4E1A)),
                  ),
                  const Divider(height: 20, color: Color(0xFFF2F2F2)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Salary Amount", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      Text("₹${tempAmount.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF7A4E1A))),
                    ],
                  ),
                  Slider(
                    value: tempAmount,
                    min: 10000,
                    max: 300000,
                    divisions: 29,
                    activeColor: const Color(0xFFD1AA68),
                    onChanged: (val) {
                      setModalState(() {
                        tempAmount = val;
                      });
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Salary Expected Date", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      Text("Day ${tempDate.round()}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFD1AA68))),
                    ],
                  ),
                  Slider(
                    value: tempDate,
                    min: 1,
                    max: 28,
                    divisions: 27,
                    activeColor: const Color(0xFFD1AA68),
                    onChanged: (val) {
                      setModalState(() {
                        tempDate = val;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text("Transaction Keyword Detection", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: keywordController,
                    decoration: const InputDecoration(
                      hintText: "Eg. SALARY CREDIT, HDFC SALARY",
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      state.configureSalarySettings(tempAmount, tempDate.round(), keywordController.text.trim());
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Salary rules saved successfully!"), backgroundColor: Color(0xFFD1AA68)),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7A4E1A),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text("SAVE SPLIT ALLOCATION RULES"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showNotificationsDialog(BuildContext context) {
    final state = StateProvider.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Notifications",
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF7A4E1A)),
                      ),
                      if (state.notifications.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              state.notifications.clear();
                              state.addNotification("Notifications Cleared", "All notification history has been erased.", "system");
                            });
                          },
                          child: const Text("Clear All", style: TextStyle(color: Colors.red, fontSize: 11)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: state.notifications.isEmpty
                        ? Center(
                            child: Text(
                              "No notifications yet",
                              style: TextStyle(color: Colors.grey[400], fontSize: 12),
                            ),
                          )
                        : ListView.builder(
                            itemCount: state.notifications.length,
                            itemBuilder: (context, index) {
                              final item = state.notifications[index];
                              IconData icon = Icons.info_outline;
                              Color color = Colors.blue;
                              if (item['type'] == 'kyc') {
                                icon = Icons.verified_user;
                                color = Colors.green;
                              } else if (item['type'] == 'salary') {
                                icon = Icons.account_balance;
                                color = Colors.purple;
                              } else if (item['type'] == 'mandate') {
                                icon = Icons.autorenew;
                                color = Colors.orange;
                              } else if (item['type'] == 'spend') {
                                icon = Icons.payment;
                                color = Colors.red;
                              }
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(icon, color: color, size: 18),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['title'] ?? "",
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Color(0xFF7A4E1A)),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item['body'] ?? "",
                                            style: const TextStyle(fontSize: 10, color: Color(0xFF8A8F96)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTransactionHistoryButton(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const HistoryScreen()),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD9D9D9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFF2F2F2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.history, color: Color(0xFF7A4E1A), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Transaction History",
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF7A4E1A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    "View all your payments and transactions",
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF8A8F96),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF8A8F96), size: 20),
          ],
        ),
      ),
    );
  }
}

// Custom Painter to draw CIBIL gauge arc
class CibilGaugePainter extends CustomPainter {
  final int score;
  CibilGaugePainter({required this.score});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 4, size.width, size.height * 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    // Draw background grey arc
    paint.color = const Color(0xFFD9D9D9);
    canvas.drawArc(rect, pi, pi, false, paint);

    // Draw progress arc
    if (score > 0) {
      paint.color = score > 600 ? const Color(0xFFD1AA68) : const Color(0xFF7A4E1A);
      double percent = (score - 300) / 600.0; // standard CIBIL range is 300 - 900
      if (percent < 0.1) percent = 0.1;
      if (percent > 1.0) percent = 1.0;
      canvas.drawArc(rect, pi, pi * percent, false, paint);
    } else {
      // empty score draws grey arc with a minor red/orange highlight indicator
      paint.color = const Color(0xFFE8CB8F);
      canvas.drawArc(rect, pi, pi * 0.25, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
