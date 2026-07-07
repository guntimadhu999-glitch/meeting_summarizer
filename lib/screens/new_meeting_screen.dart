import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/meeting.dart';
import '../services/gemini_service.dart';
import '../services/hive_service.dart';
import '../theme/app_theme.dart';
import 'summary_screen.dart';
import '../widgets/app_routes.dart';

class NewMeetingScreen extends StatefulWidget {
  final Meeting? existingMeeting;
  const NewMeetingScreen({super.key, this.existingMeeting});

  @override
  State<NewMeetingScreen> createState() => _NewMeetingScreenState();
}

class _NewMeetingScreenState extends State<NewMeetingScreen> {
  final _titleCtrl = TextEditingController();
  final _transcriptCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  bool _loading = false;
  String? _error;

  bool get _isEditing => widget.existingMeeting != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleCtrl.text = widget.existingMeeting!.title;
      _transcriptCtrl.text = widget.existingMeeting!.transcript;
      _date = widget.existingMeeting!.date;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _transcriptCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: kPurple,
            onPrimary: kWhite,
            surface: kCard,
            onSurface: kWhite,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _analyze() async {
    final transcript = _transcriptCtrl.text.trim();
    if (transcript.length < 20) {
      setState(() =>
          _error = 'Please enter at least 20 characters of transcript.');
      return;
    }

    String title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      title = 'Meeting — ${DateFormat('MMMM d, yyyy').format(_date)}';
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await GeminiService.analyzeMeeting(transcript);

      final meeting = Meeting(
        id: _isEditing
            ? widget.existingMeeting!.id
            : DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        transcript: transcript,
        date: _date,
        summary: List<String>.from(result['summary'] as List),
        actionItems: List<ActionItem>.from(result['actionItems'] as List),
        keyDecisions: List<String>.from(result['keyDecisions'] as List),
        createdAt: _isEditing
            ? widget.existingMeeting!.createdAt
            : DateTime.now(),
      );

      await HiveService.saveMeeting(meeting);
      if (!mounted) return;
      Navigator.pushReplacement(
          context, SlideRoute(page: SummaryScreen(meeting: meeting)));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_loading,
      child: Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          backgroundColor: kBg,
          leading: GestureDetector(
            onTap: _loading ? null : () => Navigator.pop(context),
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
          title: Text(
            _isEditing ? 'Edit Meeting' : 'New Meeting',
            style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.w700, color: kWhite),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Heading ────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      kPurple.withValues(alpha: 0.15),
                      kCyan.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: kPurple.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: kPurple.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded,
                          color: kViolet, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AI Analysis',
                            style: GoogleFonts.poppins(
                                color: kWhite,
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                        Text('Powered by Gemini 2.5 Flash',
                            style: GoogleFonts.poppins(
                                color: kMuted, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Title ──────────────────────────────────────
              _Label('Meeting Title'),
              const SizedBox(height: 8),
              TextField(
                controller: _titleCtrl,
                style: GoogleFonts.poppins(color: kWhite, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Meeting — ${DateFormat('MMMM d, yyyy').format(_date)}',
                  prefixIcon: const Icon(Icons.drive_file_rename_outline_rounded),
                ),
                enabled: !_loading,
              ),
              const SizedBox(height: 16),

              // ── Date ───────────────────────────────────────
              _Label('Date'),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _loading ? null : _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: kCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_month_rounded,
                          color: kViolet, size: 18),
                      const SizedBox(width: 12),
                      Text(DateFormat('MMMM d, yyyy').format(_date),
                          style: GoogleFonts.poppins(
                              color: kWhite, fontSize: 14)),
                      const Spacer(),
                      const Icon(Icons.chevron_right_rounded,
                          color: kMuted, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Transcript ─────────────────────────────────
              _Label('Meeting Transcript'),
              const SizedBox(height: 8),
              TextField(
                controller: _transcriptCtrl,
                style: GoogleFonts.poppins(
                    color: kWhite, fontSize: 14, height: 1.6),
                maxLines: 12,
                decoration: const InputDecoration(
                  hintText:
                      'Paste your meeting notes or transcript here...',
                  alignLabelWithHint: true,
                ),
                enabled: !_loading,
              ),
              const SizedBox(height: 6),
              Text('Minimum 20 characters required.',
                  style:
                      GoogleFonts.poppins(fontSize: 11, color: kMuted)),

              // ── Error ──────────────────────────────────────
              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: kRed.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: kRed.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline_rounded,
                          color: kRed, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_error!,
                            style: GoogleFonts.poppins(
                                color: kRed, fontSize: 13, height: 1.4)),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 28),

              // ── Analyze Button ─────────────────────────────
              _AnalyzeButton(loading: _loading, onTap: _loading ? null : _analyze),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: kMuted,
            letterSpacing: 0.5),
      );
}

class _AnalyzeButton extends StatefulWidget {
  final bool loading;
  final VoidCallback? onTap;
  const _AnalyzeButton({required this.loading, required this.onTap});

  @override
  State<_AnalyzeButton> createState() => _AnalyzeButtonState();
}

class _AnalyzeButtonState extends State<_AnalyzeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat();
    _shimmer = Tween<double>(begin: -2.0, end: 3.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _shimmer,
        builder: (context, child) {
          return Container(
            height: 54,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                begin: Alignment(_shimmer.value - 0.5, 0),
                end: Alignment(_shimmer.value + 0.5, 0),
                colors: widget.loading
                    ? [
                        kPurple.withValues(alpha: 0.7),
                        kViolet,
                        kCyan.withValues(alpha: 0.7),
                      ]
                    : [kPurple, kViolet, kPurple],
                stops: const [0.0, 0.5, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                    color: kPurple.withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: Center(
              child: widget.loading
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  kWhite)),
                        ),
                        const SizedBox(width: 12),
                        Text('Analyzing with AI...',
                            style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: kWhite)),
                      ],
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome_rounded,
                            color: kWhite, size: 18),
                        const SizedBox(width: 8),
                        Text('Analyze with AI',
                            style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: kWhite)),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}
