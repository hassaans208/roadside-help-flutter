import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/models/consumer.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_colors.dart';

class DirectoryScreen extends ConsumerWidget {
  const DirectoryScreen({super.key});

  Future<void> _call(BuildContext context, WidgetRef ref, Mechanic m) async {
    try {
      await ref.read(mechanicsApiProvider).logCall(m.id);
    } catch (_) {
      // Logging the call is best-effort — never block the actual call on it.
    }
    final uri = Uri(scheme: 'tel', path: m.phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not open dialer for ${m.phone}')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mechanicsAsync = ref.watch(mechanicsListProvider);
    final showOffline = ref.watch(showOfflineProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mechanics nearby'),
      ),
      body: RefreshIndicator(
        color: AppColors.green,
        onRefresh: () async => ref.invalidate(mechanicsListProvider),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Show offline mechanics too', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ),
                  Switch(
                    value: showOffline,
                    activeThumbColor: AppColors.green,
                    onChanged: (v) => ref.read(showOfflineProvider.notifier).state = v,
                  ),
                ],
              ),
            ),
            Expanded(
              child: mechanicsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.green)),
                error: (e, _) => _ErrorState(message: e.toString(), onRetry: () => ref.invalidate(mechanicsListProvider)),
                data: (mechanics) {
                  if (mechanics.isEmpty) {
                    return ListView(
                      children: const [
                        SizedBox(height: 80),
                        Icon(Icons.build_circle_outlined, size: 48, color: AppColors.textMuted),
                        SizedBox(height: 12),
                        Center(child: Text('No one online right now.', style: TextStyle(color: AppColors.textSecondary))),
                        SizedBox(height: 4),
                        Center(child: Text('Check back shortly, or toggle "show offline" above.', style: TextStyle(color: AppColors.textMuted, fontSize: 12))),
                      ],
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: mechanics.length,
                    itemBuilder: (context, i) {
                      final m = mechanics[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    color: AppColors.green.withValues(alpha: 0.12),
                                    child: m.photo.isEmpty
                                        ? const Icon(Icons.build_rounded, color: AppColors.green)
                                        : Image.memory(base64Decode(m.photo.split(',').last), fit: BoxFit.cover),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(m.name, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                                          ),
                                          _OnlineDot(online: m.online),
                                        ],
                                      ),
                                      if (m.designation.isNotEmpty)
                                        Text(m.designation, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                                      if (m.workshopName.isNotEmpty)
                                        Text(m.workshopName, style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton.filled(
                                  style: IconButton.styleFrom(backgroundColor: AppColors.green),
                                  icon: const Icon(Icons.call, color: Colors.white),
                                  onPressed: () => _call(context, ref, m),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnlineDot extends StatelessWidget {
  const _OnlineDot({required this.online});
  final bool online;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: online ? AppColors.success : AppColors.textMuted, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(online ? 'Online' : 'Offline', style: TextStyle(color: online ? AppColors.success : AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, style: const TextStyle(color: AppColors.textSecondary), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
