import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:provider/provider.dart';

import 'providers/country_provider.dart';
import 'providers/country_detail_provider.dart';
import 'providers/weather_provider.dart';
import 'repositories/country_repository.dart';
import 'repositories/weather_repository.dart';
import 'screens/home_screen.dart';
import 'services/graphql_service.dart';
import 'services/rest_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Requerido por graphql_flutter para inicializar el caché con Hive
  await initHiveForFlutter();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ─── Instanciamos servicios y repositorios una sola vez ───
    final restService = RestService();
    final graphqlService = GraphQLService();
    final countryRepo = CountryRepository(restService, graphqlService);
    final weatherRepo = WeatherRepository(restService);

    return MultiProvider(
      providers: [
        // Provider para lista de países → consume REST API
        ChangeNotifierProvider(create: (_) => CountryProvider(countryRepo)),
        // Provider para detalles del país → consume GraphQL API
        ChangeNotifierProvider(create: (_) => CountryDetailProvider(countryRepo)),
        // Provider para clima → consume REST API (Open-Meteo)
        ChangeNotifierProvider(create: (_) => WeatherProvider(weatherRepo)),
      ],
      child: MaterialApp(
        title: 'Explorador del Mundo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4361EE),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
          scaffoldBackgroundColor: const Color(0xFFF0F4FF),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1A1A2E),
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: false,
          ),
          cardTheme: const CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            color: Colors.white,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}