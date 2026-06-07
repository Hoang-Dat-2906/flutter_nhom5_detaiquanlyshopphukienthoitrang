import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/catalog_repository.dart';
import '../../../../core/models/product.dart';

class CartItem extends Equatable {
  const CartItem({
    required this.product,
    required this.quantity,
    this.selectedColor,
    this.selectedSize,
  });

  final Product product;
  final int quantity;
  final String? selectedColor;
  final String? selectedSize;

  double get lineTotal => product.price * quantity;

  CartItem copyWith({
    int? quantity,
    String? selectedColor,
    String? selectedSize,
  }) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
      selectedColor: selectedColor ?? this.selectedColor,
      selectedSize: selectedSize ?? this.selectedSize,
    );
  }

  @override
  List<Object?> get props => [product, quantity, selectedColor, selectedSize];
}

class CartState extends Equatable {
  const CartState({required this.items, required this.selectedItemIds});

  factory CartState.initial() =>
      const CartState(items: {}, selectedItemIds: {});

  final Map<String, CartItem> items;
  final Set<String> selectedItemIds;

  List<CartItem> get itemList => items.values.toList(growable: false);

  double get total => selectedItemIds.fold<double>(0, (sum, id) {
    final item = items[id];
    if (item != null) return sum + item.lineTotal;
    return sum;
  });

  int get itemCount => selectedItemIds.fold<int>(0, (sum, id) {
    final item = items[id];
    if (item != null) return sum + item.quantity;
    return sum;
  });

  bool get isAllSelected =>
      items.isNotEmpty && selectedItemIds.length == items.length;

  CartState copyWith({
    Map<String, CartItem>? items,
    Set<String>? selectedItemIds,
  }) {
    return CartState(
      items: items ?? this.items,
      selectedItemIds: selectedItemIds ?? this.selectedItemIds,
    );
  }

  @override
  List<Object?> get props => [items, selectedItemIds];
}

class CartCubit extends Cubit<CartState> {
  CartCubit(this._catalogRepository) : super(CartState.initial());

  final CatalogRepository _catalogRepository;

  void addProduct(Product product, {String? color, String? size}) {
    final current = Map<String, CartItem>.from(state.items);
    final existing = current[product.id];
    current[product.id] = existing == null
        ? CartItem(
            product: product,
            quantity: 1,
            selectedColor: color,
            selectedSize: size,
          )
        : existing.copyWith(
            quantity: existing.quantity + 1,
            selectedColor: color,
            selectedSize: size,
          );
    final currentSelected = Set<String>.from(state.selectedItemIds);
    currentSelected.add(product.id);
    emit(state.copyWith(items: current, selectedItemIds: currentSelected));
  }

  void increment(String productId) {
    final current = Map<String, CartItem>.from(state.items);
    final item = current[productId];
    if (item == null) {
      return;
    }

    current[productId] = item.copyWith(quantity: item.quantity + 1);
    emit(state.copyWith(items: current));
  }

  void decrement(String productId) {
    final current = Map<String, CartItem>.from(state.items);
    final item = current[productId];
    if (item == null) {
      return;
    }

    if (item.quantity <= 1) {
      current.remove(productId);
      final currentSelected = Set<String>.from(state.selectedItemIds)
        ..remove(productId);
      emit(state.copyWith(items: current, selectedItemIds: currentSelected));
    } else {
      current[productId] = item.copyWith(quantity: item.quantity - 1);
      emit(state.copyWith(items: current));
    }
  }

  void remove(String productId) {
    final current = Map<String, CartItem>.from(state.items)..remove(productId);
    final currentSelected = Set<String>.from(state.selectedItemIds)
      ..remove(productId);
    emit(state.copyWith(items: current, selectedItemIds: currentSelected));
  }

  void removeSelectedItems() {
    final current = Map<String, CartItem>.from(state.items);
    for (final id in state.selectedItemIds) {
      current.remove(id);
    }
    emit(state.copyWith(items: current, selectedItemIds: {}));
  }

  void toggleItemSelection(String productId) {
    final currentSelected = Set<String>.from(state.selectedItemIds);
    if (currentSelected.contains(productId)) {
      currentSelected.remove(productId);
    } else {
      currentSelected.add(productId);
    }
    emit(state.copyWith(selectedItemIds: currentSelected));
  }

  void toggleSelectAll() {
    if (state.isAllSelected) {
      emit(state.copyWith(selectedItemIds: {}));
    } else {
      emit(state.copyWith(selectedItemIds: Set<String>.from(state.items.keys)));
    }
  }

  void selectOnly(String productId) {
    emit(state.copyWith(selectedItemIds: {productId}));
  }

  /// Mua ngay: thêm sản phẩm vào giỏ với đúng [quantity] và
  /// chỉ chọn item này để checkout hiển thị đúng.
  void buyNow(
    Product product, {
    String? color,
    String? size,
    int quantity = 1,
  }) {
    final current = Map<String, CartItem>.from(state.items);
    current[product.id] = CartItem(
      product: product,
      quantity: quantity,
      selectedColor: color,
      selectedSize: size,
    );
    // Chỉ chọn sản phẩm này để checkout hiển thị đúng
    emit(state.copyWith(items: current, selectedItemIds: {product.id}));
  }

  void clear() => emit(CartState.initial());

  Product getProduct(String id) => _catalogRepository.byId(id);
}
