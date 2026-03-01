import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../providers/order_providers.dart';
import '../../../menu/presentation/providers/menu_providers.dart';
import '../../../hall/presentation/providers/hall_providers.dart';
import '../../../menu/data/models/menu_models.dart';

class OrderCreateScreen extends ConsumerStatefulWidget {
  const OrderCreateScreen({super.key});

  @override
  ConsumerState<OrderCreateScreen> createState() =>
      _OrderCreateScreenState();
}

class _OrderCreateScreenState extends ConsumerState<OrderCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  String? _tableId;
  String _orderType = 'dine-in';
  final _customerNameCtrl = TextEditingController();
  final _customerPhoneCtrl = TextEditingController();
  final _deliveryAddrCtrl = TextEditingController();

  // Cart: dishId → {dish, quantity, note}
  final Map<String, _CartEntry> _cart = {};

  @override
  void dispose() {
    _customerNameCtrl.dispose();
    _customerPhoneCtrl.dispose();
    _deliveryAddrCtrl.dispose();
    super.dispose();
  }

  double get _total => _cart.values
      .fold(0, (s, e) => s + e.dish.effectivePrice * e.quantity);

  void _addToCart(Dish dish) {
    setState(() {
      if (_cart.containsKey(dish.id)) {
        _cart[dish.id]!.quantity++;
      } else {
        _cart[dish.id] = _CartEntry(dish: dish, quantity: 1);
      }
    });
  }

  void _removeFromCart(String dishId) {
    setState(() {
      if (_cart.containsKey(dishId)) {
        if (_cart[dishId]!.quantity > 1) {
          _cart[dishId]!.quantity--;
        } else {
          _cart.remove(dishId);
        }
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_cart.isEmpty) {
      setState(() => _error = 'Add at least one item');
      return;
    }
    if (_tableId == null && _orderType == 'dine-in') {
      setState(() => _error = 'Select a table for dine-in orders');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = _cart.values
          .map((e) => {
                'dish_id': e.dish.id,
                'dish_name': e.dish.name,
                'quantity': e.quantity,
                'unit_price': e.dish.effectivePrice,
                if (e.note != null) 'note': e.note,
              })
          .toList();
      final body = <String, dynamic>{
        'table_id': _tableId ?? '',
        'order_type': _orderType,
        'items': items,
        if (_customerNameCtrl.text.isNotEmpty)
          'customer_name': _customerNameCtrl.text.trim(),
        if (_customerPhoneCtrl.text.isNotEmpty)
          'customer_phone': _customerPhoneCtrl.text.trim(),
        if (_deliveryAddrCtrl.text.isNotEmpty)
          'delivery_address': _deliveryAddrCtrl.text.trim(),
      };
      await ref.read(orderListProvider.notifier).create(body);
      if (mounted) context.pop();
    } catch (e) {
      setState(() =>
          _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Widget> _buildMenuItems(
      List<Dish> dishes, List<Category> categories) {
    final widgets = <Widget>[];

    // Per-category sections
    for (final cat in categories) {
      final catDishes =
          dishes.where((d) => d.categoryId == cat.id).toList();
      if (catDishes.isEmpty) continue;
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: Text(
            cat.name,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: AppColors.gray600),
          ),
        ),
      );
      for (final dish in catDishes) {
        widgets.add(_DishPickerTile(
          dish: dish,
          qty: _cart[dish.id]?.quantity ?? 0,
          onAdd: () => _addToCart(dish),
          onRemove: () => _removeFromCart(dish.id),
        ));
      }
    }

    // Uncategorised dishes
    final catIds = categories.map((c) => c.id).toSet();
    final uncatDishes =
        dishes.where((d) => !catIds.contains(d.categoryId)).toList();
    if (uncatDishes.isNotEmpty) {
      widgets.add(
        const Padding(
          padding: EdgeInsets.only(top: 4, bottom: 4),
          child: Text(
            'Other',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: AppColors.gray600),
          ),
        ),
      );
      for (final dish in uncatDishes) {
        widgets.add(_DishPickerTile(
          dish: dish,
          qty: _cart[dish.id]?.quantity ?? 0,
          onAdd: () => _addToCart(dish),
          onRemove: () => _removeFromCart(dish.id),
        ));
      }
    }

    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final dishes = ref.watch(dishListProvider).valueOrNull ?? [];
    final categories = ref.watch(categoryListProvider).valueOrNull ?? [];
    final halls = ref.watch(hallListProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Order'),
        actions: [
          if (_cart.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '\$${_total.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Order type ──────────────────────────────────────
                  _SectionTitle('Order Type'),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                          value: 'dine-in', label: Text('Dine In')),
                      ButtonSegment(
                          value: 'delivery', label: Text('Delivery')),
                      ButtonSegment(
                          value: 'reservation',
                          label: Text('Reservation')),
                    ],
                    selected: {_orderType},
                    onSelectionChanged: (s) =>
                        setState(() => _orderType = s.first),
                  ),
                  const SizedBox(height: 16),

                  // ── Table picker (dine-in only) ────────────────────
                  if (_orderType == 'dine-in') ...[
                    _SectionTitle('Table'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _tableId,
                      decoration:
                          const InputDecoration(labelText: 'Select Table'),
                      hint: const Text('Choose a table'),
                      items: halls
                          .expand<DropdownMenuItem<String>>((hall) {
                            final tablesAsync =
                                ref.watch(hallTablesProvider(hall.id));
                            return tablesAsync.valueOrNull
                                    ?.map<DropdownMenuItem<String>>(
                                      (t) => DropdownMenuItem<String>(
                                        value: t.id,
                                        child: Text(
                                            '${hall.name} — Table #${t.number} (${t.seats} seats)'),
                                      ),
                                    )
                                    .toList() ??
                                const <DropdownMenuItem<String>>[];
                          })
                          .toList(),
                      onChanged: (v) => setState(() => _tableId = v),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Customer info ──────────────────────────────────
                  _SectionTitle('Customer (optional)'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _customerNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Customer Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _customerPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  if (_orderType == 'delivery') ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _deliveryAddrCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Delivery Address',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),

                  // ── Menu browser ───────────────────────────────────
                  _SectionTitle('Add Items'),
                  const SizedBox(height: 8),
                  if (dishes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                          child: Text('No dishes available',
                              style:
                                  TextStyle(color: AppColors.gray400))),
                    )
                  else
                    ..._buildMenuItems(dishes, categories),

                  // ── Cart summary ───────────────────────────────────
                  if (_cart.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _SectionTitle('Order Summary'),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            ..._cart.values.map((e) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4),
                                  child: Row(
                                    children: [
                                      Text('${e.quantity}×',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.blue)),
                                      const SizedBox(width: 6),
                                      Expanded(child: Text(e.dish.name)),
                                      Text(
                                          '\$${(e.dish.effectivePrice * e.quantity).toStringAsFixed(2)}'),
                                    ],
                                  ),
                                )),
                            const Divider(),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold)),
                                Text(
                                  '\$${_total.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: AppColors.blue),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(_error!,
                          style:
                              const TextStyle(color: AppColors.error)),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
            // ── Bottom submit ────────────────────────────────────────
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: AppButton(
                  label: _cart.isEmpty
                      ? 'Add items above'
                      : 'Place Order (\$${_total.toStringAsFixed(2)})',
                  loading: _loading,
                  fullWidth: true,
                  onPressed:
                      (_loading || _cart.isEmpty) ? null : _submit,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartEntry {
  final Dish dish;
  int quantity;
  String? note;

  _CartEntry({required this.dish, required this.quantity});
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
          color: AppColors.gray500,
          letterSpacing: 0.5,
        ),
      );
}

class _DishPickerTile extends StatelessWidget {
  final Dish dish;
  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _DishPickerTile({
    required this.dish,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dish.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                  Text(
                    '\$${dish.effectivePrice.toStringAsFixed(2)}  ·  ${dish.preparationTime} min',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.gray500),
                  ),
                ],
              ),
            ),
            if (qty == 0)
              IconButton(
                icon: const Icon(Icons.add_circle_outline,
                    color: AppColors.blue),
                onPressed: onAdd,
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline,
                        color: AppColors.gray500),
                    onPressed: onRemove,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text('$qty',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppColors.blue)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline,
                        color: AppColors.blue),
                    onPressed: onAdd,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
