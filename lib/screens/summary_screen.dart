import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/split_provider.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  void _shareSummary(
    BuildContext context,
    SplitProvider provider,
    Map<String, double> split,
  ) {
    StringBuffer sb = StringBuffer();
    sb.writeln('🧾 Bill Split Summary');
    sb.writeln('--------------------');
    sb.writeln('Subtotal: ₦${provider.subtotal.toStringAsFixed(2)}');
    sb.writeln('Tax: ₦${provider.calculatedTax.toStringAsFixed(2)}');
    sb.writeln('Tip: ₦${provider.calculatedTip.toStringAsFixed(2)}');
    sb.writeln('Total: ₦${provider.total.toStringAsFixed(2)}');
    sb.writeln('--------------------');

    for (var person in provider.people) {
      final amount = split[person.id] ?? 0.0;
      if (amount > 0) {
        sb.writeln(
          '${person.name}: ₦${amount.toStringAsFixed(0)}',
        ); // Rounded to nearest Naira
      }
    }
    sb.writeln('--------------------');
    sb.writeln('Generated with Naira Split');

    Share.share(sb.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Final Split'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              final provider = context.read<SplitProvider>();
              final split = provider.calculateSplit();
              _shareSummary(context, provider, split);
            },
          ),
        ],
      ),
      body: Consumer<SplitProvider>(
        builder: (context, provider, child) {
          final split = provider.calculateSplit();

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                color: Theme.of(context).colorScheme.primary,
                width: double.infinity,
                child: Column(
                  children: [
                    const Text(
                      'Total Bill',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₦${provider.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.people.length,
                  itemBuilder: (context, index) {
                    final person = provider.people[index];
                    final amount = split[person.id] ?? 0.0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 0,
                      color: Colors.grey.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              person.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '₦${amount.toStringAsFixed(0)}', // Rounded to nearest Naira
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      provider.reset();
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.redAccent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      foregroundColor: Colors.redAccent,
                    ),
                    child: const Text('Start New Split'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
