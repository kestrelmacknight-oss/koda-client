// lib/features/settings/voice_video_settings_screen.dart
//
// Voice & Video settings: noise/echo/gain processing toggles, voice
// activity detection (VOX) with a sensitivity threshold, push-to-talk
// key binding, and a link to the live device test screen. Persisted
// via the user's settings blob (settings.voice).

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api.dart';
import '../../core/platform.dart';
import '../../core/theme.dart';
import '../../core/providers.dart';
import '../../core/uploader.dart';
import '../../l10n/generated/app_localizations.dart';
import 'device_test_screen.dart';

class VoiceVideoSettingsScreen extends ConsumerStatefulWidget {
  const VoiceVideoSettingsScreen({super.key});
  @override
  ConsumerState<VoiceVideoSettingsScreen> createState() => _VoiceVideoSettingsScreenState();
}

class _VoiceVideoSettingsScreenState extends ConsumerState<VoiceVideoSettingsScreen> {
  Map<String, dynamic> _fullSettings = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final settings = await KodaApi.instance.getSettings();
    if (!mounted) return;
    _fullSettings = settings;
    final voiceJson = settings['voice'] as Map<String, dynamic>? ?? {};
    ref.read(voiceSettingsProvider.notifier).setAll(VoiceSettings.fromJson(voiceJson));
    setState(() => _loading = false);
  }

  Future<void> _save(VoiceSettings updated) async {
    ref.read(voiceSettingsProvider.notifier).setAll(updated);
    _fullSettings = {..._fullSettings, 'voice': updated.toJson()};
    await KodaApi.instance.putSettings(_fullSettings);
  }

  Future<void> _captureKeybind() async {
    final t = AppLocalizations.of(context);
    final focusNode = FocusNode();
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => KeyboardListener(
        focusNode: focusNode,
        autofocus: true,
        onKeyEvent: (event) {
          if (event is KeyDownEvent) {
            Navigator.pop(ctx, event.logicalKey.keyLabel);
          }
        },
        child: AlertDialog(
          backgroundColor: KodaColors.card,
          title: Text(t.voiceVideoSettingsPushToTalkLabel, style: TextStyle(color: KodaColors.text1)),
          content: Text(t.voiceVideoSettingsPressAnyKeyHint,
              style: TextStyle(color: KodaColors.text2)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t.commonCancel)),
          ],
        ),
      ),
    );
    focusNode.dispose();
    if (result != null) {
      final current = ref.read(voiceSettingsProvider);
      await _save(current.copyWith(pushToTalkKey: result));
    }
  }

  Future<void> _clearKeybind() async {
    final current = ref.read(voiceSettingsProvider);
    await _save(current.copyWith(clearPushToTalkKey: true));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final settings = ref.watch(voiceSettingsProvider);

    return Scaffold(
      backgroundColor: KodaColors.voidBg,
      appBar: AppBar(
        backgroundColor: KodaColors.bg2,
        // Exact match with the Settings nav entry's own title.
        title: Text(t.settingsSectionVoiceVideo,
            style: TextStyle(color: KodaColors.text1, fontSize: 16)),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: KodaColors.koda))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const DeviceTestScreen())),
                  icon: const Icon(Icons.tune, size: 16),
                  label: Text(t.voiceVideoSettingsTestDevicesButton),
                ),
                const SizedBox(height: 20),

                _sectionLabel(t.voiceVideoSettingsSectionVoiceProcessing),
                _toggleTile(
                  title: t.voiceVideoSettingsNoiseSuppressionTitle,
                  subtitle: t.voiceVideoSettingsNoiseSuppressionSubtitle,
                  value: settings.noiseSuppression,
                  onChanged: (v) => _save(settings.copyWith(noiseSuppression: v)),
                ),
                // RNNoise-based real neural noise suppression -- Windows
                // only for now (see package:flutter_webrtc's
                // Helper.setDeepNoiseSuppression, a Koda-specific native
                // patch). Hidden entirely elsewhere, matching how the
                // EQ/boost section below already handles platform-gating
                // in this screen, rather than shown disabled with a
                // tooltip.
                if (isWindows)
                  _toggleTile(
                    title: t.voiceVideoSettingsDeepNoiseSuppressionTitle,
                    subtitle: t.voiceVideoSettingsDeepNoiseSuppressionSubtitle,
                    value: settings.deepNoiseSuppression,
                    onChanged: (v) => _save(settings.copyWith(
                      deepNoiseSuppression: v,
                      // Mutually exclusive with WebRTC's own built-in NS
                      // above -- see VoiceSettings' doc comment.
                      noiseSuppression: v ? false : settings.noiseSuppression,
                    )),
                  ),
                _toggleTile(
                  title: t.voiceVideoSettingsEchoCancellationTitle,
                  subtitle: t.voiceVideoSettingsEchoCancellationSubtitle,
                  value: settings.echoCancellation,
                  onChanged: (v) => _save(settings.copyWith(echoCancellation: v)),
                ),
                _toggleTile(
                  title: t.voiceVideoSettingsAutoGainTitle,
                  subtitle: t.voiceVideoSettingsAutoGainSubtitle,
                  value: settings.autoGainControl,
                  onChanged: (v) => _save(settings.copyWith(autoGainControl: v)),
                ),
                _toggleTile(
                  title: t.voiceVideoSettingsAutoDuckingTitle,
                  subtitle: t.voiceVideoSettingsAutoDuckingSubtitle,
                  value: settings.autoDucking,
                  onChanged: (v) => _save(settings.copyWith(autoDucking: v)),
                ),
                _toggleTile(
                  title: t.voiceVideoSettingsHighPassTitle,
                  subtitle: t.voiceVideoSettingsHighPassSubtitle,
                  value: settings.highPassFilter,
                  onChanged: (v) => _save(settings.copyWith(highPassFilter: v)),
                ),
                _toggleTile(
                  title: t.voiceVideoSettingsTypingNoiseTitle,
                  subtitle: t.voiceVideoSettingsTypingNoiseSubtitle,
                  value: settings.typingNoiseDetection,
                  onChanged: (v) => _save(settings.copyWith(typingNoiseDetection: v)),
                ),
                _toggleTile(
                  title: t.voiceVideoSettingsVoiceIsolationTitle,
                  subtitle: t.voiceVideoSettingsVoiceIsolationSubtitle,
                  value: settings.voiceIsolation,
                  onChanged: (v) => _save(settings.copyWith(voiceIsolation: v)),
                ),

                // Real frequency-band EQ and preamp boost, applied to your
                // mic before it's published -- not just a local monitoring
                // effect. Windows only for now (see package:flutter_webrtc's
                // Helper.setMicEqGains/setMicBoost, Koda-specific native
                // patches) -- hidden elsewhere rather than shown non-functional.
                if (isWindows) ...[
                  const SizedBox(height: 24),
                  _sectionLabel(t.voiceVideoSettingsSectionMicBoost),
                  _toggleTile(
                    title: t.voiceVideoSettingsEnableBoostTitle,
                    subtitle: t.voiceVideoSettingsEnableBoostSubtitle,
                    value: settings.micBoostEnabled,
                    onChanged: (v) => _save(settings.copyWith(micBoostEnabled: v)),
                  ),
                  if (settings.micBoostEnabled)
                    _eqBandSlider(
                      label: t.voiceVideoSettingsBandBoost,
                      value: settings.micBoostGain,
                      min: 0.0,
                      max: 20.0,
                      onChanged: (v) => ref.read(voiceSettingsProvider.notifier)
                          .update((s) => s.copyWith(micBoostGain: v)),
                      onChangeEnd: (v) => _save(settings.copyWith(micBoostGain: v)),
                    ),

                  const SizedBox(height: 24),
                  _sectionLabel(t.voiceVideoSettingsSectionMicEq),
                  _toggleTile(
                    title: t.voiceVideoSettingsEnableEqTitle,
                    subtitle: t.voiceVideoSettingsEnableEqSubtitle,
                    value: settings.eqEnabled,
                    onChanged: (v) => _save(settings.copyWith(eqEnabled: v)),
                  ),
                  if (settings.eqEnabled) ...[
                    _eqBandSlider(
                      label: t.voiceVideoSettingsBandBass,
                      value: settings.eqBassGain,
                      onChanged: (v) => ref.read(voiceSettingsProvider.notifier)
                          .update((s) => s.copyWith(eqBassGain: v)),
                      onChangeEnd: (v) => _save(settings.copyWith(eqBassGain: v)),
                    ),
                    _eqBandSlider(
                      label: t.voiceVideoSettingsBandMid,
                      value: settings.eqMidGain,
                      onChanged: (v) => ref.read(voiceSettingsProvider.notifier)
                          .update((s) => s.copyWith(eqMidGain: v)),
                      onChangeEnd: (v) => _save(settings.copyWith(eqMidGain: v)),
                    ),
                    _eqBandSlider(
                      label: t.voiceVideoSettingsBandTreble,
                      value: settings.eqTrebleGain,
                      onChanged: (v) => ref.read(voiceSettingsProvider.notifier)
                          .update((s) => s.copyWith(eqTrebleGain: v)),
                      onChangeEnd: (v) => _save(settings.copyWith(eqTrebleGain: v)),
                    ),
                  ],
                ],

                const SizedBox(height: 24),
                _sectionLabel(t.voiceVideoSettingsSectionVad),
                _toggleTile(
                  title: t.voiceVideoSettingsEnableVoxTitle,
                  subtitle: t.voiceVideoSettingsEnableVoxSubtitle,
                  value: settings.vadEnabled,
                  onChanged: (v) => _save(settings.copyWith(vadEnabled: v)),
                ),
                if (settings.vadEnabled)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.voiceVideoSettingsSensitivityLabel,
                          style: TextStyle(color: KodaColors.text2, fontSize: 12)),
                      Slider(
                        value: settings.vadThreshold,
                        min: 0.0,
                        max: 1.0,
                        activeColor: KodaColors.koda,
                        inactiveColor: KodaColors.border,
                        onChanged: (v) => ref.read(voiceSettingsProvider.notifier)
                            .update((s) => s.copyWith(vadThreshold: v)),
                        onChangeEnd: (v) => _save(settings.copyWith(vadThreshold: v)),
                      ),
                      Text(
                        t.voiceVideoSettingsVadHint,
                        style: TextStyle(color: KodaColors.text3, fontSize: 11),
                      ),
                    ]),
                  ),

                const SizedBox(height: 24),
                _sectionLabel(t.voiceVideoSettingsPushToTalkLabel),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: KodaColors.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: KodaColors.border),
                  ),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.voiceVideoSettingsBoundKeyLabel,
                            style: TextStyle(color: KodaColors.text1, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(
                          settings.pushToTalkKey ?? t.voiceVideoSettingsKeyNotSet,
                          style: TextStyle(color: KodaColors.text3, fontSize: 12),
                        ),
                      ]),
                    ),
                    if (settings.pushToTalkKey != null)
                      TextButton(
                        onPressed: _clearKeybind,
                        child: Text(t.voiceVideoSettingsClearButton, style: TextStyle(color: KodaColors.accent)),
                      ),
                    TextButton(
                      onPressed: _captureKeybind,
                      child: Text(settings.pushToTalkKey == null ? t.voiceVideoSettingsSetKeyButton : t.voiceVideoSettingsChangeButton),
                    ),
                  ]),
                ),
                const SizedBox(height: 8),
                Text(
                  t.voiceVideoSettingsPushToTalkExplanation,
                  style: TextStyle(color: KodaColors.text3, fontSize: 11),
                ),
                const SizedBox(height: 24),
                _sectionLabel(t.voiceVideoSettingsSectionVarm),
                Text(
                  t.voiceVideoSettingsVarmDescription,
                  style: TextStyle(color: KodaColors.text3, fontSize: 11),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _varmImageTile(
                    label: t.voiceVideoSettingsVarmSilentLabel, url: settings.varmSilentUrl,
                    onPick: () => _pickVarmImage('silent'),
                    onClear: () => _save(settings.copyWith(varmSilentUrl: '')),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: _varmImageTile(
                    label: t.voiceVideoSettingsVarmTalkingLabel, url: settings.varmTalkingUrl,
                    onPick: () => _pickVarmImage('talking'),
                    onClear: () => _save(settings.copyWith(varmTalkingUrl: '')),
                  )),
                ]),
                if (settings.varmEnabled) ...[
                  const SizedBox(height: 10),
                  Text(t.voiceVideoSettingsSpeakingThresholdLabel,
                      style: TextStyle(color: KodaColors.text2, fontSize: 12)),
                  Slider(
                    value: settings.varmThreshold,
                    min: 0.01, max: 0.5,
                    activeColor: KodaColors.koda,
                    inactiveColor: KodaColors.border,
                    onChanged: (v) => ref.read(voiceSettingsProvider.notifier)
                        .update((s) => s.copyWith(varmThreshold: v)),
                    onChangeEnd: (v) => _save(settings.copyWith(varmThreshold: v)),
                  ),
                  Text(t.voiceVideoSettingsVarmThresholdHint,
                      style: TextStyle(color: KodaColors.text3, fontSize: 11)),
                  OutlinedButton.icon(
                    onPressed: () => _save(settings.copyWith(clearVarm: true)),
                    icon: Icon(Icons.delete_outline, size: 14, color: KodaColors.accent),
                    label: Text(t.voiceVideoSettingsRemoveVarmButton, style: TextStyle(color: KodaColors.accent)),
                  ),
                ],
              ],
            ),
    );
  }

  Future<void> _pickVarmImage(String slot) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'gif', 'webp'],
      withData: true,
    );
    if (result == null || result.files.single.bytes == null) return;
    final bytes = result.files.single.bytes!;
    final ext = result.files.single.name.split('.').last.toLowerCase();
    final contentType = ext == 'png' ? 'image/png'
        : ext == 'gif' ? 'image/gif'
        : ext == 'webp' ? 'image/webp'
        : 'image/jpeg';
    try {
      final uploaded = await KodaUploader.instance.upload(
        bytes: bytes,
        uploadType: 'avatar',
        contentType: contentType,
      );
      final current = ref.read(voiceSettingsProvider);
      final updated = slot == 'silent'
          ? current.copyWith(varmSilentUrl: uploaded.cdnUrl)
          : current.copyWith(varmTalkingUrl: uploaded.cdnUrl);
      await _save(updated);
    } on UploadException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message)));
      }
    }
  }

  Widget _varmImageTile({
    required String label,
    required String? url,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: KodaColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: KodaColors.border),
      ),
      child: url != null && url.isNotEmpty
          ? Stack(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(url,
                    width: double.infinity, height: 120, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                        child: Icon(Icons.broken_image_outlined, color: KodaColors.text3))),
              ),
              Positioned(top: 4, right: 4,
                child: GestureDetector(
                  onTap: onClear,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: KodaColors.accent.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(4)),
                    child: const Icon(Icons.close, size: 12, color: Colors.white),
                  ),
                ),
              ),
              Positioned(bottom: 4, left: 0, right: 0,
                child: Center(child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.black54,
                      borderRadius: BorderRadius.circular(99)),
                  child: Text(label,
                      style: const TextStyle(color: Colors.white, fontSize: 10)),
                )),
              ),
            ])
          : InkWell(
              onTap: onPick,
              borderRadius: BorderRadius.circular(10),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.add_photo_alternate_outlined,
                    color: KodaColors.text3, size: 28),
                const SizedBox(height: 6),
                Text(label, style: TextStyle(color: KodaColors.text3, fontSize: 12)),
              ]),
            ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text.toUpperCase(),
            style: TextStyle(
                color: KodaColors.text3, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
      );

  Widget _toggleTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: KodaColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: KodaColors.border),
        ),
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title, style: TextStyle(color: KodaColors.text1, fontSize: 13)),
          subtitle: Text(subtitle, style: TextStyle(color: KodaColors.text3, fontSize: 11)),
          value: value,
          activeThumbColor: KodaColors.koda,
          onChanged: onChanged,
        ),
      );

  Widget _eqBandSlider({
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
    required ValueChanged<double> onChangeEnd,
    double min = -12.0,
    double max = 12.0,
  }) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(label, style: TextStyle(color: KodaColors.text2, fontSize: 12)),
            const Spacer(),
            Text('${value >= 0 ? '+' : ''}${value.toStringAsFixed(1)} dB',
                style: TextStyle(color: KodaColors.text3, fontSize: 11)),
          ]),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) * 4).round(),
            activeColor: KodaColors.koda,
            inactiveColor: KodaColors.border,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ]),
      );
}
