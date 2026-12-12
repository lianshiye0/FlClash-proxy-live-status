import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The download speed and the tunnel state, kept beside the node list so a
/// switch does not need a trip to the dashboard to read either.
class ProxiesLiveStatus extends ConsumerWidget {
  const ProxiesLiveStatus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speed = ref.watch(
      trafficsProvider.select(
        (state) => state.list.safeLast(const Traffic()).down,
      ),
    );
    final status = ref.watch(coreStatusProvider);
    final show = speed.traffic;
    final appLocalizations = context.appLocalizations;
    final (label, color, dot) = switch (status) {
      CoreStatus.connected => (
        appLocalizations.connected,
        context.colorScheme.success,
        true,
      ),
      CoreStatus.connecting => (
        appLocalizations.connecting,
        context.colorScheme.onSurfaceVariant,
        false,
      ),
      CoreStatus.disconnected => (
        appLocalizations.disconnected,
        context.colorScheme.onSurfaceVariant,
        false,
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: Row(
        spacing: 8,
        children: [
          GlyphIcon(
            AppGlyphs.arrowDown,
            size: 16,
            color: context.colorScheme.primary,
          ),
          Text(
            appLocalizations.download,
            maxLines: 1,
            style: AppTextStyle.caption1.of(context, emphasized: true),
          ),
          Text(
            '${show.value} ${show.unit}/s',
            maxLines: 1,
            style: AppTextStyle.caption1
                .of(context, emphasized: true)
                .toTabular,
          ),
          const Spacer(),
          _ConnectionChip(label: label, color: color, dot: dot),
        ],
      ),
    );
  }
}

class _ConnectionChip extends StatelessWidget {
  const _ConnectionChip({
    required this.label,
    required this.color,
    required this.dot,
  });

  final String label;
  final Color color;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: ShapeDecoration(color: color.opacity15, shape: AppShape.full),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (dot)
            DecoratedBox(
              decoration: ShapeDecoration(color: color, shape: AppShape.circle),
              child: const SizedBox.square(dimension: 6),
            ),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.caption1
                  .of(context, emphasized: true)
                  .copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
