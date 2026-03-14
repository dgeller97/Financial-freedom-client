import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/category_bundle.dart';
import '../data/category_repository.dart';

final categoryBundleProvider = FutureProvider<CategoryBundle>(
  (ref) => ref.watch(categoryRepositoryProvider).getCategoryBundle(),
);
