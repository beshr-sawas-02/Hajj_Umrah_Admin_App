import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/repositories/auth_repository.dart';
import '../routes/app_routes.dart';

/// Middleware يحمي الـ routes — إذا ما في session يرجع للـ Login
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthRepository>();
    if (!auth.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}

/// Middleware للـ Login — إذا في session جاهز يحوله للـ Main
class GuestMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthRepository>();
    if (auth.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.main);
    }
    return null;
  }
}