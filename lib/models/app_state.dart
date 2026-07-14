import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  static const String _keyPrefs = 'aurel_finance_state';

  // --- Wallet & Balance ---
  double _upiWalletBalance = 25000.0; // Starting mock balance: ₹25,000
  double get upiWalletBalance => _upiWalletBalance;

  // --- Reward Coins ---
  int _rewardCoins = 1369;
  int get rewardCoins => _rewardCoins;

  // --- Digital Gold Wallet ---
  double _goldGramsBalance = 0.0;
  double get goldGramsBalance => _goldGramsBalance;
  double _liveGoldRate = 7245.50; // Initial gold rate per gram
  double get liveGoldRate => _liveGoldRate;
  List<double> _goldPriceHistory = [7190.0, 7210.5, 7205.0, 7230.2, 7222.0, 7235.8, 7245.5];
  List<double> get goldPriceHistory => _goldPriceHistory;

  // --- Mutual Funds / SIP ---
  List<Map<String, dynamic>> _activeSIPs = [];
  List<Map<String, dynamic>> get activeSIPs => _activeSIPs;

  // --- Personal Loans ---
  bool _loanEligibilityChecked = false;
  bool get loanEligibilityChecked => _loanEligibilityChecked;
  
  bool _loanApproved = false;
  bool get loanApproved => _loanApproved;
  
  double _approvedLoanLimit = 0.0;
  double get approvedLoanLimit => _approvedLoanLimit;
  
  double _activeLoanAmount = 0.0;
  double get activeLoanAmount => _activeLoanAmount;
  
  double _activeLoanTenureMonths = 0.0;
  double get activeLoanTenureMonths => _activeLoanTenureMonths;
  
  double _activeLoanEMI = 0.0;
  double get activeLoanEMI => _activeLoanEMI;
  
  double _remainingLoanBalance = 0.0;
  double get remainingLoanBalance => _remainingLoanBalance;

  // --- Health Insurance ---
  bool _hasActiveInsurance = false;
  bool get hasActiveInsurance => _hasActiveInsurance;
  
  String _insurancePlanName = "";
  String get insurancePlanName => _insurancePlanName;
  
  double _insuranceCoverAmount = 0.0;
  double get insuranceCoverAmount => _insuranceCoverAmount;
  
  double _insurancePremiumPaid = 0.0;
  double get insurancePremiumPaid => _insurancePremiumPaid;

  // --- General Transaction Log ---
  List<Map<String, dynamic>> _transactions = [];
  List<Map<String, dynamic>> get transactions => _transactions;

  // --- SmartSalary Onboarding & KYC ---
  bool _kycComplete = false;
  bool get kycComplete => _kycComplete;
  String _kycPan = "";
  String get kycPan => _kycPan;
  String _kycAadhaar = "";
  String get kycAadhaar => _kycAadhaar;
  String _kycStatus = "Pending"; // "Pending", "Verified"
  String get kycStatus => _kycStatus;

  // --- Salary Settings ---
  bool _salaryConfigured = false;
  bool get salaryConfigured => _salaryConfigured;
  double _expectedSalaryAmount = 80000.0;
  double get expectedSalaryAmount => _expectedSalaryAmount;
  int _expectedSalaryDate = 1;
  int get expectedSalaryDate => _expectedSalaryDate;
  String _salaryKeyword = "SALARY CREDIT";
  String get salaryKeyword => _salaryKeyword;

  // --- Virtual Wallets ---
  // List of maps: {'id': String, 'name': String, 'type': 'fixed'|'percentage'|'remainder', 'value': double, 'balance': double, 'isPaused': bool}
  List<Map<String, dynamic>> _virtualWallets = [];
  List<Map<String, dynamic>> get virtualWallets => _virtualWallets;

  // --- Beneficiaries (Home Transfer) ---
  // List of maps: {'name': String, 'account': String, 'ifsc': String, 'upiId': String, 'amount': double, 'date': int}
  List<Map<String, dynamic>> _beneficiaries = [];
  List<Map<String, dynamic>> get beneficiaries => _beneficiaries;

  // --- Advisors & Bookings ---
  // List of maps: {'id': String, 'name': String, 'sebiReg': String, 'expertise': String, 'fee': double, 'rating': double}
  List<Map<String, dynamic>> _advisors = [];
  List<Map<String, dynamic>> get advisors => _advisors;
  List<Map<String, dynamic>> _advisorBookings = []; // {'id', 'advisorId', 'date', 'time'}
  List<Map<String, dynamic>> get advisorBookings => _advisorBookings;

  // --- Notifications Log ---
  List<Map<String, dynamic>> _notifications = [];
  List<Map<String, dynamic>> get notifications => _notifications;

  // --- Ticker and Random Price Simulator ---
  final Random _rng = Random();

  AppState() {
    _loadState();
    _startGoldPriceSimulation();
  }

  // --- Load and Save State ---
  Future<void> _loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonStr = prefs.getString(_keyPrefs);
      if (jsonStr != null) {
        final data = jsonDecode(jsonStr);
        _upiWalletBalance = (data['upiWalletBalance'] ?? 25000.0).toDouble();
        _rewardCoins = data['rewardCoins'] ?? 1369;
        _goldGramsBalance = (data['goldGramsBalance'] ?? 0.0).toDouble();
        _liveGoldRate = (data['liveGoldRate'] ?? 7245.50).toDouble();
        
        if (data['goldPriceHistory'] != null) {
          _goldPriceHistory = List<double>.from(
            (data['goldPriceHistory'] as List).map((e) => e.toDouble())
          );
        }
        
        if (data['activeSIPs'] != null) {
          _activeSIPs = List<Map<String, dynamic>>.from(data['activeSIPs']);
        }
        
        _loanEligibilityChecked = data['loanEligibilityChecked'] ?? false;
        _loanApproved = data['loanApproved'] ?? false;
        _approvedLoanLimit = (data['approvedLoanLimit'] ?? 0.0).toDouble();
        _activeLoanAmount = (data['activeLoanAmount'] ?? 0.0).toDouble();
        _activeLoanTenureMonths = (data['activeLoanTenureMonths'] ?? 0.0).toDouble();
        _activeLoanEMI = (data['activeLoanEMI'] ?? 0.0).toDouble();
        _remainingLoanBalance = (data['remainingLoanBalance'] ?? 0.0).toDouble();
        
        _hasActiveInsurance = data['hasActiveInsurance'] ?? false;
        _insurancePlanName = data['insurancePlanName'] ?? "";
        _insuranceCoverAmount = (data['insuranceCoverAmount'] ?? 0.0).toDouble();
        _insurancePremiumPaid = (data['insurancePremiumPaid'] ?? 0.0).toDouble();
        
        if (data['transactions'] != null) {
          _transactions = List<Map<String, dynamic>>.from(data['transactions']);
        }

        // Load SmartSalary features:
        _kycComplete = data['kycComplete'] ?? false;
        _kycPan = data['kycPan'] ?? "";
        _kycAadhaar = data['kycAadhaar'] ?? "";
        _kycStatus = data['kycStatus'] ?? "Pending";
        _salaryConfigured = data['salaryConfigured'] ?? false;
        _expectedSalaryAmount = (data['expectedSalaryAmount'] ?? 80000.0).toDouble();
        _expectedSalaryDate = data['expectedSalaryDate'] ?? 1;
        _salaryKeyword = data['salaryKeyword'] ?? "SALARY CREDIT";

        if (data['virtualWallets'] != null) {
          _virtualWallets = List<Map<String, dynamic>>.from(data['virtualWallets']);
        } else {
          _initializeDefaultWallets();
        }

        if (data['beneficiaries'] != null) {
          _beneficiaries = List<Map<String, dynamic>>.from(data['beneficiaries']);
        }

        if (data['advisors'] != null) {
          _advisors = List<Map<String, dynamic>>.from(data['advisors']);
        } else {
          _initializeDefaultAdvisors();
        }

        if (data['advisorBookings'] != null) {
          _advisorBookings = List<Map<String, dynamic>>.from(data['advisorBookings']);
        }

        if (data['notifications'] != null) {
          _notifications = List<Map<String, dynamic>>.from(data['notifications']);
        } else {
          _initializeDefaultNotifications();
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error loading local state: $e");
    }
  }

  Future<void> _saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'upiWalletBalance': _upiWalletBalance,
        'rewardCoins': _rewardCoins,
        'goldGramsBalance': _goldGramsBalance,
        'liveGoldRate': _liveGoldRate,
        'goldPriceHistory': _goldPriceHistory,
        'activeSIPs': _activeSIPs,
        'loanEligibilityChecked': _loanEligibilityChecked,
        'loanApproved': _loanApproved,
        'approvedLoanLimit': _approvedLoanLimit,
        'activeLoanAmount': _activeLoanAmount,
        'activeLoanTenureMonths': _activeLoanTenureMonths,
        'activeLoanEMI': _activeLoanEMI,
        'remainingLoanBalance': _remainingLoanBalance,
        'hasActiveInsurance': _hasActiveInsurance,
        'insurancePlanName': _insurancePlanName,
        'insuranceCoverAmount': _insuranceCoverAmount,
        'insurancePremiumPaid': _insurancePremiumPaid,
        'kycComplete': _kycComplete,
        'kycPan': _kycPan,
        'kycAadhaar': _kycAadhaar,
        'kycStatus': _kycStatus,
        'salaryConfigured': _salaryConfigured,
        'expectedSalaryAmount': _expectedSalaryAmount,
        'expectedSalaryDate': _expectedSalaryDate,
        'salaryKeyword': _salaryKeyword,
        'virtualWallets': _virtualWallets,
        'beneficiaries': _beneficiaries,
        'advisors': _advisors,
        'advisorBookings': _advisorBookings,
        'notifications': _notifications,
        'transactions': _transactions,
      };
      await prefs.setString(_keyPrefs, jsonEncode(data));
    } catch (e) {
      debugPrint("Error saving local state: $e");
    }
  }

  // --- Transactions API ---
  void addTransaction(String title, String category, double amount, bool isCredit, {String details = ""}) {
    _transactions.insert(0, {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': title,
      'category': category,
      'amount': amount,
      'isCredit': isCredit,
      'details': details,
      'timestamp': DateTime.now().toIso8601String(),
    });
    _saveState();
    notifyListeners();
  }

  void earnCoins(int count) {
    _rewardCoins += count;
    _saveState();
    notifyListeners();
  }

  // --- UPI transfers ---
  bool makeUpiPayment(String targetUpi, double amount, String category, String description) {
    for (var w in _virtualWallets) {
      if (w['name'] == 'Personal Spend') {
        double balance = (w['balance'] as num).toDouble();
        if (balance >= amount) {
          w['balance'] = balance - amount;
          _upiWalletBalance -= amount;
          addTransaction("Paid to $targetUpi", category, amount, false, details: description);
          addNotification("UPI spend from Personal Spend", "Deducted ₹${amount.toStringAsFixed(2)} to $targetUpi", "spend");
          earnCoins(50); // Earn 50 coins on UPI payments!
          _saveState();
          notifyListeners();
          return true;
        }
      }
    }
    return false;
  }

  void receiveUpiPayment(String sender, double amount, String description) {
    _upiWalletBalance += amount;
    addTransaction("Received from $sender", "UPI", amount, true, details: description);
  }

  // --- Gold Price Simulator ---
  void _startGoldPriceSimulation() {
    // Simulate minor price changes every 15 seconds
    Stream.periodic(const Duration(seconds: 15)).listen((_) {
      final changePercent = (_rng.nextDouble() - 0.49) * 0.002; // Small bias upwards (0.1% max change)
      _liveGoldRate = double.parse((_liveGoldRate * (1.0 + changePercent)).toStringAsFixed(2));
      _goldPriceHistory.add(_liveGoldRate);
      if (_goldPriceHistory.length > 12) {
        _goldPriceHistory.removeAt(0);
      }
      notifyListeners();
    });
  }

  // --- Buy & Sell Gold ---
  bool buyGold(double rupees) {
    double goldPriceWithGST = _liveGoldRate * 1.03; // Including 3% GST
    double gramsToBuy = rupees / goldPriceWithGST;

    if (_upiWalletBalance >= rupees) {
      _upiWalletBalance -= rupees;
      _goldGramsBalance += gramsToBuy;
      addTransaction(
        "Bought Digital Gold",
        "Investments",
        rupees,
        false,
        details: "${gramsToBuy.toStringAsFixed(4)} grams bought @ ₹${_liveGoldRate.toStringAsFixed(2)}/g (+3% GST)"
      );
      return true;
    }
    return false;
  }

  bool sellGold(double grams) {
    if (_goldGramsBalance >= grams) {
      double rupeesEarned = grams * _liveGoldRate;
      _goldGramsBalance -= grams;
      _upiWalletBalance += rupeesEarned;
      addTransaction(
        "Sold Digital Gold",
        "Investments",
        rupeesEarned,
        true,
        details: "${grams.toStringAsFixed(4)} grams sold @ ₹${_liveGoldRate.toStringAsFixed(2)}/g"
      );
      return true;
    }
    return false;
  }

  // --- Mutual Funds ---
  void startSIP(String fundName, double monthlyAmount, double expectedReturn) {
    _activeSIPs.add({
      'fundName': fundName,
      'monthlyAmount': monthlyAmount,
      'expectedReturn': expectedReturn,
      'nextDeductionDate': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
      'investedAmount': monthlyAmount,
      'currentValue': monthlyAmount,
      'startedDate': DateTime.now().toIso8601String(),
    });
    // Deduct first month from wallet
    _upiWalletBalance -= monthlyAmount;
    addTransaction(
      "SIP Started: $fundName",
      "Investments",
      monthlyAmount,
      false,
      details: "Monthly SIP of ₹${monthlyAmount.toStringAsFixed(0)} set up."
    );
    notifyListeners();
  }

  // Simulates monthly SIP growth over time (for visual feel)
  void simulateSIPGrowth() {
    for (var sip in _activeSIPs) {
      double expectedReturn = sip['expectedReturn'] ?? 12.0;
      double monthlyRate = (expectedReturn / 12) / 100;
      double currentVal = sip['currentValue'] ?? 0.0;
      double monthlyAmount = sip['monthlyAmount'] ?? 0.0;

      // Compound growth + add new month's deposit
      sip['currentValue'] = (currentVal * (1.0 + monthlyRate)) + monthlyAmount;
      sip['investedAmount'] = (sip['investedAmount'] ?? 0.0) + monthlyAmount;
      sip['nextDeductionDate'] = DateTime.parse(sip['nextDeductionDate']).add(const Duration(days: 30)).toIso8601String();
    }
    _saveState();
    notifyListeners();
  }

  // --- Loan Actions ---
  void checkLoanEligibility(String name, String pan, double monthlyIncome, String employmentType) {
    _loanEligibilityChecked = true;
    // Calculate a dynamic credit limit based on monthly income
    if (monthlyIncome >= 20000) {
      _loanApproved = true;
      _approvedLoanLimit = double.parse((monthlyIncome * 8).toStringAsFixed(0));
      if (_approvedLoanLimit > 2000000) _approvedLoanLimit = 2000000.0;
      earnCoins(200); // Earn 200 coins for checking credit score!
    } else {
      _loanApproved = false;
      _approvedLoanLimit = 0.0;
    }
    _saveState();
    notifyListeners();
  }

  bool disburseLoan(double loanAmount, int tenureMonths, double interestRate) {
    if (_loanApproved && loanAmount <= _approvedLoanLimit) {
      _activeLoanAmount = loanAmount;
      _activeLoanTenureMonths = tenureMonths.toDouble();
      
      // Calculate EMI
      double monthlyInterestRate = (interestRate / 12) / 100;
      double emi = (loanAmount * monthlyInterestRate * pow(1 + monthlyInterestRate, tenureMonths)) /
                   (pow(1 + monthlyInterestRate, tenureMonths) - 1);
      _activeLoanEMI = double.parse(emi.toStringAsFixed(2));
      _remainingLoanBalance = double.parse((_activeLoanEMI * tenureMonths).toStringAsFixed(2));
      
      // Disburse to UPI wallet
      _upiWalletBalance += loanAmount;
      addTransaction(
        "Cash Loan Disbursed",
        "Loans",
        loanAmount,
        true,
        details: "₹${loanAmount.toStringAsFixed(0)} disbursed. EMI: ₹${_activeLoanEMI.toStringAsFixed(2)}/month."
      );
      return true;
    }
    return false;
  }

  bool payEMI() {
    if (_remainingLoanBalance > 0 && _upiWalletBalance >= _activeLoanEMI) {
      _upiWalletBalance -= _activeLoanEMI;
      _remainingLoanBalance -= _activeLoanEMI;
      if (_remainingLoanBalance < 0.1) {
        _remainingLoanBalance = 0.0;
        _activeLoanAmount = 0.0;
        _activeLoanEMI = 0.0;
      }
      addTransaction(
        "EMI Paid",
        "Loans",
        _activeLoanEMI,
        false,
        details: "Loan repayment deduction. Remaining: ₹${_remainingLoanBalance.toStringAsFixed(2)}"
      );
      return true;
    }
    return false;
  }

  // --- Insurance Actions ---
  bool purchaseInsurance(String planName, double coverAmount, double premiumCost) {
    if (_upiWalletBalance >= premiumCost) {
      _upiWalletBalance -= premiumCost;
      _hasActiveInsurance = true;
      _insurancePlanName = planName;
      _insuranceCoverAmount = coverAmount;
      _insurancePremiumPaid = premiumCost;
      
      addTransaction(
        "Insurance Premium Paid",
        "Insurance",
        premiumCost,
        false,
        details: "$planName Cover: ₹${(coverAmount / 100000).toStringAsFixed(0)} Lakhs"
      );
      return true;
    }
    return false;
  }

  void cancelInsurance() {
    _hasActiveInsurance = false;
    _insurancePlanName = "";
    _insuranceCoverAmount = 0.0;
    _insurancePremiumPaid = 0.0;
    addTransaction("Insurance Cancelled", "Insurance", 0.0, false);
    notifyListeners();
  }

  // --- Default Initializers ---
  void _initializeDefaultWallets() {
    _virtualWallets = [
      {
        'id': '1',
        'name': 'Personal Spend',
        'type': 'remainder',
        'value': 0.0,
        'balance': 30000.0,
        'isPaused': false,
        'category': 'personal',
        'priority': 100,
        'monthlyLimit': 50000.0,
        'monthlyUsage': 12450.0,
        'lastTransactionTitle': 'Paid to Starbucks Coffee',
        'lastTransactionAmount': 350.0,
        'lastTransactionType': 'debit',
      },
      {
        'id': '2',
        'name': 'Rent Wallet',
        'type': 'fixed',
        'value': 20000.0,
        'balance': 20000.0,
        'isPaused': false,
        'category': 'rent',
        'priority': 1,
        'monthlyLimit': 20000.0,
        'monthlyUsage': 20000.0,
        'landlordName': 'Sharma Ji',
        'landlordUpi': 'sharmaji@upi',
        'lastTransactionTitle': 'Auto Transfer to Sharma Ji',
        'lastTransactionAmount': 20000.0,
        'lastTransactionType': 'debit',
      },
      {
        'id': '3',
        'name': 'EMI Wallet',
        'type': 'fixed',
        'value': 15000.0,
        'balance': 15000.0,
        'isPaused': false,
        'category': 'emi',
        'priority': 2,
        'monthlyLimit': 15000.0,
        'monthlyUsage': 12500.0,
        'loans': jsonEncode([
          {'name': 'HDFC Home Loan', 'amount': 12500.0, 'dueDate': '3 July', 'status': 'Pending'}
        ]),
        'lastTransactionTitle': 'Auto EMI Repayment HDFC',
        'lastTransactionAmount': 12500.0,
        'lastTransactionType': 'debit',
      },
      {
        'id': '4',
        'name': 'SIP Wallet',
        'type': 'fixed',
        'value': 10000.0,
        'balance': 10000.0,
        'isPaused': false,
        'category': 'sip',
        'priority': 3,
        'monthlyLimit': 10000.0,
        'monthlyUsage': 10000.0,
        'sips': jsonEncode([
          {'name': 'Nifty 50 Index Fund', 'amount': 5000.0},
          {'name': 'Aurel Nasdaq 100 FoF', 'amount': 5000.0}
        ]),
        'lastTransactionTitle': 'SIP Invested: Nifty 50',
        'lastTransactionAmount': 5000.0,
        'lastTransactionType': 'debit',
      },
      {
        'id': '5',
        'name': 'Emergency Fund',
        'type': 'percentage',
        'value': 10.0,
        'balance': 120000.0,
        'isPaused': false,
        'category': 'emergency',
        'priority': 4,
        'goalTarget': 500000.0,
        'isLocked': true,
        'lastTransactionTitle': 'Auto Allocation Credit',
        'lastTransactionAmount': 10000.0,
        'lastTransactionType': 'credit',
      },
      {
        'id': '6',
        'name': 'Home Transfer',
        'type': 'fixed',
        'value': 15000.0,
        'balance': 15000.0,
        'isPaused': false,
        'category': 'home',
        'priority': 5,
        'monthlyLimit': 15000.0,
        'monthlyUsage': 15000.0,
        'beneficiaries': jsonEncode([
          {'name': 'Father', 'amount': 10000.0},
          {'name': 'Mother', 'amount': 5000.0}
        ]),
        'lastTransactionTitle': 'Transfer to Father',
        'lastTransactionAmount': 10000.0,
        'lastTransactionType': 'debit',
      },
      {
        'id': '7',
        'name': 'Insurance Wallet',
        'type': 'fixed',
        'value': 1667.0,
        'balance': 1667.0,
        'isPaused': false,
        'category': 'insurance',
        'priority': 6,
        'goalTarget': 20000.0,
        'lastTransactionTitle': 'Premium Reserve Split',
        'lastTransactionAmount': 1667.0,
        'lastTransactionType': 'credit',
      },
      {
        'id': '8',
        'name': 'Tax Wallet',
        'type': 'percentage',
        'value': 5.0,
        'balance': 5000.0,
        'isPaused': false,
        'category': 'tax',
        'priority': 7,
        'lastTransactionTitle': 'Quarterly Reserve split',
        'lastTransactionAmount': 5000.0,
        'lastTransactionType': 'credit',
      },
      {
        'id': '9',
        'name': 'Travel Wallet',
        'type': 'fixed',
        'value': 5000.0,
        'balance': 25000.0,
        'isPaused': false,
        'category': 'travel',
        'priority': 8,
        'goalTarget': 50000.0,
        'tripName': 'Goa Trip',
        'tripCountdownDays': 15,
        'lastTransactionTitle': 'Vacation Fund allocation',
        'lastTransactionAmount': 5000.0,
        'lastTransactionType': 'credit',
      }
    ];
  }

  void _initializeDefaultAdvisors() {
    _advisors = [
      {'id': '1', 'name': 'Dr. Amit Verma', 'sebiReg': 'INA000012345', 'expertise': 'Retirement & Tax Planning', 'fee': 499.0, 'rating': 4.8},
      {'id': '2', 'name': 'Rohan Sharma, CFA', 'sebiReg': 'INA000098765', 'expertise': 'Mutual Funds & Equity', 'fee': 599.0, 'rating': 4.9},
      {'id': '3', 'name': 'Sanjana Sen', 'sebiReg': 'INA000045612', 'expertise': 'Debt, Bonds & Fixed Income', 'fee': 399.0, 'rating': 4.7},
    ];
  }

  void _initializeDefaultNotifications() {
    _notifications = [
      {
        'id': '1',
        'title': 'Welcome to Aurel SmartSalary!',
        'body': 'Set up your salary credit dates and configure split wallets to start auto-budgeting.',
        'timestamp': DateTime.now().toIso8601String(),
        'type': 'system'
      }
    ];
  }

  // --- KYC ONBOARDING ACTIONS ---
  void completeKYC(String pan, String aadhaar, String name) {
    _kycComplete = true;
    _kycPan = pan;
    _kycAadhaar = aadhaar;
    _kycStatus = "Verified";
    addNotification("KYC Completed Successfully", "Your account is verified. You can now configure auto-allocation splits.", "kyc");
    _saveState();
    notifyListeners();
  }

  // --- NOTIFICATION ACTIONS ---
  void addNotification(String title, String body, String type) {
    _notifications.insert(0, {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': title,
      'body': body,
      'timestamp': DateTime.now().toIso8601String(),
      'type': type,
    });
    if (_notifications.length > 15) {
      _notifications.removeLast();
    }
    _saveState();
    notifyListeners();
  }

  // --- SALARY AUTO ALLOCATION ENGINE ---
  void configureSalarySettings(double amount, int date, String keyword) {
    _salaryConfigured = true;
    _expectedSalaryAmount = amount;
    _expectedSalaryDate = date;
    _salaryKeyword = keyword;
    addNotification("Salary Split Profile Updated", "Configured date: $date of month, keyword: '$keyword'.", "salary");
    _saveState();
    notifyListeners();
  }

  void runSalaryAutoAllocation(double salaryAmount) {
    // 1. Receive amount to salary account
    receiveUpiPayment("Employer Salary", salaryAmount, "Auto-detected credit matching keyword '$_salaryKeyword'");

    // 2. Sort wallets by priority to process allocations in order
    List<Map<String, dynamic>> activeWallets = List<Map<String, dynamic>>.from(_virtualWallets)
        .where((w) => !(w['isPaused'] ?? false))
        .toList();
    
    // Sort ascending (priority 1 first, priority 100/remainder last)
    activeWallets.sort((a, b) {
      int pA = a['priority'] ?? 10;
      int pB = b['priority'] ?? 10;
      return pA.compareTo(pB);
    });

    // 3. Allocate splits virtually
    double unallocated = salaryAmount;
    Map<String, double> allocatedAmounts = {};

    // Smart Rule Check: If Salary > 100,000, Increase SIP allocation by 5%
    bool isSIPIncreased = false;
    if (salaryAmount > 100000) {
      isSIPIncreased = true;
    }

    // 3.1 Calculate fixed/percentage split allocations
    for (var wallet in activeWallets) {
      if (wallet['type'] == 'remainder') continue;

      double val = (wallet['value'] as num).toDouble();
      
      // Apply Smart Rule: Increase SIP allocation by 5%
      if (isSIPIncreased && wallet['category'] == 'sip') {
        val = val * 1.05;
      }

      if (wallet['type'] == 'fixed') {
        double allocated = min(val, unallocated);
        allocatedAmounts[wallet['id']] = allocated;
        unallocated -= allocated;
      } else if (wallet['type'] == 'percentage') {
        double allocated = (val / 100.0) * salaryAmount;
        allocated = min(allocated, unallocated);
        allocatedAmounts[wallet['id']] = allocated;
        unallocated -= allocated;
      }
    }

    // 3.2 Allocate unallocated remainder to Remainder wallet
    for (var wallet in activeWallets) {
      if (wallet['type'] == 'remainder') {
        allocatedAmounts[wallet['id']] = (allocatedAmounts[wallet['id']] ?? 0.0) + unallocated;
        unallocated = 0.0;
        break;
      }
    }

    // 4. Update balances and register credit ledger events
    for (var wallet in _virtualWallets) {
      double allocated = allocatedAmounts[wallet['id']] ?? 0.0;
      if (allocated > 0) {
        wallet['balance'] = (wallet['balance'] as num).toDouble() + allocated;
        wallet['lastTransactionTitle'] = 'Salary Auto Allocation Credit';
        wallet['lastTransactionAmount'] = allocated;
        wallet['lastTransactionType'] = 'credit';
      }
    }

    String sipMsg = isSIPIncreased ? " (Smart Rule: SIP increased by 5%)" : "";
    addNotification(
      "Salary Credited & Split",
      "Salary of ${salaryAmount.toStringAsFixed(0)} allocated. Leftovers to Personal Spend$sipMsg.",
      "salary"
    );

    // 5. Trigger auto-payments / mandates
    _triggerAutoMandates();

    _saveState();
    notifyListeners();
  }

  void runBonusAllocation(double bonusAmount) {
    // Splits bonus: 50% to Investments (SIP Wallet), 30% to Emergency Fund, 20% to Personal Spend
    receiveUpiPayment("Employer Bonus Credit", bonusAmount, "Salary Bonus Credit");

    double sipAlloc = bonusAmount * 0.50;
    double emergencyAlloc = bonusAmount * 0.30;
    double personalAlloc = bonusAmount * 0.20;

    for (var w in _virtualWallets) {
      if (w['category'] == 'sip') {
        w['balance'] = (w['balance'] as num).toDouble() + sipAlloc;
        w['lastTransactionTitle'] = 'Bonus Allocation Credit';
        w['lastTransactionAmount'] = sipAlloc;
        w['lastTransactionType'] = 'credit';
      } else if (w['category'] == 'emergency') {
        w['balance'] = (w['balance'] as num).toDouble() + emergencyAlloc;
        w['lastTransactionTitle'] = 'Bonus Allocation Credit';
        w['lastTransactionAmount'] = emergencyAlloc;
        w['lastTransactionType'] = 'credit';
      } else if (w['category'] == 'personal' || w['name'] == 'Personal Spend') {
        w['balance'] = (w['balance'] as num).toDouble() + personalAlloc;
        w['lastTransactionTitle'] = 'Bonus Allocation Credit';
        w['lastTransactionAmount'] = personalAlloc;
        w['lastTransactionType'] = 'credit';
      }
    }

    addNotification(
      "Bonus Credited & Split",
      "Bonus of ₹${bonusAmount.toStringAsFixed(0)} allocated (50% SIP, 30% Emergency, 20% Personal Spend).",
      "salary"
    );

    _saveState();
    notifyListeners();
  }

  void runAutoSweep() {
    // Sweeps all leftover money exceeding ₹2,000 from Personal Spend
    double personalSpendBalance = 0.0;
    String personalWalletId = '';
    
    for (var w in _virtualWallets) {
      if (w['category'] == 'personal' || w['name'] == 'Personal Spend') {
        personalSpendBalance = (w['balance'] as num).toDouble();
        personalWalletId = w['id'];
        break;
      }
    }

    if (personalSpendBalance > 2000.0) {
      double sweepAmount = personalSpendBalance - 2000.0;
      double halfSweep = sweepAmount / 2.0;

      // Deduct from Personal Spend
      for (var w in _virtualWallets) {
        if (w['id'] == personalWalletId) {
          w['balance'] = 2000.0;
          w['lastTransactionTitle'] = 'Auto Sweep Debit';
          w['lastTransactionAmount'] = sweepAmount;
          w['lastTransactionType'] = 'debit';
        }
      }

      // Add 50% to Emergency Fund and 50% to SIP Wallet
      for (var w in _virtualWallets) {
        if (w['category'] == 'emergency') {
          w['balance'] = (w['balance'] as num).toDouble() + halfSweep;
          w['lastTransactionTitle'] = 'Auto Sweep Credit';
          w['lastTransactionAmount'] = halfSweep;
          w['lastTransactionType'] = 'credit';
        } else if (w['category'] == 'sip') {
          w['balance'] = (w['balance'] as num).toDouble() + halfSweep;
          w['lastTransactionTitle'] = 'Auto Sweep Credit';
          w['lastTransactionAmount'] = halfSweep;
          w['lastTransactionType'] = 'credit';
        }
      }

      addNotification(
        "Auto Sweep Executed",
        "Swept ₹${sweepAmount.toStringAsFixed(0)} from Personal Spend (50% to Emergency, 50% to SIP).",
        "mandate"
      );
      _saveState();
      notifyListeners();
    } else {
      addNotification("Auto Sweep Skipped", "Personal Spend balance is below ₹2,000 threshold.", "system");
    }
  }

  void _triggerAutoMandates() {
    for (var wallet in _virtualWallets) {
      double balance = (wallet['balance'] as num).toDouble();
      if (balance <= 0) continue;

      if (wallet['category'] == 'sip') {
        if (wallet['sips'] != null) {
          try {
            List<dynamic> sipList = jsonDecode(wallet['sips']);
            double spentTotal = 0.0;
            for (var sip in sipList) {
              double amt = (sip['amount'] as num).toDouble();
              if (wallet['balance'] >= amt) {
                wallet['balance'] = (wallet['balance'] as num).toDouble() - amt;
                spentTotal += amt;
                startSIP(sip['name'], amt, 18.0);
                wallet['lastTransactionTitle'] = 'Auto SIP: ${sip['name']}';
                wallet['lastTransactionAmount'] = amt;
                wallet['lastTransactionType'] = 'debit';
              }
            }
            if (spentTotal > 0) {
              wallet['monthlyUsage'] = ((wallet['monthlyUsage'] ?? 0.0) as num).toDouble() + spentTotal;
            }
          } catch (e) {
            wallet['balance'] = 0.0;
            executeAutomatedSIP(balance, "Nifty Index Fund");
          }
        } else {
          wallet['balance'] = 0.0;
          executeAutomatedSIP(balance, "Nifty Index Fund");
        }
      }
      else if (wallet['category'] == 'emi') {
        if (wallet['loans'] != null) {
          try {
            List<dynamic> loanList = jsonDecode(wallet['loans']);
            double spentTotal = 0.0;
            for (var loan in loanList) {
              double amt = (loan['amount'] as num).toDouble();
              if (wallet['balance'] >= amt) {
                wallet['balance'] = (wallet['balance'] as num).toDouble() - amt;
                spentTotal += amt;
                if (_remainingLoanBalance > 0) {
                  payEMI();
                } else {
                  addTransaction("Auto Loan Repaid", "Loans", amt, false, details: "Executed EMI: ${loan['name']}");
                }
                wallet['lastTransactionTitle'] = 'Auto EMI: ${loan['name']}';
                wallet['lastTransactionAmount'] = amt;
                wallet['lastTransactionType'] = 'debit';
                loan['status'] = 'Paid';
              }
            }
            wallet['loans'] = jsonEncode(loanList);
            if (spentTotal > 0) {
              wallet['monthlyUsage'] = ((wallet['monthlyUsage'] ?? 0.0) as num).toDouble() + spentTotal;
            }
          } catch (e) {
            wallet['balance'] = 0.0;
            executeAutomatedEMI(balance, "HDFC Loan repayment");
          }
        } else {
          wallet['balance'] = 0.0;
          executeAutomatedEMI(balance, "HDFC Loan repayment");
        }
      }
      else if (wallet['category'] == 'home') {
        if (wallet['beneficiaries'] != null) {
          try {
            List<dynamic> benList = jsonDecode(wallet['beneficiaries']);
            double spentTotal = 0.0;
            for (var ben in benList) {
              double amt = (ben['amount'] as num).toDouble();
              if (wallet['balance'] >= amt) {
                wallet['balance'] = (wallet['balance'] as num).toDouble() - amt;
                spentTotal += amt;
                executeHomeTransfer(amt, ben['name']);
                wallet['lastTransactionTitle'] = 'Auto Sent to ${ben['name']}';
                wallet['lastTransactionAmount'] = amt;
                wallet['lastTransactionType'] = 'debit';
              }
            }
            if (spentTotal > 0) {
              wallet['monthlyUsage'] = ((wallet['monthlyUsage'] ?? 0.0) as num).toDouble() + spentTotal;
            }
          } catch (e) {
            wallet['balance'] = 0.0;
            executeHomeTransfer(balance, "Parent Account");
          }
        } else {
          wallet['balance'] = 0.0;
          executeHomeTransfer(balance, "Parent Account");
        }
      }
      else if (wallet['category'] == 'rent') {
        String landlord = wallet['landlordName'] ?? "Landlord Sharma Ji";
        double amt = (wallet['value'] as num).toDouble();
        if (wallet['balance'] >= amt) {
          wallet['balance'] = (wallet['balance'] as num).toDouble() - amt;
          executeRentTransfer(amt, landlord);
          wallet['lastTransactionTitle'] = 'Auto Rent to $landlord';
          wallet['lastTransactionAmount'] = amt;
          wallet['lastTransactionType'] = 'debit';
          wallet['monthlyUsage'] = ((wallet['monthlyUsage'] ?? 0.0) as num).toDouble() + amt;
        }
      }
    }
  }

  // --- VIRTUAL WALLET ACTIONS ---
  void createWallet(String name, String type, double val, {String category = 'custom', double goalTarget = 0.0, int priority = 10, bool isLocked = false, String landlordName = '', String landlordUpi = ''}) {
    String id = DateTime.now().millisecondsSinceEpoch.toString();
    _virtualWallets.add({
      'id': id,
      'name': name,
      'type': type,
      'value': val,
      'balance': 0.0,
      'isPaused': false,
      'category': category,
      'priority': priority,
      'goalTarget': goalTarget,
      'isLocked': isLocked,
      'landlordName': landlordName,
      'landlordUpi': landlordUpi,
      'monthlyLimit': goalTarget > 0 ? goalTarget : val,
      'monthlyUsage': 0.0,
      'lastTransactionTitle': 'Wallet Created',
      'lastTransactionAmount': 0.0,
      'lastTransactionType': 'credit',
    });
    addNotification("New virtual wallet added", "Wallet '$name' created ($type: $val).", "wallet");
    _saveState();
    notifyListeners();
  }

  void updateWallet(String id, String name, double val, bool isPaused, {double goalTarget = 0.0, bool isLocked = false, String landlordName = '', String landlordUpi = '', String sips = '', String loans = '', String beneficiaries = '', String tripName = '', int tripCountdownDays = 0, int priority = 10}) {
    for (var w in _virtualWallets) {
      if (w['id'] == id) {
        w['name'] = name;
        w['value'] = val;
        w['isPaused'] = isPaused;
        w['goalTarget'] = goalTarget;
        w['isLocked'] = isLocked;
        w['priority'] = priority;
        if (landlordName.isNotEmpty) w['landlordName'] = landlordName;
        if (landlordUpi.isNotEmpty) w['landlordUpi'] = landlordUpi;
        if (sips.isNotEmpty) w['sips'] = sips;
        if (loans.isNotEmpty) w['loans'] = loans;
        if (beneficiaries.isNotEmpty) w['beneficiaries'] = beneficiaries;
        if (tripName.isNotEmpty) w['tripName'] = tripName;
        if (tripCountdownDays > 0) w['tripCountdownDays'] = tripCountdownDays;
        break;
      }
    }
    _saveState();
    notifyListeners();
  }

  void deleteWallet(String id) {
    double deletedBalance = 0.0;
    String deletedName = "";
    _virtualWallets.removeWhere((w) {
      if (w['id'] == id) {
        deletedBalance = (w['balance'] as num).toDouble();
        deletedName = w['name'];
        return true;
      }
      return false;
    });

    if (deletedBalance > 0) {
      for (var w in _virtualWallets) {
        if (w['category'] == 'personal' || w['name'] == 'Personal Spend') {
          w['balance'] = (w['balance'] as num).toDouble() + deletedBalance;
          w['lastTransactionTitle'] = 'Reclaimed from Deleted Wallet $deletedName';
          w['lastTransactionAmount'] = deletedBalance;
          w['lastTransactionType'] = 'credit';
          break;
        }
      }
    }
    addNotification("Wallet deleted", "Budget for '$deletedName' moved to Personal Spend.", "wallet");
    _saveState();
    notifyListeners();
  }

  bool withdrawWalletToBank(String id, double amount) {
    for (var w in _virtualWallets) {
      if (w['id'] == id) {
        double currentBal = (w['balance'] as num).toDouble();
        if (currentBal >= amount) {
          w['balance'] = currentBal - amount;
          _upiWalletBalance += amount;
          addTransaction("Withdrew from ${w['name']}", "Transfers", amount, true, details: "Manual withdrawal to main account");
          w['lastTransactionTitle'] = 'Manual Withdrawal';
          w['lastTransactionAmount'] = amount;
          w['lastTransactionType'] = 'debit';
          _saveState();
          notifyListeners();
          return true;
        }
      }
    }
    return false;
  }

  bool payFromPersonalSpend(double amount) {
    for (var w in _virtualWallets) {
      if (w['name'] == 'Personal Spend' || w['category'] == 'personal') {
        double balance = (w['balance'] as num).toDouble();
        if (balance >= amount) {
          w['balance'] = balance - amount;
          _upiWalletBalance -= amount;
          w['monthlyUsage'] = ((w['monthlyUsage'] ?? 0.0) as num).toDouble() + amount;
          w['lastTransactionTitle'] = 'UPI Spend payment';
          w['lastTransactionAmount'] = amount;
          w['lastTransactionType'] = 'debit';
          addNotification("UPI spend from Personal Spend", "Deducted ₹${amount.toStringAsFixed(2)}", "spend");
          _saveState();
          notifyListeners();
          return true;
        }
      }
    }
    return false;
  }

  // --- AUTOMATED MANDATES EXECUTION ---
  void executeAutomatedSIP(double amount, String fundName) {
    addTransaction("Auto SIP Invested", "Investments", amount, false, details: "Executed SIP: $fundName");
    addNotification("Auto SIP Executed", "Invested ₹${amount.toStringAsFixed(0)} in $fundName", "mandate");
  }

  void executeAutomatedEMI(double amount, String loanName) {
    addTransaction("Auto EMI Repaid", "Loans", amount, false, details: "Repaid loan EMI: $loanName");
    addNotification("Auto EMI Executed", "Paid loan EMI of ₹${amount.toStringAsFixed(0)} successfully", "mandate");
  }

  void executeHomeTransfer(double amount, String recipientName) {
    addTransaction("Auto Home Transfer", "Transfers", amount, false, details: "Sent monthly support to $recipientName");
    addNotification("Auto Transfer Executed", "Transferred ₹${amount.toStringAsFixed(0)} to $recipientName", "mandate");
  }

  void executeRentTransfer(double amount, String landlord) {
    addTransaction("Auto Rent Transferred", "Transfers", amount, false, details: "Paid to landlord $landlord via UPI auto-pay.");
    addNotification("Auto Rent Executed", "Rent of ₹${amount.toStringAsFixed(0)} paid to $landlord.", "mandate");
  }

  // --- ADVISOR ACTIONS ---
  void onboardNewAdvisor(String name, String sebiReg, String expertise, double fee) {
    String id = DateTime.now().millisecondsSinceEpoch.toString();
    _advisors.add({
      'id': id,
      'name': name,
      'sebiReg': sebiReg,
      'expertise': expertise,
      'fee': fee,
      'rating': 5.0,
    });
    addNotification("New SEBI Advisor onboarded", "$name registered successfully.", "system");
    _saveState();
    notifyListeners();
  }

  bool bookAdvisor(String advisorId, String date, String timeSlot, double fee) {
    if (_upiWalletBalance >= fee) {
      _upiWalletBalance -= fee;
      String id = DateTime.now().millisecondsSinceEpoch.toString();
      _advisorBookings.add({
        'id': id,
        'advisorId': advisorId,
        'date': date,
        'time': timeSlot,
      });
      addTransaction("Advisor Booked", "Services", fee, false, details: "Consultation booked");
      addNotification("Advisor Consultation Booked", "Session scheduled on $date at $timeSlot.", "system");
      _saveState();
      notifyListeners();
      return true;
    }
    return false;
  }

  // --- Reset All (For developer testing) ---
  void resetState() {
    _upiWalletBalance = 25000.0;
    _goldGramsBalance = 0.0;
    _liveGoldRate = 7245.50;
    _goldPriceHistory = [7190.0, 7210.5, 7205.0, 7230.2, 7222.0, 7235.8, 7245.5];
    _activeSIPs = [];
    _loanEligibilityChecked = false;
    _loanApproved = false;
    _approvedLoanLimit = 0.0;
    _activeLoanAmount = 0.0;
    _activeLoanTenureMonths = 0.0;
    _activeLoanEMI = 0.0;
    _remainingLoanBalance = 0.0;
    _hasActiveInsurance = false;
    _insurancePlanName = "";
    _insuranceCoverAmount = 0.0;
    _insurancePremiumPaid = 0.0;
    _rewardCoins = 1369;
    _transactions = [];

    _kycComplete = false;
    _kycPan = "";
    _kycAadhaar = "";
    _kycStatus = "Pending";
    _salaryConfigured = false;
    _expectedSalaryAmount = 80000.0;
    _expectedSalaryDate = 1;
    _salaryKeyword = "SALARY CREDIT";
    _initializeDefaultWallets();
    _initializeDefaultAdvisors();
    _initializeDefaultNotifications();
    _advisorBookings = [];

    _saveState();
    notifyListeners();
  }
}
