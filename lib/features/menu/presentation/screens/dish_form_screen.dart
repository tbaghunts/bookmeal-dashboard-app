import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../providers/menu_providers.dart';

class DishFormScreen extends ConsumerStatefulWidget {
  final String? dishId;

  const DishFormScreen({super.key, this.dishId});

  @override
  ConsumerState<DishFormScreen> createState() => _DishFormScreenState();
}

class _DishFormScreenState extends ConsumerState<DishFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _costPriceCtrl = TextEditingController();
  final _prepTimeCtrl = TextEditingController();
  final _caloriesCtrl = TextEditingController();
  final _skuCtrl = TextEditingController();

  String? _categoryId;
  bool _isAvailable = true;
  bool _isFeatured = false;
  bool _isPopular = false;
  bool _isNew = false;
  int _spicyLevel = 0;

  static const _allergenOptions = [
    'gluten', 'dairy', 'eggs', 'nuts', 'peanuts',
    'soy', 'shellfish', 'fish', 'sesame',
  ];
  static const _dietOptions = [
    'vegetarian', 'vegan', 'gluten-free', 'halal', 'kosher',
  ];

  final Set<String> _selectedAllergens = {};
  final Set<String> _selectedDietTypes = {};

  @override
  void initState() {
    super.initState();
    if (widget.dishId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _populate());
    }
  }

  void _populate() {
    final dish = ref
        .read(dishListProvider)
        .valueOrNull
        ?.firstWhere((d) => d.id == widget.dishId, orElse: () => throw '');
    if (dish == null) return;
    _nameCtrl.text = dish.name;
    _descCtrl.text = dish.description;
    _priceCtrl.text = dish.price.toString();
    _costPriceCtrl.text = dish.costPrice?.toString() ?? '';
    _prepTimeCtrl.text = dish.preparationTime.toString();
    _caloriesCtrl.text = dish.calories?.toString() ?? '';
    _skuCtrl.text = dish.sku ?? '';
    setState(() {
      _categoryId = dish.categoryId;
      _isAvailable = dish.isAvailable;
      _isFeatured = dish.isFeatured ?? false;
      _isPopular = dish.isPopular ?? false;
      _isNew = dish.isNew ?? false;
      _spicyLevel = dish.spicyLevel ?? 0;
      _selectedAllergens.addAll(dish.allergens ?? []);
      _selectedDietTypes.addAll(dish.dietTypes ?? []);
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _costPriceCtrl.dispose();
    _prepTimeCtrl.dispose();
    _caloriesCtrl.dispose();
    _skuCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final body = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'price': double.parse(_priceCtrl.text),
        'is_available': _isAvailable,
        'is_featured': _isFeatured,
        'is_popular': _isPopular,
        'is_new': _isNew,
        'spicy_level': _spicyLevel,
        'preparation_time':
            int.tryParse(_prepTimeCtrl.text) ?? 0,
        'ingredients': [],
        if (_categoryId != null) 'category_id': _categoryId,
        if (_costPriceCtrl.text.isNotEmpty)
          'cost_price': double.tryParse(_costPriceCtrl.text),
        if (_caloriesCtrl.text.isNotEmpty)
          'calories': int.tryParse(_caloriesCtrl.text),
        if (_skuCtrl.text.isNotEmpty) 'sku': _skuCtrl.text.trim(),
        if (_selectedAllergens.isNotEmpty)
          'allergens': _selectedAllergens.toList(),
        if (_selectedDietTypes.isNotEmpty)
          'diet_types': _selectedDietTypes.toList(),
      };
      if (widget.dishId != null) {
        await ref
            .read(dishListProvider.notifier)
            .edit(widget.dishId!, body);
      } else {
        await ref.read(dishListProvider.notifier).create(body);
      }
      if (mounted) context.pop();
    } catch (e) {
      setState(() =>
          _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.dishId != null;
    final categories =
        ref.watch(categoryListProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Dish' : 'New Dish')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Basic info ────────────────────────────────────────
                _Section('Basic Info'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Dish Name *'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                // Category picker
                DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(labelText: 'Category'),
                  hint: const Text('Select category'),
                  items: categories
                      .map((c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _categoryId = v),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _skuCtrl,
                  decoration: const InputDecoration(labelText: 'SKU'),
                ),
                const SizedBox(height: 20),

                // ── Pricing ───────────────────────────────────────────
                _Section('Pricing'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                                decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Price *',
                          prefixText: '\$ ',
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (double.tryParse(v) == null) {
                            return 'Invalid number';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _costPriceCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                                decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Cost Price',
                          prefixText: '\$ ',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Details ───────────────────────────────────────────
                _Section('Details'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _prepTimeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Prep Time (min)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _caloriesCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Calories',
                          suffixText: 'kcal',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Spicy level
                Row(
                  children: [
                    const Text('Spicy Level:',
                        style: TextStyle(color: AppColors.gray600)),
                    const SizedBox(width: 12),
                    ...List.generate(
                      6,
                      (i) => GestureDetector(
                        onTap: () => setState(() => _spicyLevel = i),
                        child: Icon(
                          Icons.local_fire_department,
                          color: i <= _spicyLevel
                              ? AppColors.error
                              : AppColors.gray300,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Flags ─────────────────────────────────────────────
                _Section('Flags'),
                const SizedBox(height: 4),
                _FlagRow(
                  'Available',
                  _isAvailable,
                  (v) => setState(() => _isAvailable = v),
                ),
                _FlagRow(
                  'Featured',
                  _isFeatured,
                  (v) => setState(() => _isFeatured = v),
                ),
                _FlagRow(
                  'Popular',
                  _isPopular,
                  (v) => setState(() => _isPopular = v),
                ),
                _FlagRow(
                  "New item",
                  _isNew,
                  (v) => setState(() => _isNew = v),
                ),
                const SizedBox(height: 20),

                // ── Allergens ─────────────────────────────────────────
                _Section('Allergens'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _allergenOptions
                      .map((a) => FilterChip(
                            label: Text(_capitalize(a)),
                            selected: _selectedAllergens.contains(a),
                            onSelected: (v) => setState(() {
                              if (v) {
                                _selectedAllergens.add(a);
                              } else {
                                _selectedAllergens.remove(a);
                              }
                            }),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 20),

                // ── Dietary ───────────────────────────────────────────
                _Section('Dietary'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _dietOptions
                      .map((d) => FilterChip(
                            label: Text(_capitalize(d)),
                            selected: _selectedDietTypes.contains(d),
                            onSelected: (v) => setState(() {
                              if (v) {
                                _selectedDietTypes.add(d);
                              } else {
                                _selectedDietTypes.remove(d);
                              }
                            }),
                          ))
                      .toList(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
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
                AppButton(
                  label: isEdit ? 'Save Changes' : 'Create Dish',
                  loading: _loading,
                  fullWidth: true,
                  onPressed: _loading ? null : _submit,
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.split('-').map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
}

class _Section extends StatelessWidget {
  final String title;
  const _Section(this.title);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.gray500,
                  letterSpacing: 0.5)),
          const Divider(height: 8),
        ],
      );
}

class _FlagRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _FlagRow(this.label, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) => SwitchListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: Text(label, style: const TextStyle(fontSize: 14)),
        value: value,
        onChanged: onChanged,
      );
}
