import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/config/app_environment.dart';
import 'core/config/store_brand.dart';
import 'core/di/app_dependencies.dart';
import 'core/theme/brand.dart';
import 'features/notifications/components/push_banner.dart';
import 'features/notifications/data/push_messaging.dart';
import 'splash_screen.dart';

void main() async {
  // Le o ENV logo de cara: valor invalido quebra aqui, nao na primeira chamada.
  debugPrint(
    'Ambiente: ${AppEnvironment.current.label} (${AppEnvironment.baseUrl})',
  );
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await initializeDateFormatting('pt_BR');
  deps = await AppDependencies.create(push: await _initPush());
  runApp(const MyApp());
}

/// Liga o Firebase para as notificações. Se não subir (build sem
/// `google-services.json`, por exemplo), o app segue normal, só sem avisos.
Future<PushMessaging> _initPush() async {
  try {
    await Firebase.initializeApp();
    final push = FirebasePushMessaging();
    await push.init();
    return push;
  } catch (e) {
    debugPrint('Notificações desligadas: $e');
    return const NoPushMessaging();
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: deps.handleAppResumed);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: StoreBrand.name,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Brand.cream,
        useMaterial3: true,
        // Cor-semente da marca: carregamentos, chaves e seleções nativas saem
        // no vermelho do logo em vez do lilás padrão do Material.
        colorScheme: ColorScheme.fromSeed(
          seedColor: Brand.red,
          primary: Brand.accent,
          surface: Brand.cream,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: Brand.accent,
        ),
      ),
      // Selo "LOCAL"/"HML" fora de producao: denuncia um build apontando para
      // o backend errado antes de ele chegar na mao do cliente.
      builder: (context, child) => AppEnvironment.isProd
          ? child!
          : Banner(
              message: AppEnvironment.current.label,
              location: BannerLocation.topEnd,
              color: AppEnvironment.isLocal ? Colors.red : Colors.orange,
              child: child!,
            ),
      home: const SplashScreen(),
    );
  }
}
