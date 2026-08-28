import 'package:get/get.dart';
import 'package:debt_manager/domain/entities/product.dart';
import 'package:debt_manager/data/repositories_impl/product_repository_impl.dart';

class ProductController extends GetxController {
  final ProductRepositoryImpl _repository = ProductRepositoryImpl();
  
  var products = <Product>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  void fetchProducts() async {
    try {
      isLoading(true);
      var fetchedProducts = await _repository.getProducts();
      products.assignAll(fetchedProducts);
    } finally {
      isLoading(false);
    }
  }

  Future<void> addProduct(String name, String barcode, double price, int stock) async {
    final product = Product(
      name: name,
      barcode: barcode.isEmpty ? null : barcode,
      price: price,
      stock: stock,
    );
    await _repository.addProduct(product);
    fetchProducts();
  }

  Future<void> deleteProduct(int id) async {
    await _repository.deleteProduct(id);
    fetchProducts();
  }

  Future<void> updateExistingProduct(Product updatedProduct) async {
    try {
      isLoading(true);
      await _repository.updateProduct(updatedProduct);
      fetchProducts(); // إعادة جلب البيانات لتحديث القائمة في الواجهة
    } finally {
      isLoading(false);
    }
  }
}
