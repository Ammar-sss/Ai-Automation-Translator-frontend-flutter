import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/di/injection.config.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() => getIt.init();
