import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common/glass_card.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  final String? initialSection;
  const SettingsScreen({super.key, this.initialSection});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late String _section = widget.initialSection ?? _sections.first;

  static const _sections = [
    'Appearance',
    'Language',
    'AI',
    'Presentation',
    'Accessibility',
    'Cloud',
    'Keyboard Shortcuts',
    'Audio',
    'About',
    'Help',
  ];

  static const _icons = {
    'Appearance': LucideIcons.palette,
    'Language': LucideIcons.languages,
    'AI': LucideIcons.sparkles,
    'Presentation': LucideIcons.presentation,
    'Accessibility': LucideIcons.accessibility,
    'Cloud': LucideIcons.cloud,
    'Keyboard Shortcuts': LucideIcons.keyboard,
    'Audio': LucideIcons.volume2,
    'About': LucideIcons.info,
    'Help': LucideIcons.helpCircle,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Settings', style: AppTextStyles.displayMd(color: context.textPrimaryColor)),
          const SizedBox(height: 4),
          Text('Configure Show to match how you present.', style: AppTextStyles.body()),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 220,
                  child: ListView(
                    children: _sections
                        .map((s) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Material(
                                color: _section == s
                                    ? AppColors.primary.withOpacity(0.10)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                  onTap: () => setState(() => _section = s),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    child: Row(
                                      children: [
                                        Icon(_icons[s], size: 16,
                                            color: _section == s ? AppColors.primary : context.textSecondaryColor),
                                        const SizedBox(width: 10),
                                        Text(s,
                                            style: AppTextStyles.bodyMedium(
                                                color: _section == s ? AppColors.primary : context.textSecondaryColor)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(child: SingleChildScrollView(child: _sectionBody(_section))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionBody(String section) {
    switch (section) {
      case 'Appearance':
        return _AppearanceSection();
      case 'AI':
        return _AiSection();
      default:
        return _GenericSection(title: section);
    }
  }
}

class _SettingsCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.subheading(color: context.textPrimaryColor)),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final String label;
  final String? description;
  final Widget trailing;

  const _SettingsRow({required this.label, this.description, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodyMedium(color: context.textPrimaryColor)),
                if (description != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(description!, style: AppTextStyles.caption()),
                  ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _AppearanceSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(themeModeProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SettingsCard(
          title: 'Theme',
          children: [
            _SettingsRow(
              label: 'Dark Mode',
              description: 'Switch between light and dark workspace themes.',
              trailing: Switch(
                value: dark,
                activeColor: AppColors.primary,
                onChanged: (v) => ref.read(themeModeProvider.notifier).state = v,
              ),
            ),
            const Divider(),
            _SettingsRow(
              label: 'Accent Color',
              description: 'Orange is the default Show accent.',
              trailing: Row(
                children: [
                  _swatch(AppColors.accent, true),
                  const SizedBox(width: 8),
                  _swatch(const Color(0xFF7C3AED), false),
                  const SizedBox(width: 8),
                  _swatch(AppColors.success, false),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SettingsCard(
          title: 'Sidebar',
          children: [
            _SettingsRow(
              label: 'Collapse sidebar by default',
              trailing: Switch(value: false, onChanged: (_) {}, activeColor: AppColors.primary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _swatch(Color color, bool selected) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: selected ? Border.all(color: Colors.black26, width: 2) : null,
      ),
    );
  }
}

class _AiSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SettingsCard(
          title: 'Live Listening',
          children: [
            _SettingsRow(
              label: 'Auto-start AI on presentation open',
              trailing: Switch(value: true, onChanged: (_) {}, activeColor: AppColors.primary),
            ),
            const Divider(),
            _SettingsRow(
              label: 'Confidence threshold',
              description: 'Minimum confidence before auto-switching slides.',
              trailing: SizedBox(
                width: 140,
                child: Slider(value: 0.75, onChanged: (_) {}, activeColor: AppColors.primary),
              ),
            ),
            const Divider(),
            _SettingsRow(
              label: 'Manual confirmation before switching',
              trailing: Switch(value: false, onChanged: (_) {}, activeColor: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SettingsCard(
          title: 'Bible Verse Recognition',
          children: [
            _SettingsRow(
              label: 'Detect spoken scripture references',
              trailing: Switch(value: true, onChanged: (_) {}, activeColor: AppColors.primary),
            ),
          ],
        ),
      ],
    );
  }
}

class _GenericSection extends StatelessWidget {
  final String title;
  const _GenericSection({required this.title});

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      title: title,
      children: [
        _SettingsRow(
          label: '$title preferences',
          description: 'Mock settings for $title — wire up to real config in Phase 2.',
          trailing: Switch(value: true, onChanged: (_) {}, activeColor: AppColors.primary),
        ),
        const Divider(),
        _SettingsRow(
          label: 'Additional option',
          trailing: Switch(value: false, onChanged: (_) {}, activeColor: AppColors.primary),
        ),
      ],
    );
  }
}
