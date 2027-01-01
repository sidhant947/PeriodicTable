import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'helpers/element_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await ElementStore.create();
  runApp(PeriodicTableApp(store: store));
}

class PeriodicTableApp extends StatelessWidget {
  final ElementStore store;

  const PeriodicTableApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => ElementStoreScope(
        store: store,
        child: MaterialApp(
          title: 'Periodic Table',
          debugShowCheckedModeBanner: false,
          themeMode: store.themeMode,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}

class ElementStoreScope extends InheritedNotifier<ElementStore> {
  const ElementStoreScope({
    super.key,
    required ElementStore store,
    required super.child,
  }) : super(notifier: store);

  static ElementStore of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ElementStoreScope>()!
      .notifier!;
}
