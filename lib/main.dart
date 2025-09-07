import 'package:flutter/material.dart';
import 'package:ui_expo/slider/slider_view.dart';

import 'progress_bar/simple_progress_bar.dart';

void main() {
  runApp(const MyApp());
}

final val = FontFeature.tabularFigures();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UI Expo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: SliderView(),
      // home: SimpleProgressBar(),
    );
  }
}
