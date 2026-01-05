import '../models/category_model.dart';
import '../sources/catalog_local_source.dart';

class CatalogRepository {
  final CatalogLocalSource source;

  CatalogRepository(this.source);

  Future<List<Category>> getCategories() {
    return source.loadCatalog();
  }
}
