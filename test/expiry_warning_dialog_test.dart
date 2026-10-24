import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/widgets/dialog/expiry_warning_dialog.dart';

void main() {
  testWidgets('shows a bulk renew button and one renew button per device', (
    WidgetTester tester,
  ) async {
    final sizeConfig = SizeConfig();
    sizeConfig.init(
      const BoxConstraints(maxWidth: 400, maxHeight: 800),
      Orientation.portrait,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExpiryWarningDialog(
            expiringDevices: const [
              DeviceModel(name: 'Vehicle A'),
              DeviceModel(name: 'Vehicle B'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Renew Now'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
    expect(find.byIcon(Icons.refresh_rounded), findsNWidgets(2));
  });
}
