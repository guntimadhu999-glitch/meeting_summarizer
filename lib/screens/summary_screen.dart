import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/meeting.dart';
import '../theme/app_theme.dart';

class SummaryScreen extends StatelessWidget {
  final Meeting meeting;
  const SummaryScreen({super.key, required this.meeting});

  String _buildExportText() {
    final sb = StringBuffer();
    sb.writeln('MEETMIND — MEETING SUMMARY');
    sb.writeln('=' * 40);
    sb.writeln('Title : ${meeting.title}');
    sb.writeln('Date  : ${DateFormat('MMMM d, yyyy').format(meeting.date)}');
    sb.writeln();
    sb.writeln('📋 SUMMARY');
    sb.writeln('-' * 24);
    for (final p in meeting.summary) { sb.writeln('• $p'); }
    sb.writeln();
    sb.writeln('✅ ACTION ITEMS');
    sb.writeln('-' * 24);
    for (int i = 0; i < meeting.actionItems.length; i++) {
      final a = meeting.actionItems[i];
      sb.writeln('${i + 1}. ${a.task}');
      sb.writeln('   Owner    : ${a.owner}');
      sb.writeln('   Deadline : ${a.deadline}');
    }
    sb.writeln();
    sb.writeln('🎯 KEY DECISIONS');
    sb.writeln('-' * 24);
    for (final d in meeting.keyDecisions) { sb.writeln('• $d'); }
    return sb.toString();
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, yyyy').format(meeting.date);

    return Scaffold(
      backgroundColor: kBg,
      body: CustomScrollView(
        slivers: [
          // ── Header ─────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: kBg,
            surfaceTintColor: Colors.transparent,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: kWhite.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back_rounded,
                    color: kWhite, size: 18),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () =>
                    Share.share(_buildExportText(), subject: meeting.title),
                child: Container(
                  margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kWhite.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.ios_share_rounded,
                      color: kWhite, size: 18),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      kPurple.withValues(alpha: 0.8),
                      kCard,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: kPurple.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('AI Summary',
                              style: GoogleFonts.poppins(
                                  color: kViolet,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          meeting.title,
                          style: GoogleFonts.poppins(
                              color: kWhite,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              height: 1.3),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(Icons.access_time_rounded,
                                size: 13, color: kMuted),
                            const SizedBox(width: 4),
                            Text(dateStr,
                                style: GoogleFonts.poppins(
                                    color: kMuted, fontSize: 12)),
                            const SizedBox(width: 12),
                            _HeaderBadge(
                                '${meeting.actionItems.length} actions',
                                kEmerald),
                            const SizedBox(width: 6),
                            _HeaderBadge(
                                '${meeting.summary.length} points',
                                kCyan),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Content ────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 60),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _SectionCard(
                  icon: Icons.article_outlined,
                  title: 'Summary',
                  emoji: '📋',
                  accentColor: kViolet,
                  count: meeting.summary.length,
                  child: meeting.summary.isEmpty
                      ? _EmptyMsg('No summary available')
                      : Column(
                          children: meeting.summary
                              .map((p) => _BulletItem(text: p, color: kViolet))
                              .toList(),
                        ),
                ),
                const SizedBox(height: 12),

                _SectionCard(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'Action Items',
                  emoji: '✅',
                  accentColor: kEmerald,
                  count: meeting.actionItems.length,
                  child: meeting.actionItems.isEmpty
                      ? _EmptyMsg('No action items found')
                      : Column(
                          children: List.generate(
                            meeting.actionItems.length,
                            (i) => _ActionItemCard(
                                index: i + 1,
                                item: meeting.actionItems[i]),
                          ),
                        ),
                ),
                const SizedBox(height: 12),

                _SectionCard(
                  icon: Icons.gavel_rounded,
                  title: 'Key Decisions',
                  emoji: '🎯',
                  accentColor: kCyan,
                  count: meeting.keyDecisions.length,
                  child: meeting.keyDecisions.isEmpty
                      ? _EmptyMsg('No key decisions found')
                      : Column(
                          children: meeting.keyDecisions
                              .map((d) => _BulletItem(text: d, color: kCyan))
                              .toList(),
                        ),
                ),
                const SizedBox(height: 20),

                // Export
                GestureDetector(
                  onTap: () =>
                      Share.share(_buildExportText(), subject: meeting.title),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: kCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.ios_share_rounded,
                            color: kViolet, size: 18),
                        const SizedBox(width: 8),
                        Text('Export as Text',
                            style: GoogleFonts.poppins(
                                color: kViolet,
                                fontWeight: FontWeight.w700,
                                fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderBadge extends StatelessWidget {
  final String text;
  final Color color;
  const _HeaderBadge(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text,
          style: GoogleFonts.poppins(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title, emoji;
  final Color accentColor;
  final int count;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.emoji,
    required this.accentColor,
    required this.count,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(
                      color: accentColor.withValues(alpha: 0.15))),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 16, color: accentColor),
                ),
                const SizedBox(width: 10),
                Text('$emoji $title',
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: kWhite)),
                const Spacer(),
                if (count > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('$count',
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accentColor)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _BulletItem extends StatelessWidget {
  final String text;
  final Color color;
  const _BulletItem({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 7),
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: GoogleFonts.poppins(
                    fontSize: 13, color: kWhite, height: 1.6)),
          ),
        ],
      ),
    );
  }
}

class _ActionItemCard extends StatelessWidget {
  final int index;
  final ActionItem item;
  const _ActionItemCard({required this.index, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kEmerald.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                    color: kEmerald, shape: BoxShape.circle),
                child: Center(
                  child: Text('$index',
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: kWhite,
                          fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(item.task,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: kWhite,
                        height: 1.4)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _Chip(
                  icon: Icons.person_outline_rounded,
                  label: item.owner,
                  bg: kViolet.withValues(alpha: 0.1),
                  fg: kViolet),
              _Chip(
                  icon: Icons.schedule_rounded,
                  label: item.deadline,
                  bg: kCyan.withValues(alpha: 0.1),
                  fg: kCyan),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg, fg;
  const _Chip(
      {required this.icon,
      required this.label,
      required this.bg,
      required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 11, color: fg, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _EmptyMsg extends StatelessWidget {
  final String text;
  const _EmptyMsg(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.poppins(color: kMuted, fontSize: 13));
}
