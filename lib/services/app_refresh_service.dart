import 'package:flutter_riverpod/flutter_riverpod.dart';

final appRefreshTickProvider = StateProvider<int>((ref) => 0);

void bumpAppRefresh(WidgetRef ref) {
  ref.read(appRefreshTickProvider.notifier).state++;
}
