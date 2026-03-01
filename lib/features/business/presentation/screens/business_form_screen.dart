import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../providers/business_providers.dart';

class BusinessFormScreen extends ConsumerStatefulWidget {
  /// `null` = create mode, non-null = edit mode.
  final String? businessId;

  const BusinessFormScreen({super.key, this.businessId});

  @override
  ConsumerState<BusinessFormScreen> createState() =>
      _BusinessFormScreenState();
}

class _BusinessFormScreenState extends ConsumerState<BusinessFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  // Controllers
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _shortDescCtrl = TextEditingController();

  String _type = 'restaurant';
  String _currency = 'USD';
  String _priceRange = '\$';

  static const _types = [
    'restaurant', 'cafe', 'bar', 'bakery',
    'food-truck', 'catering', 'cloud-kitchen',
  ];
  static const _currencies = ['USD', 'EUR', 'GBP', 'AMD', 'RUB'];
  static const _priceRanges = ['\$', '\$\$', '\$\$\$', '\$\$\$\$'];

  @override
  void initState() {
    super.initState();
    if (widget.businessId != null) {
      _populate();
    }
  }

  void _populate() {
    final business = ref
        .read(businessListProvider)
        .valueOrNull
        ?.firstWhere((b) => b.id == widget.businessId,
            orElse: () => throw Exception('Not found'));
    if (business == null) return;
    _nameCtrl.text = business.name;
    _cityCtrl.text = business.city ?? '';
    _countryCtrl.text = business.country ?? '';
    _phoneCtrl.text = business.phone ?? '';
    _emailCtrl.text = business.email ?? '';
    _websiteCtrl.text = business.websiteUrl ?? '';
    _shortDescCtrl.text = business.shortDescription ?? '';
    setState(() {
      _type = business.type;
      _currency = business.currency;
      _priceRange = business.priceRange ?? '\$';
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _countryCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _websiteCtrl.dispose();
    _shortDescCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final body = {
        'name': _nameCtrl.text.trim(),
        'type': _type,
        'currency': _currency,
        'price_range': _priceRange,
        if (_cityCtrl.text.isNotEmpty) 'city': _cityCtrl.text.trim(),
        if (_countryCtrl.text.isNotEmpty)
          'country': _countryCtrl.text.trim(),
        if (_phoneCtrl.text.isNotEmpty) 'phone': _phoneCtrl.text.trim(),
        if (_emailCtrl.text.isNotEmpty) 'email': _emailCtrl.text.trim(),
        if (_websiteCtrl.text.isNotEmpty)
          'website_url': _websiteCtrl.text.trim(),
        if (_shortDescCtrl.text.isNotEmpty)
          'short_description': _shortDescCtrl.text.trim(),
      };
      if (widget.businessId != null) {
        await ref
            .read(businessListProvider.notifier)
            .edit(widget.businessId!, body);
      } else {
        await ref.read(businessListProvider.notifier).create(body);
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
    final isEdit = widget.businessId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Business' : 'New Business'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── General ──────────────────────────────────────────
                _SectionHeader('General'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Business Name *'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: _types
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(_capitalize(t)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _shortDescCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Short Description'),
                ),
                const SizedBox(height: 20),

                // ── Location & Contact ────────────────────────────────
                _SectionHeader('Location & Contact'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cityCtrl,
                        decoration:
                            const InputDecoration(labelText: 'City'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _countryCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Country'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _websiteCtrl,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Website URL',
                    prefixIcon: Icon(Icons.language_outlined),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Settings ──────────────────────────────────────────
                _SectionHeader('Settings'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _currency,
                        decoration:
                            const InputDecoration(labelText: 'Currency'),
                        items: _currencies
                            .map((c) => DropdownMenuItem(
                                value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setState(() => _currency = v!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _priceRange,
                        decoration:
                            const InputDecoration(labelText: 'Price Range'),
                        items: _priceRanges
                            .map((p) => DropdownMenuItem(
                                value: p, child: Text(p)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _priceRange = v!),
                      ),
                    ),
                  ],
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
                  label: isEdit ? 'Save Changes' : 'Create Business',
                  loading: _loading,
                  fullWidth: true,
                  onPressed: _loading ? null : _submit,
                ),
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

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Column(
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
}
