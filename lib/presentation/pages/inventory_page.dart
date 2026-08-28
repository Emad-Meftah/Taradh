import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:debt_manager/presentation/controllers/product_controller.dart';
import 'package:debt_manager/presentation/pages/add_product_page.dart';
import 'package:debt_manager/domain/entities/product.dart'; // تأكد من استيراد كائن المنتج

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.put(ProductController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Management'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.products.isEmpty) {
          return const Center(child: Text('No products found. Add some!'));
        }
        return ListView.builder(
          itemCount: controller.products.length,
          itemBuilder: (context, index) {
            final product = controller.products[index];
            return ListTile(
              leading: const Icon(Icons.inventory_2),
              title: Text(product.name),
              subtitle: Text('Stock: ${product.stock} | Price: \$${product.price.toStringAsFixed(2)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min, // مهم جداً لمنع الخطأ في حجم الـ Row
                children: [
                  // زر التعديل الجديد
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showEditProductDialog(context, controller, product),
                  ),
                  // زر الحذف القديم
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      Get.defaultDialog(
                        title: 'Delete Product',
                        middleText: 'Are you sure you want to delete ${product.name}?',
                        textCancel: 'Cancel',
                        textConfirm: 'Delete',
                        confirmTextColor: Colors.white,
                        buttonColor: Colors.red,
                        onConfirm: () {
                          controller.deleteProduct(product.id!);
                          Get.back();
                        },
                      );
                    }
                  ),
                ],
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const AddProductPage()),
        child: const Icon(Icons.add),
      ),
    );
  }

  // النافذة المنبثقة الخاصة بتعديل المنتج
  void _showEditProductDialog(BuildContext context, ProductController controller, Product product) {
    // تعبئة الحقول ببيانات المنتج الحالية
    final nameCtrl = TextEditingController(text: product.name);
    final barcodeCtrl = TextEditingController(text: product.barcode ?? '');
    final priceCtrl = TextEditingController(text: product.price.toString());
    final stockCtrl = TextEditingController(text: product.stock.toString());

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Product Name'),
              ),
              TextField(
                controller: barcodeCtrl,
                decoration: const InputDecoration(labelText: 'Barcode (Optional)'),
              ),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Unit Price'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              TextField(
                controller: stockCtrl,
                decoration: const InputDecoration(labelText: 'Stock Quantity'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
            onPressed: () {
              final name = nameCtrl.text.trim();
              final barcode = barcodeCtrl.text.trim();
              final price = double.tryParse(priceCtrl.text) ?? product.price;
              final stock = int.tryParse(stockCtrl.text) ?? product.stock;

              if (name.isNotEmpty && price >= 0 && stock >= 0) {
                // إنشاء كائن منتج جديد بالبيانات المعدلة مع الاحتفاظ بنفس الـ ID
                final updatedProduct = Product(
                  id: product.id,
                  name: name,
                  barcode: barcode.isEmpty ? null : barcode,
                  price: price,
                  stock: stock,
                );
                
                controller.updateExistingProduct(updatedProduct);
                Get.back(); // إغلاق النافذة
                Get.snackbar('Success', '${name} updated successfully!', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.green, colorText: Colors.white);
              } else {
                Get.snackbar('Error', 'Please enter valid details', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red, colorText: Colors.white);
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }
}