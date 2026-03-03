import 'package:constructionflutter/app/features/login/data/models/user.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../repositories/login_repository.dart';

class LoginUseCase {
  final LoginRepository repository;

  LoginUseCase(this.repository);

  Future<Either<Failure, UserModel?>> execute({
    required String email,
    required String password,
  }) async {
    return await repository.login(email: email, password: password);
  }
}
