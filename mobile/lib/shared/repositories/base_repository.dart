import '../../core/errors/app_failure.dart';

/// Resultado explícito de camada de dados/repositório sem lançar exceções não tratadas para a UI.
sealed class RepositoryResult<T> {
  const RepositoryResult();
}

final class RepositorySuccess<T> extends RepositoryResult<T> {
  const RepositorySuccess(this.value);

  final T value;
}

final class RepositoryError<T> extends RepositoryResult<T> {
  const RepositoryError(this.failure);

  final AppFailure failure;
}
