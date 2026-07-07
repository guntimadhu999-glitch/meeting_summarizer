import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/meeting.dart';
import '../services/hive_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_routes.dart';
import 'new_meeting_screen.dart';
import 'settings_screen.dart';
import 'summary_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Meeting> _all = [];
  List<Meeting> _filtered = [];
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _load() {
    final m = HiveService.getAllMeetings();
    if (mounted) {
      setState(() {
        _all = m;
        _filtered = m;
      });
    }
  }

  void _onSearch() {
    final q = _searchCtrl.text.toLowerCase().trim();
    setState(() {
      _filtered = q.isEmpty
          ? _all
          : _all.where((m) =>
              m.title.toLowerCase().contains(q) ||
              m.transcript.toLowerCase().contains(q) ||
              m.summary.any((s) => s.toLowerCase().contains(q)) ||
              m.actionItems.any((a) => a.task.toLowerCase().contains(q))).toList();
    });
  }

  Future<void> _nav(Widget page) async {
    await Navigator.push(context, SlideRoute(page: page));
    _load();
  }

  Future<void> _delete(Meeting m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Meeting',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: kWhite)),
        content: Text('Delete "${m.title}"? This cannot be undone.',
            style: GoogleFonts.poppins(color: kMuted, fontSize: 14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancel', style: GoogleFonts.poppins(color: kMuted))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Delete',
                  style: GoogleFonts.poppins(color: kRed, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (ok == true) {
      await HiveService.deleteMeeting(m.id);
      _load();
    }
  }

  int get _totalActions => _all.fold(0, (s, m) => s + m.actionItems.length);
  int get _totalDecisions => _all.fold(0, (s, m) => s + m.keyDecisions.length);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MeetMind',
                          style: GoogleFonts.poppins(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: kWhite,
                              letterSpacing: -0.5)),
                      Text('AI Meeting Intelligence',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: kMuted)),
                    ],
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _nav(const SettingsScreen()),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: kCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kBorder),
                      ),
                      child: const Icon(Icons.settings_outlined,
                          color: kMuted, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            // ── Stats (only when meetings exist) ───────────
            if (_all.isNotEmpty) ...[
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _StatTile(value: '${_all.length}', label: 'Meetings',
                        icon: Icons.video_camera_front_outlined, color: kViolet),
                    const SizedBox(width: 10),
                    _StatTile(value: '$_totalActions', label: 'Actions',
                        icon: Icons.task_alt_outlined, color: kEmerald),
                    const SizedBox(width: 10),
                    _StatTile(value: '$_totalDecisions', label: 'Decisions',
                        icon: Icons.gavel_outlined, color: kCyan),
                  ],
                ),
              ),
            ],

            // ── Search ─────────────────────────────────────
            if (_all.isNotEmpty) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: kCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: kBorder),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    style: GoogleFonts.poppins(color: kWhite, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search meetings, actions, topics...',
                      hintStyle: GoogleFonts.poppins(color: kMuted, fontSize: 13),
                      prefixIcon: const Icon(Icons.search_rounded,
                          color: kViolet, size: 20),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, color: kMuted, size: 16),
                              onPressed: _searchCtrl.clear)
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 14),
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // ── List ───────────────────────────────────────
            Expanded(
              child: _all.isEmpty
                  ? _EmptyState(onAdd: () => _nav(const NewMeetingScreen()))
                  : _filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off_rounded,
                                  color: kMuted, size: 48),
                              const SizedBox(height: 12),
                              Text('No results',
                                  style: GoogleFonts.poppins(
                                      color: kWhite,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600)),
                              Text('Try different keywords',
                                  style: GoogleFonts.poppins(
                                      color: kMuted, fontSize: 13)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                          itemCount: _filtered.length,
                          itemBuilder: (ctx, i) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _MeetingCard(
                              meeting: _filtered[i],
                              index: i,
                              onTap: () => _nav(SummaryScreen(meeting: _filtered[i])),
                              onEdit: () => _nav(NewMeetingScreen(existingMeeting: _filtered[i])),
                              onDelete: () => _delete(_filtered[i]),
                            ),
                          ),
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [kPurple, Color(0xFF9F67FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: kPurple.withValues(alpha: 0.45),
              blurRadius: 20,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () => _nav(const NewMeetingScreen()),
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(Icons.add_rounded, color: kWhite, size: 22),
          label: Text('New Meeting',
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700, color: kWhite, fontSize: 14)),
        ),
      ),
    );
  }
}

