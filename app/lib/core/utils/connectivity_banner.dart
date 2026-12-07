// lib/core/utils/connectivity_banner.dart
// Thin bar: offline / pending N (SPEC T03).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';

class ConnectivityBanner extends ConsumerWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(connectivityProvider).value ?? true;
    final pending = ref.watch(pendingCountProvider).value ?? 0;
    if (online && pending == 0) return const SizedBox.shrink();
    return InkWell(
      onTap: online ? () => ref.read(syncProvider).kick() : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        color: online ? const Color(0xFFD97706) : const Color(0xFFDC2626),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(online ? Icons.sync : Icons.wifi_off, color: Colors.white, size: 14),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              online
                  ? 'بانتظار المزامنة: $pending عنصر — اضغط للمزامنة الآن'
                  : 'بدون اتصال — يتم الحفظ على الجهاز${pending > 0 ? ' ($pending بانتظار الإرسال)' : ''}',
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ]),
      ),
    );
  }
}
