import 'package:flutter/material.dart';
import '../../constants/api_config.dart';
import '../../network/api_client.dart';
import 'ui_kit.dart';

/// Bottom sheet Pengaturan Server untuk berpindah cepat antara:
/// Wi-Fi Lokal, Emulator Android (10.0.2.2), atau Domain VPS HTTPS Rilis.
class ServerSettingsSheet {
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ServerSettingsBody(),
    );
  }
}

class _ServerSettingsBody extends StatefulWidget {
  const _ServerSettingsBody();

  @override
  State<_ServerSettingsBody> createState() => _ServerSettingsBodyState();
}

class _ServerSettingsBodyState extends State<_ServerSettingsBody> {
  late final TextEditingController _apiCtrl;
  late final TextEditingController _wearablesCtrl;
  bool _testing = false;
  bool? _isOnline;
  String? _statusText;

  @override
  void initState() {
    super.initState();
    _apiCtrl = TextEditingController(text: ApiConfig.baseUrl);
    _wearablesCtrl = TextEditingController(text: ApiConfig.openWearablesBaseUrl);
  }

  @override
  void dispose() {
    _apiCtrl.dispose();
    _wearablesCtrl.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() {
      _testing = true;
      _statusText = 'Menguji koneksi ke server...';
      _isOnline = null;
    });
    final ok = await apiClient.checkHealth(customBaseUrl: _apiCtrl.text.trim());
    if (!mounted) return;
    setState(() {
      _testing = false;
      _isOnline = ok;
      _statusText = ok
          ? 'Terhubung! Server FedCaretex AI aktif dan merespons.'
          : 'Server belum merespons. Pastikan laptop & HP di Wi-Fi yang sama dan server berjalan.';
    });
  }

  Future<void> _save() async {
    await ApiConfig.saveOverride(
      apiUrl: _apiCtrl.text,
      wearablesUrl: _wearablesCtrl.text,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Alamat server disimpan: ${ApiConfig.baseUrl}')),
    );
  }

  void _applyPreset(String host) {
    setState(() {
      _apiCtrl.text = 'http://$host:8000';
      _wearablesCtrl.text = 'http://$host:8000';
      _isOnline = null;
      _statusText = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, inset + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pengaturan Server',
                          style: AppTypography.sectionTitle()),
                      Text(
                        'Atur alamat Wi-Fi lokal, Emulator, atau domain HTTPS produksi.',
                        style: AppTypography.label(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                AppCircleIconButton(
                  icon: AppIcons.close,
                  size: 36,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Preset cepat
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AppFilterChip(
                  label: 'Cloud HTTPS (HF)',
                  icon: AppIcons.cloudSync,
                  selected: _apiCtrl.text.contains('hf.space'),
                  onTap: () => setState(() {
                    _apiCtrl.text = ApiConfig.defaultCloudUrl;
                    _wearablesCtrl.text = ApiConfig.defaultCloudUrl;
                    _isOnline = null;
                    _statusText = null;
                  }),
                ),
                AppFilterChip(
                  label: 'Wi-Fi (${ApiConfig.defaultWifiHost})',
                  icon: AppIcons.cloudSync,
                  selected: _apiCtrl.text.contains(ApiConfig.defaultWifiHost),
                  onTap: () => _applyPreset(ApiConfig.defaultWifiHost),
                ),
                AppFilterChip(
                  label: 'Emulator (10.0.2.2)',
                  icon: AppIcons.smartphone,
                  selected: _apiCtrl.text.contains(ApiConfig.emulatorHost),
                  onTap: () => _applyPreset(ApiConfig.emulatorHost),
                ),
              ],
            ),
            const SizedBox(height: 14),

            AppTextField(
              controller: _apiCtrl,
              label: 'Server FedCaretex AI',
              hint: 'http://192.168.1.4:8000 atau https://api.domain.com',
              prefixIcon: AppIcons.cloudSync,
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _wearablesCtrl,
              label: 'Server Open Wearables',
              hint: 'http://192.168.1.4:8001',
              prefixIcon: AppIcons.watch,
              keyboardType: TextInputType.url,
            ),

            if (_statusText != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isOnline == true
                      ? AppColors.riskLowBg
                      : (_isOnline == false
                          ? AppColors.dangerBg
                          : AppColors.glassWhite),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  _statusText!,
                  style: AppTypography.label(
                    color: _isOnline == true
                        ? AppColors.riskLow
                        : (_isOnline == false
                            ? AppColors.danger
                            : AppColors.textSecondary),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppSecondaryButton(
                    label: _testing ? 'Menguji...' : 'Tes Koneksi',
                    isLoading: _testing,
                    height: 48,
                    onPressed: _testConnection,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppPrimaryButton(
                    label: 'Simpan',
                    height: 48,
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
