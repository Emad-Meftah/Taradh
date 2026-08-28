import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:debt_manager/presentation/controllers/invoice_controller.dart';
import 'package:debt_manager/presentation/controllers/product_controller.dart';
import 'package:debt_manager/presentation/controllers/customer_controller.dart';
import 'package:debt_manager/presentation/pages/barcode_scanner_page.dart';

class CreateInvoicePage extends StatelessWidget {
  const CreateInvoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final InvoiceController invoiceController = Get.put(InvoiceController());
    final ProductController productController = Get.put(ProductController());
    final CustomerController customerController = Get.put(CustomerController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Invoice'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () async {
              final result = await Get.to(() => const BarcodeScannerPage());
              if (result != null && result is String) {
                final matches = productController.products.where((p) => p.barcode == result);
                if (matches.isNotEmpty) {
                  final product = matches.first;
                  if (product.stock > 0) {
                    invoiceController.addToCart(product, 1);
                    Get.snackbar('Added', '${product.name} added to cart', snackPosition: SnackPosition.BOTTOM);
                  } else {
                    Get.snackbar('Out of Stock', '${product.name} is out of stock', snackPosition: SnackPosition.BOTTOM);
                  }
                } else {
                  Get.snackbar('Not Found', 'No product found with this barcode', snackPosition: SnackPosition.BOTTOM);
                }
              }
            },
          ),
        ],
      ),
      body: Row(
        children: [
          // Left side: Products List
          Expanded(
            flex: 2,
            child: Obx(() {
              if (productController.products.isEmpty) {
                return const Center(child: Text('No products available.'));
              }
              return ListView.builder(
                itemCount: productController.products.length,
                itemBuilder: (context, index) {
                  final product = productController.products[index];
                  return ListTile(
                    title: Text(product.name),
                    subtitle: Text('\$${product.price.toStringAsFixed(2)} - Stock: ${product.stock}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: () {
                        if (product.stock > 0) {
                          invoiceController.addToCart(product, 1);
                        } else {
                          Get.snackbar('Out of Stock', '${product.name} is out of stock');
                        }
                      },
                    ),
                  );
                },
              );
            }),
          ),
          const VerticalDivider(width: 1),
          // Right side: Cart and Checkout
          // Right side: Receipt and Checkout
          Expanded(
            flex: 3,
            child: Container(
              color: Colors.grey[200], // Background to make the receipt pop
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('STORE RECEIPT', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                          const SizedBox(height: 8),
                          TextField(
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              hintText: 'Holder Name (Optional)',
                              isDense: true,
                              border: UnderlineInputBorder(),
                            ),
                            onChanged: (val) => invoiceController.holderName.value = val,
                          ),
                          const SizedBox(height: 4),
                          Obx(() {
                            final date = invoiceController.invoiceDate.value;
                            return GestureDetector(
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: date,
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                );
                                if (picked != null) invoiceController.invoiceDate.value = picked;
                              },
                              child: Text(
                                '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline, fontWeight: FontWeight.bold),
                              ),
                            );
                          }),
                          const Divider(thickness: 2, height: 24),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(flex: 3, child: Text('Item', style: TextStyle(fontWeight: FontWeight.bold))),
                              Expanded(flex: 1, child: Text('Qty', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                              Expanded(flex: 2, child: Text('Total', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),
                              SizedBox(width: 32), // Space for delete icon
                            ],
                          ),
                          const Divider(thickness: 2, height: 24),
                          Expanded(
                            child: Obx(() {
                              if (invoiceController.cartItems.isEmpty) {
                                return const Center(child: Text('Scan or add items', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)));
                              }
                              return ListView.builder(
                                itemCount: invoiceController.cartItems.length,
                                itemBuilder: (context, index) {
                                  final item = invoiceController.cartItems[index];
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Text(item.product?.name ?? item.customProductName ?? 'Unknown', overflow: TextOverflow.ellipsis),
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Text('${item.quantity}', textAlign: TextAlign.center),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text('\$${(item.quantity * item.price).toStringAsFixed(2)}', textAlign: TextAlign.right),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.close, size: 18, color: Colors.red),
                                          constraints: const BoxConstraints(),
                                          padding: const EdgeInsets.only(left: 14),
                                          onPressed: () => invoiceController.removeFromCart(index),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            }),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber.shade300,
                                foregroundColor: Colors.black87,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 2,
                              ),
                              onPressed: () => _showAddManualItemDialog(context, invoiceController),
                              icon: const Icon(Icons.add_box_rounded, size: 28, color: Colors.deepOrange),
                              label: const Text(
                                'ADD PRODUCT',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                              ),
                            ),
                          ),
                          const Divider(thickness: 2, height: 24),
                          Obx(() => Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('GRAND TOTAL', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  Text('\$${invoiceController.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                                ],
                              )),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Register as Debt?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                Switch(
                                  value: invoiceController.isDebt.value,
                                  onChanged: (val) => invoiceController.isDebt.value = val,
                                ),
                              ],
                            ),
                          ),
                          if (invoiceController.isDebt.value) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  hint: const Text('Select Customer for Debt'),
                                  value: invoiceController.selectedCustomerId.value,
                                  isExpanded: true,
                                  items: customerController.customers.map((customer) {
                                    return DropdownMenuItem<int>(
                                      value: customer.id,
                                      child: Text(customer.name),
                                    );
                                  }).toList(),
                                  onChanged: (val) => invoiceController.selectedCustomerId.value = val,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                              child: TextField(
                                decoration: const InputDecoration(
                                  hintText: 'Add notes (optional)',
                                  border: InputBorder.none,
                                ),
                                onChanged: (val) => invoiceController.notes.value = val,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.check_circle),
                            label: const Text('Complete Checkout', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            onPressed: invoiceController.cartItems.isEmpty ? null : () async {
                              bool success = await invoiceController.checkout();
                              if (success) {
                                Get.back();
                                Get.snackbar('Success', 'Invoice created successfully!', backgroundColor: Colors.green, colorText: Colors.white);
                              }
                            },
                          ),
                        ],
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddManualItemDialog(BuildContext context, InvoiceController controller) {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final priceCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Add Manual Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Item Name'),
            ),
            TextField(
              controller: qtyCtrl,
              decoration: const InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: priceCtrl,
              decoration: const InputDecoration(labelText: 'Unit Price'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final qty = int.tryParse(qtyCtrl.text) ?? 1;
              final price = double.tryParse(priceCtrl.text) ?? 0.0;
              if (name.isNotEmpty && price > 0) {
                controller.addManualItem(name, qty, price);
                Get.back();
              } else {
                Get.snackbar('Error', 'Please enter valid details');
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
