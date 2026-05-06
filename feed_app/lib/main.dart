import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/feed/feed_bloc.dart';
import 'blocs/location/location_bloc.dart';
import 'repositories/feed_repository.dart';
import 'repositories/location_repository.dart';
import 'ui/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => FeedRepository()),
        RepositoryProvider(create: (context) => LocationRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                FeedBloc(repository: context.read<FeedRepository>())
                  ..add(FetchFeed()),
          ),
          BlocProvider(
            create: (context) =>
                LocationBloc(repository: context.read<LocationRepository>())
                  ..add(FetchLocation()),
          ),
        ],
        child: MaterialApp(
          title: 'BharatNova',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF1565C0),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFF5F5F5),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              elevation: 0,
              scrolledUnderElevation: 0,
              systemOverlayStyle: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
              ),
            ),
            tabBarTheme: const TabBarThemeData(
              dividerColor: Color(0xFFE0E0E0),
              indicatorColor: Colors.black,
            ),
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              backgroundColor: Colors.white,
              elevation: 0,
            ),
            dividerTheme: const DividerThemeData(
              color: Color(0xFFEEEEEE),
              thickness: 0.5,
            ),
          ),
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
