import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:debt_manager/data/repositories_impl/invoice_repository_impl.dart';
import 'package:debt_manager/domain/entities/customer.dart';
import 'package:intl/intl.dart';

class CustomerStatementPage extends StatefulWidget {
  final Customer customer;
  const CustomerStatementPage({super.key, required this.customer});

  @override
  State<CustomerStatementPage> createState() => _CustomerStatementPageState();
}

class _CustomerStatementPageState extends State<CustomerStatementPage> {
  final _invoiceRepo = InvoiceRepositoryImpl();
  Map<int, List<Map<String, dynamic>>> _groupedItems = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStatement();
  }

  Future<void> _fetchStatement() async {
    final items = await _invoiceRepo.getCustomerStatement(widget.customer.id!);
    
    final Map<int, List<Map<String, dynamic>>> grouped = {};
    for (var item in items) {
      final invId = item['invoice_id'] as int? ?? 0;
      if (!grouped.containsKey(invId)) {
        grouped[invId] = [];
      }
      grouped[invId]!.add(item);
    }

    setState(() {
      _groupedItems = grouped;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: const Text('Account Statement', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _groupedItems.isEmpty
                ? _buildEmptyState()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 16),
                        _buildStatementPaper(),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, size: 80, color: Colors.green[300]),
          const SizedBox(height: 16),
          const Text('No outstanding debts.', style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.customer.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Outstanding', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    Text(
                      '\$${widget.customer.totalDebt.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
                if (widget.customer.phone != null && widget.customer.phone!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.phone, color: Colors.white, size: 14),
                        const SizedBox(width: 6),
                        Text(widget.customer.phone!, style: const TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatementPaper() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
            ),
            child: const Row(
              children: [
                Expanded(flex: 3, child: Text('DESCRIPTION', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54, fontSize: 12))),
                Expanded(flex: 1, child: Text('QTY', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54, fontSize: 12))),
                Expanded(flex: 2, child: Text('TOTAL', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54, fontSize: 12))),
              ],
            ),
          ),
          ..._groupedItems.entries.map((entry) => _buildInvoiceSection(entry.value)).toList(),
        ],
      ),
    );
  }

  Widget _buildInvoiceSection(List<Map<String, dynamic>> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    
    final firstItem = items.first;
    final dateStr = firstItem['date'] as String? ?? '';
    final notes = firstItem['notes'] as String? ?? '';
    DateTime date = DateTime.tryParse(dateStr) ?? DateTime.now();
    final formattedDate = DateFormat('MMM dd, yyyy - hh:mm a').format(date);
    
    double sectionTotal = 0;
    for (var item in items) {
      sectionTotal += (item['total'] as num).toDouble();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header (Date & Notes)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          color: Colors.blue[50],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(formattedDate, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[800], fontSize: 13)),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('Note: $notes', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.blue[600], fontSize: 12)),
              ],
            ],
          ),
        ),
        // Items List
        ...items.map((item) {
          final productName = item['product_name'] ?? 'Unknown Item';
          final qty = item['quantity'] ?? 1;
          final total = (item['total'] as num).toDouble();
          
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    productName,
                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    '$qty',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54, fontSize: 14),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '\$${total.toStringAsFixed(2)}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        // Section Footer (Subtotal)
        Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Subtotal: ', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              Text('\$${sectionTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 14)),
            ],
          ),
        ),
        Divider(height: 1, color: Colors.grey[200]),
      ],
    );
  }
}
