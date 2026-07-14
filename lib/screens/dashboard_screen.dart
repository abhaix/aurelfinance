import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/app_state.dart';
import '../main.dart';

class PremiumDashboardScreen extends StatefulWidget {
  const PremiumDashboardScreen({super.key});

  @override
  State<PremiumDashboardScreen> createState() => _PremiumDashboardScreenState();
}

class _PremiumDashboardScreenState extends State<PremiumDashboardScreen> {
  int _currentTab = 0;
  final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  // EMI Calculator state variables
  double _loanAmount = 200000;
  double _interestRate = 12.5;
  double _loanTenure = 24; // in months

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);

    // Dynamic body depending on bottom tab selection
    Widget screenBody;
    switch (_currentTab) {
      case 0:
        screenBody = _buildHomeDashboard(context, state);
        break;
      case 1:
        screenBody = _buildLoansTab(context, state);
        break;
      case 2:
        screenBody = _buildInvestmentsTab(context, state);
        break;
      case 3:
        screenBody = _buildRewardsTab(context, state);
        break;
      case 4:
        screenBody = _buildProfileTab(context, state);
        break;
      default:
        screenBody = _buildHomeDashboard(context, state);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: screenBody,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentTab,
          onTap: (index) {
            setState(() {
              _currentTab = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFFD1AA68), // Premium Blue
          unselectedItemColor: const Color(0xFF8A8F96), // Slate Gray
          selectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 11),
          unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 11),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_outlined),
              activeIcon: Icon(Icons.account_balance_rounded),
              label: 'Loans',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics_rounded),
              label: 'Investments',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.workspace_premium_outlined),
              activeIcon: Icon(Icons.workspace_premium_rounded),
              label: 'Rewards',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  // --- HOME DASHBOARD TAB VIEW ---
  Widget _buildHomeDashboard(BuildContext context, AppState state) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Section
          _buildTopGreeting(context, state),
          const SizedBox(height: 24),

          // 2. Financial Overview Card (Gradient Blue)
          _buildFinancialOverviewCard(context, state),
          const SizedBox(height: 24),

          // 3. Quick Actions Grid
          _buildQuickActionsGrid(context, state),
          const SizedBox(height: 24),

          // 4. Promotional Banner (Pre-approved loan)
          _buildPromotionalBanner(context),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // --- WIDGETS ---

  // Top Section: Greeting, Avatar, Notification
  Widget _buildTopGreeting(BuildContext context, AppState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            // Styled Avatar
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD1AA68).withOpacity(0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const CircleAvatar(
                radius: 22,
                backgroundImage: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=100'),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back,',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF8A8F96),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Aurel Finance',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    color: const Color(0xFF7A4E1A),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        // Notification bell with blue indicator badge
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF7A4E1A), size: 28),
              onPressed: () {
                _showNotificationSheet(context);
              },
            ),
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFD1AA68),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Financial Overview Card (Premium Blue Gradient with metrics)
  Widget _buildFinancialOverviewCard(BuildContext context, AppState state) {
    return Container(
      width: double.infinity,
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
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD1AA68).withOpacity(0.24),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative background circles
          Positioned(
            right: -20,
            top: -20,
            child: CircleAvatar(
              radius: 80,
              backgroundColor: Colors.white.withOpacity(0.04),
            ),
          ),
          Positioned(
            left: -40,
            bottom: -40,
            child: CircleAvatar(
              radius: 100,
              backgroundColor: Colors.white.withOpacity(0.03),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Financial Portfolio',
                      style: GoogleFonts.inter(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_user_rounded, color: Color(0xFFD1AA68), size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Active',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Metrics Row (Credit score, Loan limit, Investments)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Credit Score Metric
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Credit Score',
                            style: GoogleFonts.inter(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                '785',
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '/900',
                                style: GoogleFonts.inter(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Excellent',
                            style: GoogleFonts.inter(
                              color: const Color(0xFFD1AA68),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Divider Line
                    Container(
                      height: 50,
                      width: 1,
                      color: Colors.white.withOpacity(0.15),
                    ),
                    const SizedBox(width: 12),
                    // Pre-approved limit
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Available Loan',
                            style: GoogleFonts.inter(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            currencyFormatter.format(500000),
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '0% Processing fee',
                            style: GoogleFonts.inter(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Divider Line
                    Container(
                      height: 50,
                      width: 1,
                      color: Colors.white.withOpacity(0.15),
                    ),
                    const SizedBox(width: 12),
                    // Active Investments
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Invested',
                            style: GoogleFonts.inter(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            currencyFormatter.format(state.goldGramsBalance * 6200), // Dynamic gold valuation
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '+18.4% Return',
                            style: GoogleFonts.inter(
                              color: const Color(0xFFD1AA68),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Quick Actions Grid (6 items)
  Widget _buildQuickActionsGrid(BuildContext context, AppState state) {
    final List<Map<String, dynamic>> actions = [
      {
        'title': 'Personal Loan',
        'icon': Icons.monetization_on_outlined,
        'color': const Color(0xFFD1AA68),
        'onTap': () => _showLoanRequestModal(context, state),
      },
      {
        'title': 'Credit Score',
        'icon': Icons.speed_outlined,
        'color': const Color(0xFFD1AA68),
        'onTap': () => _showCreditScoreDetails(context),
      },
      {
        'title': 'Insurance',
        'icon': Icons.shield_outlined,
        'color': const Color(0xFFD1AA68),
        'onTap': () {
          setState(() {
            _currentTab = 4; // Or navigate to insurance
          });
        },
      },
      {
        'title': 'Mutual Funds',
        'icon': Icons.pie_chart_outline_rounded,
        'color': const Color(0xFFD1AA68),
        'onTap': () {
          setState(() {
            _currentTab = 2; // Investments tab
          });
        },
      },
      {
        'title': 'EMI Calculator',
        'icon': Icons.calculate_outlined,
        'color': const Color(0xFF7A4E1A),
        'onTap': () => _showEmiCalculatorModal(context),
      },
      {
        'title': 'Transactions',
        'icon': Icons.receipt_long_outlined,
        'color': const Color(0xFF7A4E1A),
        'onTap': () => _showTransactionsHistory(context, state),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Services',
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF7A4E1A),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.0,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return InkWell(
              onTap: action['onTap'],
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF2F2F2), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.015),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: action['color'].withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        action['icon'],
                        color: action['color'],
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      action['title'],
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF7A4E1A),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // Promotional Banner (Pre-approved offer card)
  Widget _buildPromotionalBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2), // Soft Blue
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD9D9D9), width: 1.2),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(
              Icons.stars_rounded,
              size: 100,
              color: const Color(0xFFD1AA68).withOpacity(0.08),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD1AA68),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'LIMITED OFFER',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pre-Approved Personal Loan',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF7A4E1A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Get instant credit of up to ₹5,00,000 directly into your bank account with zero paperwork.',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: const Color(0xFF7A4E1A),
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Color(0xFFD1AA68),
                  size: 16,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- SUB-TABS MOCK VIEW ---

  Widget _buildLoansTab(BuildContext context, AppState state) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aurel Loans & Credits',
            style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A)),
          ),
          const SizedBox(height: 8),
          Text(
            'High-limit instant personal cash loans with flexible repayment schemes.',
            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF8A8F96)),
          ),
          const SizedBox(height: 24),
          Card(
            color: const Color(0xFFF2F2F2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFD9D9D9)),
            ),
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pre-approved cash loan available',
                    style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFD1AA68)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₹5,00,000',
                    style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Interest rates starting from 9.9% p.a.',
                    style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF8A8F96)),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => _showLoanRequestModal(context, state),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD1AA68),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    child: const Text('Apply Now'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvestmentsTab(BuildContext context, AppState state) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Wealth & Mutual Funds',
            style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A)),
          ),
          const SizedBox(height: 8),
          Text(
            'Grow your wealth with Digital Gold and top SIP investment programs.',
            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF8A8F96)),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFE8CB8F), Color(0xFFE8CB8F)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Digital Gold Portfolio', style: GoogleFonts.inter(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Text('${state.goldGramsBalance.toStringAsFixed(4)} grams', style: GoogleFonts.outfit(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Value: ${currencyFormatter.format(state.goldGramsBalance * 6200)}', style: GoogleFonts.inter(color: Colors.white.withOpacity(0.9), fontSize: 11)),
                  ],
                ),
                const Icon(Icons.stars_rounded, color: Colors.white, size: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardsTab(BuildContext context, AppState state) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Rewards',
            style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A)),
          ),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F2),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE8CB8F), width: 3),
                  ),
                  child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFE8CB8F), size: 64),
                ),
                const SizedBox(height: 16),
                Text('${state.rewardCoins} Aurel Coins', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A))),
                const SizedBox(height: 8),
                Text('Earn points on every UPI transfer, bill pay or credit check.', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF8A8F96))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab(BuildContext context, AppState state) {
    return ListView(
      padding: const EdgeInsets.all(20.0),
      children: [
        Center(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=100'),
              ),
              const SizedBox(height: 12),
              Text('Aurel Finance', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A))),
              Text('aurel.finance@nyes', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF8A8F96))),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.account_balance_wallet_outlined),
          title: const Text('Bank Accounts'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.security_rounded),
          title: const Text('Security & Privacy'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.help_outline_rounded),
          title: const Text('Help & Support'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
      ],
    );
  }

  // --- INTERACTIVE MODALS ---

  // 1. Notification Sheet
  void _showNotificationSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          height: 360,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Notifications', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.stars, color: Color(0xFFE8CB8F)),
                      title: const Text('1,369 Coins Earned!'),
                      subtitle: const Text('You completed a balance check and earned gold reward coins.'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.verified, color: Color(0xFFD1AA68)),
                      title: const Text('Loan application pre-approved'),
                      subtitle: const Text('Your profile qualifies for instant ₹5,00,000 cash loans.'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 2. Loan Request Modal
  void _showLoanRequestModal(BuildContext context, AppState state) {
    final amountController = TextEditingController(text: '100000');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Request Personal Loan', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Loan Amount Requested (₹)',
                  border: OutlineInputBorder(),
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  final amt = double.tryParse(amountController.text) ?? 100000;
                  state.checkLoanEligibility("Aurel", "XXXXX1234X", amt * 2, "Salaried");
                  state.disburseLoan(amt, 12, 12.0);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Instant Cash Loan of ₹${amt.toStringAsFixed(0)} has been disbursed!'),
                      backgroundColor: const Color(0xFFD1AA68),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD1AA68),
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('Request Instantly', style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  // 3. Credit Score Details Modal
  void _showCreditScoreDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Your Credit Score', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '785',
                style: GoogleFonts.outfit(fontSize: 48, fontWeight: FontWeight.bold, color: const Color(0xFFD1AA68)),
              ),
              const SizedBox(height: 8),
              Text(
                'Rating: Excellent',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A)),
              ),
              const SizedBox(height: 16),
              Text(
                'Your credit score is calculated based on repayment history, credit utilization, age of accounts, and credit inquiries. Having a score of 785 grants you access to prime interest rates.',
                style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF8A8F96), height: 1.4),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // 4. Interactive EMI Calculator Modal
  void _showEmiCalculatorModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            // Calculate EMI dynamically using standard loan amortization formula
            double p = _loanAmount;
            double r = (_interestRate / 12) / 100; // Monthly interest rate
            double n = _loanTenure; // Total months
            double emiFactor = math.pow(1 + r, n).toDouble();
            double exactEmi = (p * r * emiFactor) / (emiFactor - 1);

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('EMI Calculator', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  
                  // Display EMI
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFD9D9D9)),
                    ),
                    child: Column(
                      children: [
                        Text('Estimated Monthly EMI', style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF8A8F96))),
                        const SizedBox(height: 8),
                        Text(
                          currencyFormatter.format(exactEmi),
                          style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold, color: const Color(0xFFD1AA68)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Slider 1: Loan Amount
                  Text('Loan Amount: ${currencyFormatter.format(_loanAmount)}', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold)),
                  Slider(
                    value: _loanAmount,
                    min: 50000,
                    max: 1000000,
                    divisions: 19,
                    activeColor: const Color(0xFFD1AA68),
                    onChanged: (val) {
                      setModalState(() {
                        _loanAmount = val;
                      });
                      setState(() {});
                    },
                  ),

                  // Slider 2: Interest Rate
                  Text('Interest Rate: ${_interestRate.toStringAsFixed(1)}% p.a.', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold)),
                  Slider(
                    value: _interestRate,
                    min: 8.0,
                    max: 20.0,
                    divisions: 120,
                    activeColor: const Color(0xFFD1AA68),
                    onChanged: (val) {
                      setModalState(() {
                        _interestRate = val;
                      });
                      setState(() {});
                    },
                  ),

                  // Slider 3: Tenure
                  Text('Tenure: ${_loanTenure.toInt()} Months', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold)),
                  Slider(
                    value: _loanTenure,
                    min: 6,
                    max: 60,
                    divisions: 54,
                    activeColor: const Color(0xFFD1AA68),
                    onChanged: (val) {
                      setModalState(() {
                        _loanTenure = val;
                      });
                      setState(() {});
                    },
                  ),
                  
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD1AA68),
                      minimumSize: const Size(double.infinity, 44),
                    ),
                    child: const Text('Done', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 5. Transactions list Modal
  void _showTransactionsHistory(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          height: 400,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Recent Transactions', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: state.transactions.length,
                  itemBuilder: (context, index) {
                    final tx = state.transactions[index];
                    final isDebit = tx['type'] == 'debit';
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: isDebit ? const Color(0xFFF2F2F2) : const Color(0xFFF2F2F2),
                        child: Icon(
                          isDebit ? Icons.arrow_outward_rounded : Icons.south_west_rounded,
                          color: isDebit ? const Color(0xFF7A4E1A) : const Color(0xFFD1AA68),
                          size: 16,
                        ),
                      ),
                      title: Text(tx['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      subtitle: Text(tx['date'], style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      trailing: Text(
                        '${isDebit ? "-" : "+"}${currencyFormatter.format(tx['amount'])}',
                        style: TextStyle(
                          color: isDebit ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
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
  }
}
