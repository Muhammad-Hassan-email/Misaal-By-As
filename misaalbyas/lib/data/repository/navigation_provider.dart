
import 'package:misaalbyas/data/providers/navigation_provider.dart';

class NavigationRepository {
  final NavigationProvider provider;

  NavigationRepository(this.provider);

  int getInitialIndex() => provider.defaultIndex();
}