// ─────────────────────── Stat Tile ─────────────────────────────
class _StatTile extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  const _StatTile(
      {required this.value,
      required this.label,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 8),
            Text(value,
                style: GoogleFonts.poppins(
                    color: kWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1)),
            const SizedBox(height: 2),
            Text(label,
                style: GoogleFonts.poppins(
                    color: kMuted, fontSize: 11, height: 1.2)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────── Empty State ───────────────────────────
class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  kPurple.withValues(alpha: 0.3),
                  kCyan.withValues(alpha: 0.15)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                  color: kPurple.withValues(alpha: 0.4), width: 1.5),
            ),
            child: const Icon(Icons.mic_none_rounded,
                size: 44, color: kViolet),
          ),
          const SizedBox(height: 24),
          Text('No meetings yet',
              style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: kWhite)),
          const SizedBox(height: 8),
          Text(
            'Paste your meeting transcript and let\nAI generate summaries, action items\nand key decisions instantly.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: 13, color: kMuted, height: 1.7),
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [kPurple, Color(0xFF9F67FF)]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                      color: kPurple.withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 6)),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded, color: kWhite, size: 20),
                  const SizedBox(width: 8),
                  Text('Add First Meeting',
                      style: GoogleFonts.poppins(
                          color: kWhite,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 36),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: const [
              _Pill('📋 AI Summary', kViolet),
              _Pill('✅ Action Items', kEmerald),
              _Pill('🎯 Key Decisions', kCyan),
              _Pill('🔍 Smart Search', kAmber),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  const _Pill(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(text,
          style: GoogleFonts.poppins(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

// ─────────────────────── Meeting Card ──────────────────────────
class _MeetingCard extends StatelessWidget {
  final Meeting meeting;
  final int index;
  final VoidCallback onTap, onEdit, onDelete;
  const _MeetingCard(
      {required this.meeting,
      required this.index,
      required this.onTap,
      required this.onEdit,
      required this.onDelete});

  Color get _accentColor {
    final colors = [kViolet, kCyan, kEmerald, kAmber];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, yyyy').format(meeting.date);
    final actionCount = meeting.actionItems.length;
    final decisionCount = meeting.keyDecisions.length;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Coloured top accent bar
            Container(
              height: 3,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [_accentColor, _accentColor.withValues(alpha: 0.3)]),
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          meeting.title,
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: kWhite,
                              height: 1.3),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Action buttons
                      _IconBtn(
                          icon: Icons.edit_outlined,
                          color: kViolet,
                          onTap: onEdit),
                      const SizedBox(width: 2),
                      _IconBtn(
                          icon: Icons.delete_outline,
                          color: kRed,
                          onTap: onDelete),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Date
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded,
                          size: 12, color: kMuted.withValues(alpha: 0.7)),
                      const SizedBox(width: 4),
                      Text(dateStr,
                          style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: kMuted)),
                    ],
                  ),
                  // Summary preview
                  if (meeting.summary.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: kBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        meeting.summary.first,
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: kMuted,
                            height: 1.5),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  // Bottom badges
                  Row(
                    children: [
                      if (actionCount > 0)
                        _Badge(
                            icon: Icons.task_alt_outlined,
                            label: '$actionCount action${actionCount == 1 ? '' : 's'}',
                            color: kEmerald),
                      if (actionCount > 0 && decisionCount > 0)
                        const SizedBox(width: 6),
                      if (decisionCount > 0)
                        _Badge(
                            icon: Icons.gavel_outlined,
                            label: '$decisionCount decision${decisionCount == 1 ? '' : 's'}',
                            color: kCyan),
                      const Spacer(),
                      Text('View →',
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: _accentColor,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _IconBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Badge(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 10, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
