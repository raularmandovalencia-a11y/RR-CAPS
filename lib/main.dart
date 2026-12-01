import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/lista_gorras_screen.dart';
import 'screens/login_screen.dart';
import 'theme/estilo_calle.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://keakovhpnyowzwefmugg.supabase.co',
    publishableKey: 'sb_publishable_0y7Yorc1-h88lQDzAXxocA_t4XWFpP0',
  );

  runApp(const ProviderScope(child: RRCapsApp()));
}

class RRCapsApp extends StatelessWidget {
  const RRCapsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RR Caps Admin',
      debugShowCheckedModeBanner: false,
      theme: Calle.tema(),
      home: const PuertaAdmin(),
    );
  }
}

class PuertaAdmin extends StatelessWidget {
  const PuertaAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (BuildContext context, AsyncSnapshot<AuthState> snapshot) {
        final Session? sesion = Supabase.instance.client.auth.currentSession;

        if (sesion == null) {
          return const LoginScreen();
        }
        return const ListaGorrasScreen();
      },
    );
  }
}
