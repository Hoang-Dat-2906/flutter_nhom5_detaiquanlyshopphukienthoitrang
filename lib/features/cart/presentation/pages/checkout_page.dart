import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/base_screen.dart';
import '../cubit/cart_cubit.dart';

String _formatCurrency(double amount) {
  return '${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} ₫';
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _deliveryMethod = 'Nhanh'; // 'Nhanh' or 'Hoả tốc'
  String _paymentMethod = 'Thanh toán khi nhận hàng';
  double _shippingFee = 30000;

  double _voucherDiscount = 0;
  String? _voucherCode;
  String _customerName = 'Nguyễn Văn A';
  String _phone = '0123456789';
  String _address = 'Số 1, Đường 1, Quận 1, TP.HCM';

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'Thanh toán',
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          final selectedItems = state.itemList
              .where((item) => state.selectedItemIds.contains(item.product.id))
              .toList();

          if (selectedItems.isEmpty) {
            return const Center(
              child: Text('Không có sản phẩm nào để thanh toán.'),
            );
          }

          final totalItemsPrice = state.total;
          final totalPayment =
              totalItemsPrice + _shippingFee - _voucherDiscount;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 20),
                  children: [
                    // Address Section
                    _buildSectionHeader(
                      Icons.location_on,
                      'Địa chỉ nhận hàng',
                      color: const Color(0xFFEE4D2D),
                    ),
                    _buildAddressSection(),
                    const Divider(thickness: 8, color: Color(0xFFF5F5F5)),

                    // Items Section
                    _buildSectionHeader(Icons.storefront, 'Phụ Kiện Store'),
                    ...selectedItems.map((item) => _buildCheckoutItem(item)),
                    const Divider(thickness: 8, color: Color(0xFFF5F5F5)),

                    // Delivery Method
                    _buildSectionHeader(
                      Icons.local_shipping,
                      'Đơn vị vận chuyển',
                    ),
                    _buildDeliveryOptions(),
                    const Divider(thickness: 8, color: Color(0xFFF5F5F5)),

                    // Voucher
                    _buildVoucherSection(),
                    const Divider(thickness: 8, color: Color(0xFFF5F5F5)),

                    // Payment Method
                    _buildSectionHeader(
                      Icons.payment,
                      'Phương thức thanh toán',
                    ),
                    _buildPaymentOptions(),
                    const Divider(thickness: 8, color: Color(0xFFF5F5F5)),

                    // Order Summary
                    _buildOrderSummary(totalItemsPrice, totalPayment),
                  ],
                ),
              ),
              _buildBottomBar(totalPayment),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(
    IconData icon,
    String title, {
    Color color = Colors.black54,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressSection() {
    return ListTile(
      leading: const Icon(Icons.location_on, color: Color(0xFFEE4D2D)),
      title: Text(
        '$_customerName | $_phone',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(_address),
      trailing: const Icon(Icons.edit),
      onTap: _showEditAddressDialog,
    );
  }

  void _showEditAddressDialog() {
    final nameController = TextEditingController(text: _customerName);
    final phoneController = TextEditingController(text: _phone);
    final addressController = TextEditingController(text: _address);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sửa địa chỉ nhận hàng'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Họ tên'),
              ),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
              ),
              TextField(
                controller: addressController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Địa chỉ'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                _customerName = nameController.text;
                _phone = phoneController.text;
                _address = addressController.text;
              });

              Navigator.pop(context);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutItem(CartItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey[50],
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Image.network(
              item.product.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_not_supported, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                if (item.selectedColor != null || item.selectedSize != null)
                  Text(
                    'Phân loại: ${item.selectedColor ?? ''} ${item.selectedSize ?? ''}'
                        .trim(),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatCurrency(item.product.price)),
                    Text('x${item.quantity}'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryOptions() {
    return Column(
      children: [
        RadioListTile<String>(
          title: const Text('Giao hàng Nhanh'),
          subtitle: const Text('Nhận hàng vào ngày mai'),
          secondary: Text(_formatCurrency(30000)),
          value: 'Nhanh',
          groupValue: _deliveryMethod,
          activeColor: const Color(0xFFEE4D2D),
          onChanged: (value) {
            setState(() {
              _deliveryMethod = value!;
              _shippingFee = 30000;
            });
          },
        ),
        RadioListTile<String>(
          title: const Text('Giao hàng Hoả tốc'),
          subtitle: const Text('Nhận hàng trong vòng 2 giờ'),
          secondary: Text(_formatCurrency(50000)),
          value: 'Hoả tốc',
          groupValue: _deliveryMethod,
          activeColor: const Color(0xFFEE4D2D),
          onChanged: (value) {
            setState(() {
              _deliveryMethod = value!;
              _shippingFee = 50000;
            });
          },
        ),
      ],
    );
  }

  Widget _buildVoucherSection() {
    return ListTile(
      leading: const Icon(Icons.confirmation_number, color: Color(0xFFEE4D2D)),
      title: const Text('Voucher / Mã giảm giá'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _voucherCode == null ? 'Chọn hoặc nhập mã' : _voucherCode!,
            style: const TextStyle(color: Colors.grey),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: () {
        final controller = TextEditingController();

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Tìm kiếm Voucher'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Nhập mã voucher',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Đóng'),
              ),
              FilledButton(
                onPressed: () {
                  final code = controller.text.trim().toUpperCase();

                  final vouchers = {
                    'SALE10': 10000.0,
                    'SALE50': 50000.0,
                    'WELCOME': 20000.0,
                  };

                  if (vouchers.containsKey(code)) {
                    setState(() {
                      _voucherCode = code;
                      _voucherDiscount = vouchers[code]!;
                    });

                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Áp dụng $code thành công')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Voucher không hợp lệ')),
                    );
                  }
                },
                child: const Text('Áp dụng'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentOptions() {
    return Column(
      children: [
        RadioListTile<String>(
          title: const Text('Thanh toán khi nhận hàng (COD)'),
          value: 'Thanh toán khi nhận hàng',
          groupValue: _paymentMethod,
          activeColor: const Color(0xFFEE4D2D),
          onChanged: (value) => setState(() => _paymentMethod = value!),
        ),
        RadioListTile<String>(
          title: const Text('Thẻ Tín dụng/Ghi nợ'),
          value: 'Thẻ tín dụng',
          groupValue: _paymentMethod,
          activeColor: const Color(0xFFEE4D2D),
          onChanged: (value) => setState(() => _paymentMethod = value!),
        ),
      ],
    );
  }

  Widget _buildOrderSummary(double itemTotal, double total) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chi tiết thanh toán',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          if (_voucherDiscount > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Voucher (${_voucherCode ?? ''})',
                  style: const TextStyle(color: Colors.green),
                ),
                Text(
                  '-${_formatCurrency(_voucherDiscount)}',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng tiền hàng',

                style: TextStyle(color: Colors.black54),
              ),
              Text(_formatCurrency(itemTotal)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng phí vận chuyển',
                style: TextStyle(color: Colors.black54),
              ),
              Text(_formatCurrency(_shippingFee)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng thanh toán',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                _formatCurrency(total),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEE4D2D),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(double totalPayment) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -2),
            blurRadius: 4,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Tổng thanh toán',
                      style: TextStyle(fontSize: 12),
                    ),
                    Text(
                      _formatCurrency(totalPayment),
                      style: const TextStyle(
                        color: Color(0xFFEE4D2D),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đặt hàng thành công!')),
                );
                context.read<CartCubit>().removeSelectedItems();
                context.pop();
              },
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                color: const Color(0xFFEE4D2D),
                alignment: Alignment.center,
                child: const Text(
                  'Đặt hàng',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
