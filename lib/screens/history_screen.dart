import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../main.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = StateProvider.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Transaction History',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          if (state.transactions.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                state.resetState();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Transactions and app state reset!")),
                );
              },
              icon: const Icon(Icons.refresh, color: Colors.red, size: 16),
              label: const Text("Reset All", style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: state.transactions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_toggle_off, color: Colors.grey[300], size: 64),
                  const SizedBox(height: 12),
                  Text(
                    "No transactions yet",
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF8A8F96)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Transactions will appear here after payments.",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: state.transactions.length,
              itemBuilder: (context, index) {
                final tx = state.transactions[index];
                final isCredit = tx['isCredit'] ?? false;
                final amt = tx['amount'] ?? 0.0;
                final date = DateTime.tryParse(tx['timestamp'] ?? "") ?? DateTime.now();

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD9D9D9)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: isCredit ? const Color(0xFFF2F2F2) : const Color(0xFFF2F2F2),
                            radius: 18,
                            child: Icon(
                              isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                              color: isCredit ? const Color(0xFFD1AA68) : const Color(0xFF7A4E1A),
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx['title'] ?? "Transfer",
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF7A4E1A)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "${tx['category']} • ${DateFormat('dd MMM, hh:mm a').format(date)}",
                                style: const TextStyle(fontSize: 10, color: Color(0xFF8A8F96)),
                              ),
                              if (tx['details'] != null && tx['details'].toString().isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  tx['details'],
                                  style: const TextStyle(fontSize: 9, color: Color(0xFF8A8F96), fontStyle: FontStyle.italic),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      Text(
                        (isCredit ? "+" : "-") + currencyFormatter.format(amt),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: isCredit ? const Color(0xFFD1AA68) : const Color(0xFF7A4E1A),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
