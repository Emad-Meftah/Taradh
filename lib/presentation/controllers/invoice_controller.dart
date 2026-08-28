import 'package:get/get.dart';
import 'package:debt_manager/domain/entities/invoice.dart';
import 'package:debt_manager/domain/entities/product.dart';
import 'package:debt_manager/data/repositories_impl/invoice_repository_impl.dart';
import 'package:debt_manager/presentation/controllers/customer_controller.dart';
import 'package:debt_manager/presentation/controllers/product_controller.dart';

class InvoiceController extends GetxController {
  final InvoiceRepositoryImpl _repository = InvoiceRepositoryImpl();
  
  var cartItems = <InvoiceItem>[].obs;
  var selectedCustomerId = RxnInt();
  var isDebt = false.obs;
  var notes = ''.obs;
  var holderName = ''.obs;
  var invoiceDate = DateTime.now().obs;

  double get totalAmount => cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity));

  void addToCart(Product product, int quantity) {
    var existingItemIndex = cartItems.indexWhere((item) => item.productId == product.id);
    if (existingItemIndex >= 0) {
      var item = cartItems[existingItemIndex];
      cartItems[existingItemIndex] = InvoiceItem(
        productId: item.productId,
        quantity: item.quantity + quantity,
        price: item.price,
        product: product,
      );
    } else {
      cartItems.add(InvoiceItem(
        productId: product.id!,
        quantity: quantity,
        price: product.price,
        product: product,
      ));
    }
  }

  void removeFromCart(int index) {
    cartItems.removeAt(index);
  }

  void clearCart() {
    cartItems.clear();
    selectedCustomerId.value = null;
    isDebt.value = false;
    notes.value = '';
    holderName.value = '';
    invoiceDate.value = DateTime.now();
  }

  void addManualItem(String name, int quantity, double price) {
    cartItems.add(InvoiceItem(
      productId: null,
      customProductName: name,
      quantity: quantity,
      price: price,
    ));
  }

  Future<bool> checkout() async {
    if (cartItems.isEmpty) {
      Get.snackbar('Error', 'Cart is empty');
      return false;
    }

    if (isDebt.value && selectedCustomerId.value == null) {
      Get.snackbar('Error', 'Please select a customer for debt invoice');
      return false;
    }

    final invoice = Invoice(
      customerId: selectedCustomerId.value,
      holderName: holderName.value.isEmpty ? null : holderName.value,
      totalAmount: totalAmount,
      date: invoiceDate.value,
      isDebt: isDebt.value,
      items: cartItems.toList(),
      notes: notes.value.isEmpty ? null : notes.value,
    );

    await _repository.createInvoice(invoice);
    clearCart();
    
    // Refresh products and customers
    if (Get.isRegistered<ProductController>()) {
      Get.find<ProductController>().fetchProducts();
    }
    if (Get.isRegistered<CustomerController>()) {
      Get.find<CustomerController>().fetchCustomers();
    }
    
    Get.snackbar('Success', 'Invoice created successfully!');
    return true;
  }
}
