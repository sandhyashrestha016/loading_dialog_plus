import 'package:flutter/material.dart';
import 'package:loading_dialog_plus/loading_dialog_plus.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Loading Dialog Demo')),
        body: Center(
          child: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  // Create LoadingDialog here with the correct context
                  final loader = LoadingDialog(
                    showBackground: false,
                    buildContext: context,
                    barrierDismissible: false,
                    type: LoadingDialogType.dots,
                    // dotColor: Colors.purple,
                    // dotCount: 4,
                  );
                  loader.show();
                  await Future.delayed(const Duration(seconds: 3));
                  loader.hide();
                },
                child: const Text('Show Loading Dialog'),
              );
            },
          ),
        ),
      ),
    );
  }
}
