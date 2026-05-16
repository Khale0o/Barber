import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/app_settings.dart';
import '../../repositories/settings_repository.dart';
import '../../services/backup_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.onSettingsChanged});

  final VoidCallback onSettingsChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _footerController = TextEditingController();

  AppSettings? _settings;
  late Future<void> _future;
  bool _isSaving = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _future = _loadSettings();
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _footerController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final settings = await context.read<SettingsRepository>().getSettings();
    _settings = settings;
    _shopNameController.text = settings?.shopName ?? '';
    _phoneController.text = settings?.shopPhone ?? '';
    _addressController.text = settings?.shopAddress ?? '';
    _footerController.text = settings?.invoiceFooter ?? '';
  }

  Future<void> _saveSettings() async {
    final settings = _settings;
    if (settings == null || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await context.read<SettingsRepository>().updateSettings(
        settings.copyWith(
          shopName: _shopNameController.text.trim(),
          shopPhone: _phoneController.text.trim(),
          shopAddress: _addressController.text.trim(),
          invoiceFooter: _footerController.text.trim(),
        ),
      );
      widget.onSettingsChanged();
      if (!mounted) return;
      _showSnack('تم حفظ الإعدادات بنجاح');
    } catch (_) {
      if (!mounted) return;
      _showSnack('حدث خطأ أثناء حفظ الإعدادات');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _exportBackup() async {
    final backupService = context.read<BackupService>();
    setState(() => _isBusy = true);
    try {
      final path = await backupService.exportBackup();
      if (!mounted || path == null) return;
      await _showInfo('تم إنشاء النسخة الاحتياطية بنجاح');
    } catch (_) {
      if (!mounted) return;
      _showSnack('حدث خطأ أثناء إنشاء النسخة الاحتياطية');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _restoreBackup() async {
    final backupService = context.read<BackupService>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('هل أنت متأكد؟'),
        content: const Text('سيتم استبدال البيانات الحالية'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('استعادة'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isBusy = true);
    try {
      final restored = await backupService.restoreBackup();
      if (!mounted || !restored) return;
      await _loadSettings();
      widget.onSettingsChanged();
      if (!mounted) return;
      setState(() {});
      await _showInfo('تم استعادة النسخة الاحتياطية بنجاح');
    } catch (_) {
      if (!mounted) return;
      _showSnack('حدث خطأ أثناء استعادة النسخة الاحتياطية');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _showInfo(String message) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تمت العملية'),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('حسنًا'),
          ),
        ],
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: FutureBuilder<void>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الإعدادات', style: AppTextStyles.pageTitle(context)),
                  const SizedBox(height: 20),
                  _SettingsCard(
                    formKey: _formKey,
                    shopNameController: _shopNameController,
                    phoneController: _phoneController,
                    addressController: _addressController,
                    footerController: _footerController,
                    isSaving: _isSaving,
                    onSave: _saveSettings,
                  ),
                  const SizedBox(height: 16),
                  _BackupCard(
                    isBusy: _isBusy,
                    onExport: _exportBackup,
                    onRestore: _restoreBackup,
                  ),
                  const SizedBox(height: 16),
                  const _AppInfoCard(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.formKey,
    required this.shopNameController,
    required this.phoneController,
    required this.addressController,
    required this.footerController,
    required this.isSaving,
    required this.onSave,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController shopNameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final TextEditingController footerController;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('بيانات المحل', style: AppTextStyles.sectionTitle(context)),
              const SizedBox(height: 16),
              TextFormField(
                controller: shopNameController,
                decoration: const InputDecoration(labelText: 'اسم المحل'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'اسم المحل مطلوب'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'رقم الهاتف'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'العنوان'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: footerController,
                decoration: const InputDecoration(
                  labelText: 'نص أسفل الفاتورة',
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: isSaving ? null : onSave,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('حفظ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackupCard extends StatelessWidget {
  const _BackupCard({
    required this.isBusy,
    required this.onExport,
    required this.onRestore,
  });

  final bool isBusy;
  final VoidCallback onExport;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('النسخ الاحتياطي', style: AppTextStyles.sectionTitle(context)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: isBusy ? null : onExport,
                  icon: const Icon(Icons.backup_outlined),
                  label: const Text('إنشاء نسخة احتياطية'),
                ),
                OutlinedButton.icon(
                  onPressed: isBusy ? null : onRestore,
                  icon: const Icon(Icons.restore_outlined),
                  label: const Text('استعادة نسخة احتياطية'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AppInfoCard extends StatelessWidget {
  const _AppInfoCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'معلومات البرنامج',
              style: AppTextStyles.sectionTitle(context),
            ),
            const SizedBox(height: 12),
            _InfoRow('إصدار البرنامج', '1.0.0'),
            _InfoRow('نوع النظام', 'Offline Desktop'),
            _InfoRow('قاعدة البيانات', 'SQLite Local'),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.secondary(context))),
          Text(value, style: AppTextStyles.cardValue(context)),
        ],
      ),
    );
  }
}
