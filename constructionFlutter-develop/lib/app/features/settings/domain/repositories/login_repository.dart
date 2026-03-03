import 'package:constructionflutter/app/features/login/data/models/user.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';

abstract class LoginRepository {
  Future<Either<Failure, UserModel?>> login({
    required String email,
    required String password,
  });
}
