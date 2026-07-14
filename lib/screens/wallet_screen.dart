import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/app_state.dart';


class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _bonusAmountController = TextEditingController(text: "50000");

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _bonusAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    final personalWallet = state.virtualWallets.firstWhere(
      (w) => w['category'] == 'personal' || w['name'] == 'Personal Spend',
      orElse: () => {'balance': 0.0},
    );
    double personalSpendBalance = (personalWallet['balance'] as num).toDouble();

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        title: Text(
          'Aurel Virtual Ledger',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w900, fontSize: 20, color: const Color(0xFF7A4E1A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFD1AA68),
          labelColor: const Color(0xFF7A4E1A),
          unselectedLabelColor: const Color(0xFF8A8F96),
          labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: "My Wallets"),
            Tab(text: "Automation & Rules"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: My Wallets list
          _buildMyWalletsTab(context, state, personalSpendBalance, currencyFormatter),

          // Tab 2: Automation & Rules settings
          _buildRulesTab(context, state, currencyFormatter),
        ],
      ),
    );
  }

  // --- TAB 1: MY WALLETS ---
  Widget _buildMyWalletsTab(BuildContext context, AppState state, double personalSpendBalance, NumberFormat currencyFormatter) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Personal spend card
          _buildBalanceCard(context, state, personalSpendBalance, currencyFormatter),
          const SizedBox(height: 24),

          // Section Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Purpose-Led Virtual Wallets",
                style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 15, color: const Color(0xFF7A4E1A)),
              ),
              InkWell(
                onTap: () => _showCreateWalletDialog(context, state),
                child: Row(
                  children: const [
                    Icon(Icons.add, size: 14, color: Color(0xFFD1AA68)),
                    SizedBox(width: 4),
                    Text(
                      "Add Wallet",
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFD1AA68)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // List of Purpose wallets
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.virtualWallets.length,
            itemBuilder: (context, index) {
              final wallet = state.virtualWallets[index];
              return _buildWalletCard(context, state, wallet, currencyFormatter);
            },
          ),
        ],
      ),
    );
  }

  // Balanced Liquid Card
  Widget _buildBalanceCard(BuildContext context, AppState state, double balance, NumberFormat currencyFormatter) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE8CB8F),
            Color(0xFFD1AA68),
            Color(0xFF7A4E1A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: const Color(0xFFD1AA68).withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "LIQUID SPEND ACCOUNT",
                style: GoogleFonts.outfit(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: 1.0),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.payment, color: Colors.white, size: 10),
                    SizedBox(width: 4),
                    Text("UPI Liquid", style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            currencyFormatter.format(state.upiWalletBalance),
            style: GoogleFonts.outfit(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
          ),
          const Text(
            "Divided virtually into purpose-led ledgers below",
            style: TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _showDepositDialog(context, state),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF7A4E1A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.add_card, size: 14),
                      SizedBox(width: 6),
                      Text("Add Money", style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _showUpiPayDialog(context, state),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white30),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.send_rounded, size: 14),
                      SizedBox(width: 6),
                      Text("UPI Send", style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // Purpose Wallet Rendering Card
  Widget _buildWalletCard(BuildContext context, AppState state, Map<String, dynamic> wallet, NumberFormat currencyFormatter) {
    final name = wallet['name'] ?? '';
    final balance = (wallet['balance'] as num).toDouble();
    final value = (wallet['value'] as num).toDouble();
    final type = wallet['type'] ?? '';
    final category = wallet['category'] ?? 'custom';
    final isPaused = wallet['isPaused'] ?? false;
    final goalTarget = (wallet['goalTarget'] as num?)?.toDouble() ?? 0.0;
    final monthlyLimit = (wallet['monthlyLimit'] as num?)?.toDouble() ?? 0.0;
    final monthlyUsage = (wallet['monthlyUsage'] as num?)?.toDouble() ?? 0.0;

    // Pick Icon
    IconData icon = Icons.folder_open;
    Color color = const Color(0xFF7A4E1A);
    if (category == 'personal') {
      icon = Icons.payment_rounded;
    } else if (category == 'rent') {
      icon = Icons.home_work_rounded;
    } else if (category == 'emi') {
      icon = Icons.account_balance_rounded;
    } else if (category == 'sip') {
      icon = Icons.trending_up_rounded;
    } else if (category == 'emergency') {
      icon = Icons.lock_clock_rounded;
      color = Colors.redAccent;
    } else if (category == 'home') {
      icon = Icons.family_restroom_rounded;
    } else if (category == 'insurance') {
      icon = Icons.shield_rounded;
    } else if (category == 'tax') {
      icon = Icons.receipt_long_rounded;
    } else if (category == 'travel') {
      icon = Icons.flight_takeoff_rounded;
    }

    // Allocation String
    String ruleStr = "";
    if (type == 'fixed') {
      ruleStr = "Fixed: ${currencyFormatter.format(value)}/mo";
    } else if (type == 'percentage') {
      ruleStr = "Percentage: ${value.toStringAsFixed(0)}% of salary";
    } else {
      ruleStr = "Remainder Split";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isPaused ? Colors.grey.shade300 : const Color(0xFFD9D9D9)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFF2F2F2),
                radius: 18,
                child: Icon(icon, color: isPaused ? Colors.grey : color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isPaused ? Colors.grey : const Color(0xFF7A4E1A),
                          ),
                        ),
                        if (isPaused) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(4)),
                            child: const Text("PAUSED", style: TextStyle(fontSize: 8, color: Colors.grey, fontWeight: FontWeight.bold)),
                          )
                        ]
                      ],
                    ),
                    Text(ruleStr, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
              ),
              Text(
                currencyFormatter.format(balance),
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: isPaused ? Colors.grey : const Color(0xFF7A4E1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Goal/Usage Progress Bar
          if (goalTarget > 0) ...[
            _buildProgressBar(balance, goalTarget, "Goal Saved: ", currencyFormatter),
            const SizedBox(height: 10),
          ] else if (monthlyLimit > 0) ...[
            _buildProgressBar(monthlyUsage, monthlyLimit, "Monthly Spends limit: ", currencyFormatter, isUsage: true),
            const SizedBox(height: 10),
          ],

          // Upcoming info / config specifics
          _buildWalletDetailsWidget(wallet, currencyFormatter),

          // Divider
          const Divider(height: 16, color: Color(0xFFF2F2F2)),

          // Last Transaction Info & Configure Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.history_toggle_off, size: 10, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        "Last: ${wallet['lastTransactionTitle'] ?? 'No transfers yet'} (${(wallet['lastTransactionType'] == 'credit' ? '+' : '-')}₹${((wallet['lastTransactionAmount'] ?? 0.0) as num).toStringAsFixed(0)})",
                        style: const TextStyle(fontSize: 9.5, color: Colors.grey, fontStyle: FontStyle.italic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => _showConfigureWalletSheet(context, state, wallet),
                child: Text(
                  "Configure",
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFD1AA68),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildProgressBar(double current, double target, String labelPrefix, NumberFormat currencyFormatter, {bool isUsage = false}) {
    double ratio = target > 0 ? (current / target) : 0.0;
    int pct = (ratio * 100).round().clamp(0, 100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "$labelPrefix${currencyFormatter.format(current)} of ${currencyFormatter.format(target)}",
              style: const TextStyle(fontSize: 9.5, color: Colors.blueGrey, fontWeight: FontWeight.w600),
            ),
            Text(
              "$pct%",
              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: isUsage ? const Color(0xFF7A4E1A) : const Color(0xFFD1AA68)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: ratio.clamp(0.0, 1.0),
          backgroundColor: const Color(0xFFF2F2F2),
          color: isUsage ? const Color(0xFF7A4E1A) : const Color(0xFFD1AA68),
          minHeight: 5,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  // Renders specific upcoming payment configuration text or active items
  Widget _buildWalletDetailsWidget(Map<String, dynamic> wallet, NumberFormat currencyFormatter) {
    final category = wallet['category'] ?? '';

    if (category == 'rent') {
      final landlord = wallet['landlordName'] ?? 'Not set';
      final upi = wallet['landlordUpi'] ?? 'Not set';
      return Text(
        "Landlord Auto Transfer: $landlord ($upi)",
        style: const TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.w500),
      );
    } else if (category == 'emi') {
      List<dynamic> loans = [];
      if (wallet['loans'] != null) {
        try {
          loans = jsonDecode(wallet['loans']);
        } catch (_) {}
      }
      if (loans.isEmpty) return const Text("No active EMIs configured", style: TextStyle(fontSize: 10, color: Colors.grey));
      final loan = loans.first;
      return Text(
        "Upcoming Auto EMI: ${loan['name']} - ${currencyFormatter.format(loan['amount'])} due ${loan['dueDate']} (${loan['status']})",
        style: const TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.w500),
      );
    } else if (category == 'sip') {
      List<dynamic> sips = [];
      if (wallet['sips'] != null) {
        try {
          sips = jsonDecode(wallet['sips']);
        } catch (_) {}
      }
      if (sips.isEmpty) return const Text("No active Auto SIPs configured", style: TextStyle(fontSize: 10, color: Colors.grey));
      final sipNames = sips.map((s) => "${s['name']} (${currencyFormatter.format(s['amount'])})").join(" • ");
      return Text(
        "SIP Plan: $sipNames",
        style: const TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.w500),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else if (category == 'home') {
      List<dynamic> bens = [];
      if (wallet['beneficiaries'] != null) {
        try {
          bens = jsonDecode(wallet['beneficiaries']);
        } catch (_) {}
      }
      if (bens.isEmpty) return const Text("No beneficiaries registered", style: TextStyle(fontSize: 10, color: Colors.grey));
      final names = bens.map((b) => "${b['name']} (${currencyFormatter.format(b['amount'])})").join(" • ");
      return Text(
        "Auto recurring transfers: $names",
        style: const TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.w500),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else if (category == 'emergency') {
      final isLocked = wallet['isLocked'] ?? false;
      return Row(
        children: [
          Icon(isLocked ? Icons.lock : Icons.lock_open, size: 10, color: Colors.redAccent),
          const SizedBox(width: 4),
          Text(
            isLocked ? "Emergency Lock: ACTIVE (Needs review check to withdraw)" : "Emergency Lock: INACTIVE",
            style: const TextStyle(fontSize: 10, color: Colors.redAccent, fontWeight: FontWeight.w600),
          ),
        ],
      );
    } else if (category == 'travel') {
      final tripName = wallet['tripName'] ?? 'Vacation';
      final countdown = wallet['tripCountdownDays'] ?? 0;
      return Text(
        "Target Goal for '$tripName' • $countdown Days Left!",
        style: const TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.w500),
      );
    } else if (category == 'insurance') {
      return const Text(
        "Insurance Premium Reserve (Health & Vehicle)",
        style: TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.w500),
      );
    } else if (category == 'tax') {
      return const Text(
        "Taxes Saving Buffer (Income Tax & GST Planning)",
        style: TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.w500),
      );
    }

    return const Text(
      "Custom purpose allocation reserve",
      style: TextStyle(fontSize: 10, color: Colors.blueGrey),
    );
  }

  // --- TAB 2: AUTOMATION & RULES ---
  Widget _buildRulesTab(BuildContext context, AppState state, NumberFormat currencyFormatter) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section 1: Salary configure
          Text(
            "Auto-Allocation Configuration",
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF7A4E1A)),
          ),
          const SizedBox(height: 10),
          _buildSalaryControlCenter(context, state, currencyFormatter),
          const SizedBox(height: 24),

          // Section 2: Simulator Actions
          Text(
            "Interactive Simulation Engine",
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF7A4E1A)),
          ),
          const SizedBox(height: 10),
          _buildSimulatorsCard(context, state),
          const SizedBox(height: 24),

          // Section 3: Smart Rules List
          Text(
            "Aurel Smart Rules Active",
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF7A4E1A)),
          ),
          const SizedBox(height: 10),
          _buildSmartRulesList(context, state),
        ],
      ),
    );
  }

  Widget _buildSalaryControlCenter(BuildContext context, AppState state, NumberFormat currencyFormatter) {
    return Container(
      padding: const EdgeInsets.all(16),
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
              Text(
                "SmartSalary Split Rules",
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF7A4E1A)),
              ),
              InkWell(
                onTap: () => _showSalarySetupSheet(context, state),
                child: Text(
                  "Modify Rules",
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: const Color(0xFFD1AA68), decoration: TextDecoration.underline),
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
                  const Text("EXPECTED SALARY", style: TextStyle(color: Colors.grey, fontSize: 9.5)),
                  const SizedBox(height: 2),
                  Text(currencyFormatter.format(state.expectedSalaryAmount), style: GoogleFonts.outfit(fontWeight: FontWeight.w900, fontSize: 15, color: const Color(0xFF7A4E1A))),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("CREDIT DAY", style: TextStyle(color: Colors.grey, fontSize: 9.5)),
                  const SizedBox(height: 2),
                  Text("Day ${state.expectedSalaryDate}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF7A4E1A))),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("KEYWORD MATCH", style: TextStyle(color: Colors.grey, fontSize: 9.5)),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(color: const Color(0xFFF2F2F2), borderRadius: BorderRadius.circular(4)),
                    child: Text(state.salaryKeyword, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFFD1AA68))),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSimulatorsCard(BuildContext context, AppState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: Column(
        children: [
          // Salary Credit
          ElevatedButton(
            onPressed: () {
              state.runSalaryAutoAllocation(state.expectedSalaryAmount);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Simulated Credit: ₹${state.expectedSalaryAmount.toStringAsFixed(0)} Salary credited and split!"),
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
                Icon(Icons.autorenew_outlined, size: 16),
                SizedBox(width: 8),
                Text("Simulate Salary Credit"),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Bonus split
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _bonusAmountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: "Bonus Amount",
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
                    double? amt = double.tryParse(_bonusAmountController.text);
                    if (amt != null && amt > 0) {
                      state.runBonusAllocation(amt);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Simulated Bonus of ₹$amt allocated 50/30/20!"), backgroundColor: const Color(0xFFD1AA68)),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD1AA68),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 42),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("Simulate Bonus"),
                ),
              )
            ],
          ),
          const SizedBox(height: 12),

          // Auto Sweep
          OutlinedButton(
            onPressed: () {
              state.runAutoSweep();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Auto Sweep triggered! Checked Surplus balances in Spend Wallet."), backgroundColor: Color(0xFFD1AA68)),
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

  Widget _buildSmartRulesList(BuildContext context, AppState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: Column(
        children: [
          _buildRuleTile(
            title: "If Salary > ₹100,000 Increase SIP by 5%",
            desc: "Automatically checks gross salary. If it crosses ₹100,000, the auto-allocation to your SIP wallet grows by 5% dynamically.",
            status: state.expectedSalaryAmount > 100000 ? "ACTIVE (Matches rules)" : "INACTIVE (Salary threshold not met)",
            color: state.expectedSalaryAmount > 100000 ? Colors.green : Colors.grey,
          ),
          const Divider(height: 20, color: Color(0xFFF2F2F2)),
          _buildRuleTile(
            title: "Bonus Split Formula (50/30/20 split)",
            desc: "Any lump sum transaction marked as a bonus is auto-divided: 50% SIP Investments, 30% Emergency savings, 20% Personal Spend.",
            status: "ACTIVE",
            color: Colors.green,
          ),
          const Divider(height: 20, color: Color(0xFFF2F2F2)),
          _buildRuleTile(
            title: "Auto Sweep Surplus at Month-End",
            desc: "Sweep all leftover liquid funds exceeding a ₹2,000 base threshold from Personal Spend. Sweeps 50% to Emergency Fund, 50% to SIP Wallet.",
            status: "ACTIVE",
            color: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildRuleTile({required String title, required String desc, required String status, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 12.5, color: const Color(0xFF7A4E1A)))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
              child: Text(status, style: TextStyle(fontSize: 8.5, color: color, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(desc, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  // --- INTERACTIVE DIALOGUES & SHEETS ---

  // Deposit liquid dialog
  void _showDepositDialog(BuildContext context, AppState state) {
    final amtController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Load Money to Main Bank Balance", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF7A4E1A))),
              const SizedBox(height: 12),
              TextField(
                controller: amtController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: "Enter amount", prefixText: "₹ ", border: OutlineInputBorder(), isDense: true),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  double? amt = double.tryParse(amtController.text);
                  if (amt != null && amt > 0) {
                    state.receiveUpiPayment("Manual Deposit", amt, "Deposited to Liquid account");
                    // Add to Personal Spend wallet balance too
                    for (var w in state.virtualWallets) {
                      if (w['category'] == 'personal' || w['name'] == 'Personal Spend') {
                        w['balance'] = (w['balance'] as num).toDouble() + amt;
                        break;
                      }
                    }
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("₹$amt added successfully!"), backgroundColor: const Color(0xFFD1AA68)));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD1AA68),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("ADD CASH"),
              )
            ],
          ),
        );
      },
    );
  }

  // Send money dialog
  void _showUpiPayDialog(BuildContext context, AppState state) {
    final targetController = TextEditingController();
    final amtController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("UPI Transfer", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF7A4E1A))),
              const SizedBox(height: 12),
              TextField(
                controller: targetController,
                decoration: const InputDecoration(hintText: "UPI ID or Phone (e.g. sharma@upi)", border: OutlineInputBorder(), isDense: true),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amtController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: "Amount (₹)", prefixText: "₹ ", border: OutlineInputBorder(), isDense: true),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  double? amt = double.tryParse(amtController.text);
                  String target = targetController.text.trim();
                  if (amt != null && amt > 0 && target.isNotEmpty) {
                    bool ok = state.makeUpiPayment(target, amt, "Transfers", "Payment sent via UPI");
                    if (ok) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("₹$amt sent to $target!"), backgroundColor: const Color(0xFFD1AA68)));
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Insufficient balance in Personal Spend Wallet!"), backgroundColor: Colors.red));
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD1AA68),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("PROCEED TO PAY"),
              )
            ],
          ),
        );
      },
    );
  }

  // Dynamic salary split settings sheet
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
                left: 20, right: 20, top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "SmartSalary Allocation Rules",
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF7A4E1A)),
                  ),
                  const Divider(height: 20, color: Color(0xFFF2F2F2)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Gross Salary Credit Amount", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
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
                      const Text("Salary Credit Date", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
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
                      hintText: "Eg. SALARY CREDIT, employer",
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
                    child: const Text("SAVE ENGINE RULES"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Create Wallet dialog
  void _showCreateWalletDialog(BuildContext context, AppState state) {
    final nameController = TextEditingController();
    final valController = TextEditingController();
    final goalController = TextEditingController();
    String selectedType = 'fixed';
    String selectedCat = 'custom';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Create Virtual Budget Ledger", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF7A4E1A))),
                    const Divider(height: 20, color: Color(0xFFF2F2F2)),
                    
                    const Text("Wallet Name", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(hintText: "Eg. Wedding Fund, Car Loan EMI", border: OutlineInputBorder(), isDense: true),
                    ),
                    const SizedBox(height: 12),

                    const Text("Wallet Category", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: selectedCat,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      items: const [
                        DropdownMenuItem(value: 'custom', child: Text('Custom Savings Goal')),
                        DropdownMenuItem(value: 'rent', child: Text('Rent Wallet')),
                        DropdownMenuItem(value: 'emi', child: Text('EMI / Loan Wallet')),
                        DropdownMenuItem(value: 'sip', child: Text('SIP / Investment Wallet')),
                        DropdownMenuItem(value: 'home', child: Text('Family Support Wallet')),
                        DropdownMenuItem(value: 'emergency', child: Text('Emergency Fund (Locked)')),
                        DropdownMenuItem(value: 'travel', child: Text('Travel Wallet')),
                        DropdownMenuItem(value: 'insurance', child: Text('Insurance Wallet')),
                        DropdownMenuItem(value: 'tax', child: Text('Tax Reserve Wallet')),
                      ],
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedCat = val);
                      },
                    ),
                    const SizedBox(height: 12),

                    const Text("Allocation Split Type", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setModalState(() => selectedType = 'fixed'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selectedType == 'fixed' ? const Color(0xFFF2F2F2) : Colors.white,
                                border: Border.all(color: selectedType == 'fixed' ? const Color(0xFF7A4E1A) : const Color(0xFFD9D9D9)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: const Text("Fixed Amount", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () => setModalState(() => selectedType = 'percentage'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selectedType == 'percentage' ? const Color(0xFFF2F2F2) : Colors.white,
                                border: Border.all(color: selectedType == 'percentage' ? const Color(0xFF7A4E1A) : const Color(0xFFD9D9D9)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: const Text("Percentage Split", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Text(selectedType == 'fixed' ? "Target Allocation Amount (₹)" : "Salary Allocation Weight (%)", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: valController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(hintText: selectedType == 'fixed' ? "Eg. 15000" : "Eg. 10", border: const OutlineInputBorder(), isDense: true),
                    ),
                    const SizedBox(height: 12),

                    const Text("Goal Savings Target (Optional, ₹)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: goalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: "Eg. 500000 (leaves blank if none)", border: OutlineInputBorder(), isDense: true),
                    ),
                    const SizedBox(height: 16),

                    ElevatedButton(
                      onPressed: () {
                        String name = nameController.text.trim();
                        double? val = double.tryParse(valController.text);
                        double goal = double.tryParse(goalController.text) ?? 0.0;
                        if (name.isNotEmpty && val != null && val >= 0) {
                          state.createWallet(
                            name,
                            selectedType,
                            val,
                            category: selectedCat,
                            goalTarget: goal,
                            priority: selectedCat == 'rent' ? 1 : selectedCat == 'emi' ? 2 : selectedCat == 'sip' ? 3 : 5,
                            isLocked: selectedCat == 'emergency',
                          );
                          Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7A4E1A),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("CREATE WALLET LEDGER"),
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

  // Detailed configure wallet dialog sheet
  void _showConfigureWalletSheet(BuildContext context, AppState state, Map<String, dynamic> wallet) {
    final id = wallet['id'];
    final name = wallet['name'];
    final type = wallet['type'];
    final category = wallet['category'] ?? 'custom';
    final balance = (wallet['balance'] as num).toDouble();
    final value = (wallet['value'] as num).toDouble();
    final isPaused = wallet['isPaused'] ?? false;
    final goalTarget = (wallet['goalTarget'] as num?)?.toDouble() ?? 0.0;
    final isLocked = wallet['isLocked'] ?? false;
    final priority = wallet['priority'] ?? 10;

    final nameController = TextEditingController(text: name);
    final valController = TextEditingController(text: value.toStringAsFixed(0));
    final goalController = TextEditingController(text: goalTarget > 0 ? goalTarget.toStringAsFixed(0) : "");
    final priorityController = TextEditingController(text: priority.toString());
    final withdrawController = TextEditingController();

    // Specific field controllers
    final landlordNameController = TextEditingController(text: wallet['landlordName'] ?? '');
    final landlordUpiController = TextEditingController(text: wallet['landlordUpi'] ?? '');
    final tripNameController = TextEditingController(text: wallet['tripName'] ?? '');
    final tripCountdownController = TextEditingController(text: (wallet['tripCountdownDays'] ?? '').toString());

    bool currentPause = isPaused;
    bool currentLock = isLocked;
    bool confirmEmergencyCheckbox = false;

    // Beneficiaries / Loans / SIP Lists parsing
    List<dynamic> itemsList = [];
    if (category == 'home') {
      try { itemsList = jsonDecode(wallet['beneficiaries'] ?? '[]'); } catch (_) {}
    } else if (category == 'emi') {
      try { itemsList = jsonDecode(wallet['loans'] ?? '[]'); } catch (_) {}
    } else if (category == 'sip') {
      try { itemsList = jsonDecode(wallet['sips'] ?? '[]'); } catch (_) {}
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
                left: 20, right: 20, top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Configure Wallet: $name", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF7A4E1A))),
                    const Divider(height: 20, color: Color(0xFFF2F2F2)),

                    if (category != 'personal' && type != 'remainder') ...[
                      // General name and split value
                      const Text("Wallet Label", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 10),

                      Text(type == 'fixed' ? "Monthly Allocation target (₹)" : "Salary Split ratio (%)", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: valController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 10),

                      const Text("Allocation Priority Order (1=High, 100=Low)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: priorityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 10),

                      // Pause split
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Pause SmartSalary Split", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                          Switch(
                            value: currentPause,
                            activeColor: const Color(0xFF7A4E1A),
                            onChanged: (val) => setModalState(() => currentPause = val),
                          )
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Goal specifics
                    if (category == 'emergency' || category == 'travel' || category == 'custom') ...[
                      const Text("Savings Goal Target (₹)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF7A4E1A))),
                      const SizedBox(height: 6),
                      TextField(
                        controller: goalController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: "Goal amount target", border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Emergency Lock
                    if (category == 'emergency') ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Lock Emergency Wallet", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.redAccent)),
                          Switch(
                            value: currentLock,
                            activeColor: Colors.redAccent,
                            onChanged: (val) => setModalState(() => currentLock = val),
                          )
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Rent details
                    if (category == 'rent') ...[
                      const Text("Landlord Name", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: landlordNameController,
                        decoration: const InputDecoration(hintText: "Sharma Ji", border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 10),
                      const Text("Landlord UPI ID", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: landlordUpiController,
                        decoration: const InputDecoration(hintText: "sharmaji@upi", border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rent receipt scanner opened! Receipt stored in cloud locker.")),);
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF2F2F2), foregroundColor: const Color(0xFF7A4E1A), elevation: 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.receipt, size: 14),
                            SizedBox(width: 6),
                            Text("Upload / Store Rent Receipt"),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Travel specifics
                    if (category == 'travel') ...[
                      const Text("Trip Destination / Purpose Name", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: tripNameController,
                        decoration: const InputDecoration(hintText: "Eg. Goa Trip", border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 10),
                      const Text("Countdown Days Left", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: tripCountdownController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: "Eg. 15", border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Beneficiaries / EMI lists manager
                    if (category == 'home' || category == 'emi' || category == 'sip') ...[
                      Text("Manage allocations inside $name", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF7A4E1A))),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: const Color(0xFFF2F2F2), borderRadius: BorderRadius.circular(8)),
                        child: Column(
                          children: [
                            ...itemsList.map((item) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(item['name'] ?? '', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    Text("₹${item['amount'] ?? ''}", style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 14),
                                      onPressed: () {
                                        setModalState(() {
                                          itemsList.remove(item);
                                        });
                                      },
                                    )
                                  ],
                                ),
                              );
                            }).toList(),
                            TextButton.icon(
                              onPressed: () => _showAddItemDialog(context, category, (newItem) {
                                setModalState(() {
                                  itemsList.add(newItem);
                                });
                              }),
                              icon: const Icon(Icons.add, size: 12),
                              label: const Text("Add item", style: TextStyle(fontSize: 11)),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Withdrawal section
                    if (balance > 0) ...[
                      const Text("Withdraw Funds back to liquid balance", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.blueGrey)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: withdrawController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: "Enter amount to withdraw", prefixText: "₹ ", border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 10),
                      if (currentLock) ...[
                        Row(
                          children: [
                            Checkbox(
                              value: confirmEmergencyCheckbox,
                              activeColor: Colors.redAccent,
                              onChanged: (val) => setModalState(() => confirmEmergencyCheckbox = val ?? false),
                            ),
                            const Expanded(
                              child: Text(
                                "I confirm that this is a real emergency, and request bypass authorization.",
                                style: TextStyle(fontSize: 9.5, color: Colors.redAccent, fontWeight: FontWeight.bold),
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      ElevatedButton(
                        onPressed: (!currentLock || confirmEmergencyCheckbox)
                            ? () {
                                double? amt = double.tryParse(withdrawController.text);
                                if (amt != null && amt > 0) {
                                  bool ok = state.withdrawWalletToBank(id, amt);
                                  if (ok) {
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Withdrawn ₹$amt back to Bank balance!"), backgroundColor: const Color(0xFFD1AA68)));
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Insufficient wallet balance!"), backgroundColor: Colors.red));
                                  }
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey[800],
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 40),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("EXECUTE WITHDRAWAL"),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Action buttons
                    Row(
                      children: [
                        if (category != 'personal' && type != 'remainder') ...[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                state.deleteWallet(id);
                                Navigator.pop(context);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text("DELETE WALLET"),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              double? val = double.tryParse(valController.text);
                              double? goal = double.tryParse(goalController.text);
                              int pri = int.tryParse(priorityController.text) ?? priority;

                              state.updateWallet(
                                id,
                                nameController.text.trim(),
                                val ?? value,
                                currentPause,
                                goalTarget: goal ?? goalTarget,
                                isLocked: currentLock,
                                landlordName: landlordNameController.text.trim(),
                                landlordUpi: landlordUpiController.text.trim(),
                                priority: pri,
                                tripName: tripNameController.text.trim(),
                                tripCountdownDays: int.tryParse(tripCountdownController.text) ?? 0,
                                sips: category == 'sip' ? jsonEncode(itemsList) : '',
                                loans: category == 'emi' ? jsonEncode(itemsList) : '',
                                beneficiaries: category == 'home' ? jsonEncode(itemsList) : '',
                              );
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Wallet rules updated successfully!"), backgroundColor: Color(0xFFD1AA68)));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD1AA68),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text("SAVE CHANGES"),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAddItemDialog(BuildContext context, String category, Function(Map<String, dynamic>) onAdded) {
    final titleController = TextEditingController();
    final amtController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            category == 'home' ? "Add Beneficiary" : category == 'emi' ? "Add EMI Loan" : "Add SIP Fund",
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: category == 'home' ? "Recipient Name" : category == 'emi' ? "Bank / Loan Name" : "Mutual Fund Name",
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amtController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Monthly Amount (₹)", isDense: true),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            TextButton(
              onPressed: () {
                String title = titleController.text.trim();
                double? amt = double.tryParse(amtController.text);
                if (title.isNotEmpty && amt != null && amt > 0) {
                  onAdded({
                    'name': title,
                    'amount': amt,
                    'dueDate': '5 July',
                    'status': 'Pending',
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }
}
