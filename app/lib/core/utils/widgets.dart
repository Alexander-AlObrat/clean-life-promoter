// lib/core/utils/widgets.dart
// Small shared widgets (lightweight: no animations, no heavy images).
import 'dart:io';
import 'package:flutter/material.dart';
import '../logic/rules.dart';
import '../theme/app_theme.dart';

void showOk(BuildContext context, String msg) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppTheme.primary));

void showErr(BuildContext context, Object e) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(
    content: Text(e.toString().replaceFirst('Exception: ', '')),
    backgroundColor: AppTheme.alertRed,
  ));

Future<bool> confirm(BuildContext context, String title, String body, {String ok = 'تأكيد', bool danger = false}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      content: Text(body, style: const TextStyle(fontSize: 13)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
        ElevatedButton(
          style: danger ? ElevatedButton.styleFrom(backgroundColor: AppTheme.alertRed) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(ok),
        ),
      ],
    ),
  );
  return r == true;
}

/// ⏳ pending / ✓ synced / ✕ rejected badge (SPEC §4).
class SyncBadge extends StatelessWidget {
  const SyncBadge(this.state, {super.key});
  final String state;
  @override
  Widget build(BuildContext context) {
    final (icon, color, tip) = switch (state) {
      'synced' => (Icons.cloud_done_outlined, AppTheme.primary, 'تمت المزامنة'),
      'rejected' => (Icons.error_outline, AppTheme.alertRed, 'رفضه الخادم'),
      _ => (Icons.schedule, AppTheme.warnYellow, 'بانتظار المزامنة'),
    };
    return Tooltip(message: tip, child: Icon(icon, size: 16, color: color));
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.label, this.color, {super.key});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
        child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
      );
}

/// Red box explaining why the server rejected a row.
class RejectedNote extends StatelessWidget {
  const RejectedNote(this.code, {super.key, this.onDiscard});
  final String? code;
  final VoidCallback? onDiscard;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(children: [
          Expanded(
            child: Text('رفض الخادم: ${errorMessageAr(code)}',
                style: TextStyle(color: Colors.red.shade900, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          if (onDiscard != null)
            TextButton(onPressed: onDiscard, child: const Text('إزالة', style: TextStyle(fontSize: 11))),
        ]),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Row(children: [
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold))),
          if (trailing != null) trailing!,
        ]),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.text, {super.key, this.icon = Icons.inbox_outlined});
  final String text;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(children: [
          Icon(icon, size: 36, color: AppTheme.border),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
        ]),
      );
}

class LoadMoreButton extends StatelessWidget {
  const LoadMoreButton({super.key, required this.visible, required this.onTap});
  final bool visible;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => visible
      ? Center(child: TextButton.icon(onPressed: onTap, icon: const Icon(Icons.expand_more), label: const Text('عرض المزيد')))
      : const SizedBox.shrink();
}

class BusyButton extends StatelessWidget {
  const BusyButton({super.key, required this.label, required this.busy, required this.onPressed, this.color, this.icon});
  final String label;
  final bool busy;
  final VoidCallback? onPressed;
  final Color? color;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 48,
        width: double.infinity,
        child: ElevatedButton.icon(
          style: color == null ? null : ElevatedButton.styleFrom(backgroundColor: color),
          onPressed: busy ? null : onPressed,
          icon: busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Icon(icon ?? Icons.check, size: 20),
          label: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ),
      );
}

/// Small thumbnail of a local photo (falls back to an icon once uploaded & deleted).
class LocalThumb extends StatelessWidget {
  const LocalThumb(this.path, {super.key, this.size = 72, this.onRemove});
  final String? path;
  final double size;
  final VoidCallback? onRemove;
  @override
  Widget build(BuildContext context) {
    final exists = path != null && File(path!).existsSync();
    return Stack(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: exists
            ? Image.file(File(path!), width: size, height: size, fit: BoxFit.cover, cacheWidth: (size * 2).toInt())
            : Container(
                width: size,
                height: size,
                color: AppTheme.border,
                child: const Icon(Icons.cloud_done_outlined, color: AppTheme.textMuted),
              ),
      ),
      if (onRemove != null)
        Positioned(
          top: 2,
          left: 2,
          child: InkWell(
            onTap: onRemove,
            child: Container(
              decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
              padding: const EdgeInsets.all(2),
              child: const Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
    ]);
  }
}

/// Quantity stepper used in sales & request forms.
class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.qty, required this.onChanged});
  final int qty;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.remove_circle_outline),
          color: AppTheme.textMuted,
          onPressed: qty > 0 ? () => onChanged(qty - 1) : null,
        ),
        InkWell(
          onTap: () async {
            final c = TextEditingController(text: qty == 0 ? '' : '$qty');
            final v = await showDialog<int>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('الكمية'),
                content: TextField(controller: c, autofocus: true, keyboardType: TextInputType.number),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                  ElevatedButton(onPressed: () => Navigator.pop(ctx, int.tryParse(c.text.trim()) ?? 0), child: const Text('حفظ')),
                ],
              ),
            );
            c.dispose();
            if (v != null && v >= 0) onChanged(v);
          },
          child: SizedBox(
            width: 36,
            child: Text('$qty', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.add_circle_outline),
          color: AppTheme.primary,
          onPressed: () => onChanged(qty + 1),
        ),
      ]);
}
