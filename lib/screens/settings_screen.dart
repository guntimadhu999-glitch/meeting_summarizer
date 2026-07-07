import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart';
import '../services/hive_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _dark;

  @override
  void initState() {
    super.initState();
    _dark = HiveService.getDarkMode();
  }

  void _toggleDark(bool val) {
    setState(() => _dark = val);
    MeetingSummarizerApp.of(context)?.setDarkMode(val);
  }

  Future<void> _clearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Clear All Data',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: kWhite)),
        content: Text(
            'This permanently deletes ALL saved meetings and cannot be undone.',
            style: GoogleFonts.poppins(color: kMuted, fontSize: 14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child:
                  Text('Cancel', style: GoogleFonts.poppins(color: kMuted))),
          TextButton(
              onPressed: () => Navigator.pop(d, true),
              child: Text('Delete All',
                  style: GoogleFonts.poppins(
                      color: kRed, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (ok == true) {
      await HiveService.clearAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('All meetings deleted',
                  style: GoogleFonts.poppins(color: kWhite))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        title: Text('Settings',
            style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.w700, color: kWhite)),
        centerTitle: true,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kBorder),
            ),
            child: const Icon(Icons.arrow_back_rounded,
                color: kWhite, size: 18),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── App banner ────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  kPurple.withValues(alpha: 0.4),
                  kCyan.withValues(alpha: 0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: kPurple.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: kPurple.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.mic_rounded,
                      color: kViolet, size: 26),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MeetMind',
                        style: GoogleFonts.poppins(
                            color: kWhite,
                            fontWeight: FontWeight.w800,
                            fontSize: 18)),
                    Text('AI Meeting Intelligence',
                        style: GoogleFonts.poppins(
                            color: kMuted, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // ── Appearance ─────────────────────────────────────
          _SectionLabel('Appearance'),
          const SizedBox(height: 8),
          _SettingsTile(
            child: SwitchListTile(
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: kViolet.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _dark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  color: kViolet,
                  size: 20,
                ),
              ),
              title: Text('Dark Mode',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600, color: kWhite)),
              subtitle: Text(
                  _dark ? 'Dark theme active' : 'Light theme active',
                  style: GoogleFonts.poppins(fontSize: 12, color: kMuted)),
              value: _dark,
              onChanged: _toggleDark,
            ),
          ),
          const SizedBox(height: 24),

          // ── About ──────────────────────────────────────────
          _SectionLabel('About'),
          const SizedBox(height: 8),
          _SettingsTile(
            child: Column(
              children: [
                _InfoRow(
                    icon: Icons.tag_rounded,
                    label: 'Version',
                    value: '1.0.0'),
                Divider(height: 1, color: kBorder),
                _InfoRow(
                    icon: Icons.smart_toy_outlined,
                    label: 'AI Model',
                    value: 'Gemini 2.5 Flash'),
                Divider(height: 1, color: kBorder),
                _InfoRow(
                    icon: Icons.storage_rounded,
                    label: 'Storage',
                    value: 'Local (Hive)'),
                Divider(height: 1, color: kBorder),
                _InfoRow(
                    icon: Icons.search_rounded,
                    label: 'Search',
                    value: 'Full-text'),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Data ───────────────────────────────────────────
          _SectionLabel('Data'),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _clearAll,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kRed.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kRed.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: kRed.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.delete_forever_rounded,
                        color: kRed, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Clear All Meetings',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600, color: kRed)),
                      Text('Permanently delete all saved data',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: kMuted)),
                    ],
                  ),
                  const Spacer(),
                  Icon(Icons.chevron_right_rounded,
                      color: kRed.withValues(alpha: 0.5)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 48),

          Center(
            child: Text('Made with Flutter & Gemini AI',
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: kMuted.withValues(alpha: 0.5))),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(
          text.toUpperCase(),
          style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
              color: kViolet),
        ),
      );
}

class _SettingsTile extends StatelessWidget {
  final Widget child;
  const _SettingsTile({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kBorder),
        ),
        child: child,
      );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: kViolet.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: kViolet, size: 16),
        ),
        title: Text(label,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600, color: kWhite, fontSize: 13)),
        trailing: Text(value,
            style: GoogleFonts.poppins(
                fontSize: 12,
                color: kMuted,
                fontWeight: FontWeight.w500)),
      );
}
