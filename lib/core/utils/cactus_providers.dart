import 'package:cactus/cactus.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';


@Riverpod(keepAlive: true)
CactusLM cactusLM(Ref ref) {
  // Initialize CactusLM with tool filtering enabled by default
  final lm = CactusLM(enableToolFiltering: true);
  
  // Ensure we unload when the provider is disposed (though keepAlive: true means it rarely happens)
  ref.onDispose(() {
    lm.unload();
  });
  
  return lm;
}

