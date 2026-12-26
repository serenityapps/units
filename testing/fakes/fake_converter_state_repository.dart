import 'package:serenity_core/serenity_core.dart';
import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/domain/models/converter_state.dart';

/// Records saves. Set [error] to make them fail; [stored] is what [load]
/// returns.
class FakeConverterStateRepository implements ConverterStateRepository {
  FakeConverterStateRepository([this.stored]);

  ConverterState? stored;
  final List<ConverterState> saves = [];
  Exception? error;

  @override
  ConverterState? load() => stored;

  @override
  Future<Result<void>> save(ConverterState state) async {
    final e = error;
    if (e != null) return Result.error(e);
    saves.add(state);
    stored = state;
    return const Result.ok(null);
  }
}
