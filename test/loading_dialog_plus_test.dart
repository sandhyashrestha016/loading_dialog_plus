import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loading_dialog_plus/loading_dialog_plus.dart';

void main() {
  testWidgets('LoadingDialog initialization test', (WidgetTester tester) async {
    final testApp = MaterialApp(
      home: Builder(
        builder: (context) {
          final loadingDialog = LoadingDialog(
            buildContext: context,
            radius: 15,
            elevation: 0,
            // size: 50,
            padding: 10,
            width: 150,
            height: 150,
            // loadingMessage: "Loading...",
            // textColor: Colors.black54,
            textSize: 14,
            backgroundColor: Colors.white,
            barrierColor: Colors.black54,
            barrierDismissible: true,
          );

          return Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: loadingDialog.show,
                child: const Text('Show Dialog'),
              ),
            ),
          );
        },
      ),
    );

    await tester.pumpWidget(testApp);
  });
}
