import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/proxies/live_status.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/host_scaffold.dart';
import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
      ],
    );
    globalState.container = container;
  });

  tearDown(() => container.dispose());

  Future<void> pumpStatus(WidgetTester tester) async {
    container.read(viewSizeProvider.notifier).value = const Size(400, 800);
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(child: const HostScaffold(body: ProxiesLiveStatus())),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows the latest download speed beside the tunnel state', (
    tester,
  ) async {
    container
        .read(trafficsProvider.notifier)
        .addTraffic(const Traffic(up: 2048, down: 4096));
    container
        .read(trafficsProvider.notifier)
        .addTraffic(const Traffic(up: 1024, down: 3072));

    await pumpStatus(tester);

    final show = (3072).traffic;
    expect(find.text('${show.value} ${show.unit}/s'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
  });

  testWidgets('marks a tunnel that is not connected', (tester) async {
    container.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;

    await pumpStatus(tester);

    expect(find.text('Disconnected'), findsOneWidget);
  });
}
