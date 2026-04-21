import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_channel_methods/bloc/hardware_bloc.dart';
import 'package:flutter_native_channel_methods/ui/main_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HardwareBloc(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Native Channels',
        theme: ThemeData(
          brightness: Brightness.light,
          primarySwatch: Colors.blue,
          textTheme: Typography.whiteMountainView.copyWith(
            bodyLarge: const TextStyle(color: Colors.black87),
            bodyMedium: const TextStyle(color: Colors.black87),
          ),
        ),
        home: const MainPage(),
      ),
    );
  }
}
