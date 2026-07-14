import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import '../main.dart';
import '../models/app_state.dart';

class LoanScreen extends StatefulWidget {
  const LoanScreen({super.key});

  @override
  State<LoanScreen> createState() => _LoanScreenState();
}

class _LoanScreenState extends State<LoanScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // --- Calculator State Variables ---
  double _calcAmount = 500000; // default ₹5 Lakhs
  double _calcInterest = 12.5; // default 12.5%
  int _calcTenure = 36;        // default 36 months

  // --- Form State Variables ---
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _panController = TextEditingController();
  final _incomeController = TextEditingController();
  String _employmentType = 'Salaried';
  int _formStep = 0; // 0: Input Details, 1: Checking, 2: Result

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _panController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  // Calculate EMI
  double _calculateEMI(double principal, double annualRate, int months) {
    double monthlyRate = (annualRate / 12) / 100;
    return (principal * monthlyRate * pow(1 + monthlyRate, months)) /
        (pow(1 + monthlyRate, months) - 1);
  }

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Personal Cash Loans',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFD1AA68),
          labelColor: const Color(0xFF7A4E1A),
          unselectedLabelColor: const Color(0xFF8A8F96),
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: "Apply Loan"),
            Tab(text: "EMI Calculator"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Apply / Manage Loan View
          _buildApplyLoanView(state, currencyFormatter),

          // Tab 2: EMI Calculator Tool View
          _buildCalculatorView(currencyFormatter),
        ],
      ),
    );
  }

  // --- TAB 1: APPLY / REPAY VIEW ---
  Widget _buildApplyLoanView(AppState state, NumberFormat currencyFormatter) {
    // If the user already has an active loan
    if (state.activeLoanAmount > 0) {
      double totalPayable = state.activeLoanEMI * state.activeLoanTenureMonths;
      double amountPaid = totalPayable - state.remainingLoanBalance;
      double progress = amountPaid / totalPayable;

      return SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD9D9D9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.check_circle, color: Color(0xFFD1AA68), size: 24),
                      SizedBox(width: 8),
                      Text(
                        "Your Loan is Active",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Disbursed Amount", style: TextStyle(color: Color(0xFF8A8F96))),
                      Text(currencyFormatter.format(state.activeLoanAmount), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Monthly EMI", style: TextStyle(color: Color(0xFF8A8F96))),
                      Text(
                        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2).format(state.activeLoanEMI),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD1AA68)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Remaining Principal + Interest", style: TextStyle(color: Color(0xFF8A8F96))),
                      Text(
                        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2).format(state.remainingLoanBalance),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    backgroundColor: const Color(0xFFF2F2F2),
                    color: const Color(0xFFD1AA68),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Paid: ${currencyFormatter.format(amountPaid)}", style: const TextStyle(fontSize: 10, color: Color(0xFF8A8F96))),
                      Text("Total: ${currencyFormatter.format(totalPayable)}", style: const TextStyle(fontSize: 10, color: Color(0xFF8A8F96))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (state.payEMI()) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("EMI Payment Successful!"), backgroundColor: Color(0xFFD1AA68)),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Insufficient funds to pay EMI! Add funds from the Home screen."), backgroundColor: Colors.red),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7A4E1A),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text("Pay Upcoming Monthly EMI (${currencyFormatter.format(state.activeLoanEMI)})"),
            ),
          ],
        ),
      );
    }

    // Stepper views based on eligibility progress
    if (_formStep == 0) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Check Loan Eligibility in 2 Minutes",
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A)),
              ),
              const SizedBox(height: 4),
              const Text("100% paperless approval • Disbursed instantly to your wallet", style: TextStyle(color: Color(0xFF8A8F96), fontSize: 13)),
              const SizedBox(height: 20),
              
              // Full Name Field
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Full Name (as on PAN)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (val) => val == null || val.isEmpty ? "Enter your full name" : null,
              ),
              const SizedBox(height: 16),

              // PAN Card
              TextFormField(
                controller: _panController,
                decoration: const InputDecoration(
                  labelText: "PAN Card Number",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.credit_card),
                ),
                textCapitalization: TextCapitalization.characters,
                validator: (val) {
                  if (val == null || val.isEmpty) return "Enter PAN number";
                  if (val.length != 10) return "PAN must be 10 characters";
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Monthly Income
              TextFormField(
                controller: _incomeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Monthly In-hand Income (₹)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return "Enter monthly income";
                  if (double.tryParse(val) == null) return "Enter a valid number";
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Employment Type Dropdown
              DropdownButtonFormField<String>(
                value: _employmentType,
                decoration: const InputDecoration(
                  labelText: "Employment Type",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.work),
                ),
                items: const [
                  DropdownMenuItem(value: 'Salaried', child: Text('Salaried Employee')),
                  DropdownMenuItem(value: 'Self-Employed', child: Text('Self-Employed / Business')),
                  DropdownMenuItem(value: 'Unemployed', child: Text('Unemployed')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _employmentType = val;
                    });
                  }
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    setState(() {
                      _formStep = 1;
                    });
                    // Simulate credit bureau check latency
                    Future.delayed(const Duration(seconds: 3), () {
                      double income = double.parse(_incomeController.text);
                      state.checkLoanEligibility(_nameController.text, _panController.text, income, _employmentType);
                      setState(() {
                        _formStep = 2;
                      });
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD1AA68),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("CHECK ELIGIBILITY", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
    } else if (_formStep == 1) {
      // Bureau Check loading animation
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(color: Color(0xFFD1AA68), strokeWidth: 5),
            ),
            const SizedBox(height: 24),
            Text(
              "Checking Credit History...",
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Fetching score from CIBIL and Equifax bureaus.",
              style: TextStyle(color: Color(0xFF8A8F96), fontSize: 13),
            ),
          ],
        ),
      );
    } else {
      // Step 2: Display Results (Approved / Declined)
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            if (state.loanApproved) ...[
              const Icon(Icons.stars, color: Color(0xFFD1AA68), size: 64),
              const SizedBox(height: 16),
              Text(
                "Congratulations!",
                style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A)),
              ),
              const SizedBox(height: 8),
              const Text("You are eligible for a cash loan up to:", style: TextStyle(color: Color(0xFF8A8F96))),
              const SizedBox(height: 12),
              Text(
                currencyFormatter.format(state.approvedLoanLimit),
                style: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.w800, color: const Color(0xFFD1AA68)),
              ),
              const SizedBox(height: 8),
              const Text("Interest Rate starts at 11.5% p.a. • Instant disbursal", style: TextStyle(color: Color(0xFF8A8F96), fontSize: 11)),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  // Disburse whole approved limit for simplicity
                  bool success = state.disburseLoan(state.approvedLoanLimit, 36, 11.5);
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("₹${state.approvedLoanLimit.toStringAsFixed(0)} disbursed to your UPI Wallet!"),
                        backgroundColor: const Color(0xFFD1AA68),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7A4E1A),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("DISBURSE LOAN INSTANTLY", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ] else ...[
              const Icon(Icons.cancel_outlined, color: Color(0xFF7A4E1A), size: 64),
              const SizedBox(height: 16),
              Text(
                "Application Deferred",
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF7A4E1A)),
              ),
              const SizedBox(height: 8),
              const Text(
                "Unfortunately, you do not meet the minimum income requirements at this time. Standard criteria requires a monthly income above ₹20,000.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF8A8F96), fontSize: 13),
              ),
            ],
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                setState(() {
                  _nameController.clear();
                  _panController.clear();
                  _incomeController.clear();
                  _formStep = 0;
                });
              },
              child: const Text("Go Back / Reset", style: TextStyle(color: Color(0xFFD1AA68), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
  }

  // --- TAB 2: EMI CALCULATOR TOOL ---
  Widget _buildCalculatorView(NumberFormat currencyFormatter) {
    double monthlyEMI = _calculateEMI(_calcAmount, _calcInterest, _calcTenure);
    double totalRepayment = monthlyEMI * _calcTenure;
    double totalInterest = totalRepayment - _calcAmount;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFD9D9D9)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Monthly EMI Estimate", style: TextStyle(color: Color(0xFF8A8F96), fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2).format(monthlyEMI),
                  style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800, color: const Color(0xFFD1AA68)),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Principal: ${currencyFormatter.format(_calcAmount)}", style: const TextStyle(fontSize: 11, color: Color(0xFF8A8F96))),
                    Text("Interest: ${currencyFormatter.format(totalInterest)}", style: const TextStyle(fontSize: 11, color: Color(0xFF7A4E1A))),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total Payable Amount:", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A))),
                    Text(
                      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2).format(totalRepayment),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Principal Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Loan Amount", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A))),
              Text(currencyFormatter.format(_calcAmount), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD1AA68))),
            ],
          ),
          Slider(
            value: _calcAmount,
            min: 10000,
            max: 2000000,
            divisions: 199,
            activeColor: const Color(0xFFD1AA68),
            onChanged: (val) {
              setState(() {
                _calcAmount = val;
              });
            },
          ),

          // Interest Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Interest Rate (p.a.)", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A))),
              Text("${_calcInterest.toStringAsFixed(1)}%", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD1AA68))),
            ],
          ),
          Slider(
            value: _calcInterest,
            min: 9.9,
            max: 36.0,
            divisions: 261,
            activeColor: const Color(0xFFD1AA68),
            onChanged: (val) {
              setState(() {
                _calcInterest = val;
              });
            },
          ),

          // Tenure Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Tenure", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF7A4E1A))),
              Text("$_calcTenure Months", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD1AA68))),
            ],
          ),
          Slider(
            value: _calcTenure.toDouble(),
            min: 3,
            max: 72,
            divisions: 23,
            activeColor: const Color(0xFFD1AA68),
            onChanged: (val) {
              setState(() {
                _calcTenure = val.round();
              });
            },
          ),
          const SizedBox(height: 20),

          // Interactive Chart.js equivalent in Flutter: fl_chart PieChart
          Center(
            child: SizedBox(
              width: 160,
              height: 160,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 35,
                  sections: [
                    PieChartSectionData(
                      color: const Color(0xFFD1AA68),
                      value: _calcAmount,
                      title: '${(_calcAmount / totalRepayment * 100).toStringAsFixed(0)}%',
                      radius: 35,
                      titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    PieChartSectionData(
                      color: const Color(0xFF7A4E1A),
                      value: totalInterest,
                      title: '${(totalInterest / totalRepayment * 100).toStringAsFixed(0)}%',
                      radius: 35,
                      titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendTile("Principal", const Color(0xFFD1AA68)),
              const SizedBox(width: 16),
              _buildLegendTile("Interest Paid", const Color(0xFF7A4E1A)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendTile(String name, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(name, style: const TextStyle(fontSize: 11, color: Color(0xFF8A8F96))),
      ],
    );
  }
}
