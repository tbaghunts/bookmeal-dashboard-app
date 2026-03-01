import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../providers/staff_providers.dart';
import '../../data/models/staff_model.dart';

class StaffFormScreen extends ConsumerStatefulWidget {
  final String? staffId;

  const StaffFormScreen({super.key, this.staffId});

  @override
  ConsumerState<StaffFormScreen> createState() =>
      _StaffFormScreenState();
}

class _StaffFormScreenState extends ConsumerState<StaffFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  final _nameCtrl = TextEditingController();
  final _surnameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _startDateCtrl = TextEditingController();

  String _role = 'waiter';
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    if (widget.staffId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _populate());
    } else {
      // Default start date to today
      final now = DateTime.now();
      _startDateCtrl.text =
          '${now.year}-${_pad(now.month)}-${_pad(now.day)}';
    }
  }

  void _populate() {
    final member = ref
        .read(staffListProvider)
        .valueOrNull
        ?.firstWhere((s) => s.id == widget.staffId,
            orElse: () => throw '');
    if (member == null) return;
    _nameCtrl.text = member.name;
    _surnameCtrl.text = member.surname ?? '';
    _phoneCtrl.text = member.phone ?? '';
    _emailCtrl.text = member.email ?? '';
    _startDateCtrl.text = member.startDate;
    setState(() {
      _role = member.role.name;
      _isActive = member.isActive;
    });
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _surnameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _startDateCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_startDateCtrl.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _startDateCtrl.text =
          '${picked.year}-${_pad(picked.month)}-${_pad(picked.day)}';
    }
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
        'role': _role,
        'start_date': _startDateCtrl.text,
        'is_active': _isActive,
        if (_surnameCtrl.text.isNotEmpty)
          'surname': _surnameCtrl.text.trim(),
        if (_phoneCtrl.text.isNotEmpty)
          'phone': _phoneCtrl.text.trim(),
        if (_emailCtrl.text.isNotEmpty)
          'email': _emailCtrl.text.trim(),
      };
      if (widget.staffId != null) {
        await ref
            .read(staffListProvider.notifier)
            .edit(widget.staffId!, body);
      } else {
        await ref.read(staffListProvider.notifier).create(body);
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
    final isEdit = widget.staffId != null;

    return Scaffold(
      appBar:
          AppBar(title: Text(isEdit ? 'Edit Staff Member' : 'Add Staff')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Personal ──────────────────────────────────────────
                _Section('Personal Info'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration:
                            const InputDecoration(labelText: 'First Name *'),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _surnameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration:
                            const InputDecoration(labelText: 'Last Name'),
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
                const SizedBox(height: 20),

                // ── Role & Status ─────────────────────────────────────
                _Section('Role & Status'),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _role,
                  decoration: const InputDecoration(labelText: 'Role *'),
                  items: StaffRole.values
                      .map((r) => DropdownMenuItem(
                            value: r.name,
                            child: Row(
                              children: [
                                Icon(_roleIcon(r),
                                    size: 18,
                                    color: _roleColor(r)),
                                const SizedBox(width: 8),
                                Text(r.label),
                              ],
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _role = v!),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Active'),
                  subtitle: Text(
                    _isActive ? 'Member is currently active' : 'Inactive',
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
                const SizedBox(height: 20),

                // ── Employment ────────────────────────────────────────
                _Section('Employment'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _startDateCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Start Date',
                    prefixIcon: const Icon(Icons.calendar_today_outlined),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.edit_calendar_outlined),
                      onPressed: _pickDate,
                    ),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                  onTap: _pickDate,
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
                  label: isEdit ? 'Save Changes' : 'Add Staff Member',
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

  IconData _roleIcon(StaffRole r) => switch (r) {
        StaffRole.manager => Icons.manage_accounts_outlined,
        StaffRole.chef => Icons.soup_kitchen_outlined,
        StaffRole.waiter => Icons.room_service_outlined,
        StaffRole.cashier => Icons.point_of_sale_outlined,
        StaffRole.cleaner => Icons.cleaning_services_outlined,
      };

  Color _roleColor(StaffRole r) => switch (r) {
        StaffRole.manager => AppColors.blue,
        StaffRole.chef => AppColors.warning,
        StaffRole.waiter => AppColors.success,
        StaffRole.cashier => AppColors.navy,
        StaffRole.cleaner => AppColors.gray500,
      };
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
