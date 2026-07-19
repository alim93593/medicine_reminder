import 'package:flutter/material.dart';

import 'route_names.dart';

class AppNavigator {
  AppNavigator._();

  static Future<T?> push<T extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) =>
      Navigator.pushNamed<T>(context, routeName, arguments: arguments);

  static Future<T?> pushReplacement<T extends Object?, TO extends Object?>(
    BuildContext context,
    String routeName, {
    TO? result,
    Object? arguments,
  }) =>
      Navigator.pushReplacementNamed<T, TO>(
        context,
        routeName,
        result: result,
        arguments: arguments,
      );

  static Future<T?> pushAndRemoveUntil<T extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
    bool Function(Route<dynamic>)? predicate,
  }) =>
      Navigator.pushNamedAndRemoveUntil<T>(
        context,
        routeName,
        predicate ?? (_) => false,
        arguments: arguments,
      );

  static void pop<T extends Object?>(BuildContext context, [T? result]) =>
      Navigator.pop(context, result);

  static void popToRoot(BuildContext context) =>
      Navigator.popUntil(context, (route) => route.isFirst);

  // Route-specific convenience methods
  static Future<T?> pushSplash<T extends Object?>(BuildContext context) =>
      pushReplacement(context, RouteNames.splash);

  static Future<T?> pushLogin<T extends Object?>(BuildContext context) =>
      pushReplacement(context, RouteNames.login);

  static Future<T?> pushRegister<T extends Object?>(BuildContext context) =>
      push(context, RouteNames.register);

  static Future<T?> pushSettings<T extends Object?>(BuildContext context) =>
      push(context, RouteNames.settings);

  static Future<T?> pushAddMedicine<T extends Object?>(BuildContext context) =>
      push(context, RouteNames.addMedicine);

  static Future<T?> pushAppPreferences<T extends Object?>(
          BuildContext context) =>
      push(context, RouteNames.appPreferences);

  static Future<T?> pushEmergencyContacts<T extends Object?>(
          BuildContext context) =>
      push(context, RouteNames.emergencyContacts);

  static Future<T?> pushPharmacySettings<T extends Object?>(
          BuildContext context) =>
      push(context, RouteNames.pharmacySettings);

  static Future<T?> pushNotifications<T extends Object?>(
          BuildContext context) =>
      push(context, RouteNames.notifications);

  static Future<T?> pushPrivacy<T extends Object?>(BuildContext context) =>
      push(context, RouteNames.privacy);

  static Future<T?> pushProfile<T extends Object?>(BuildContext context) =>
      push(context, RouteNames.profile);

  static Future<T?> pushHealthTips<T extends Object?>(BuildContext context) =>
      push(context, RouteNames.healthTips);

  static Future<T?> pushDoseAwarenessDetail<T extends Object?>(
          BuildContext context) =>
      push(context, RouteNames.doseAwarenessDetail);

  static Future<T?> pushMain<T extends Object?>(BuildContext context) =>
      pushReplacement(context, RouteNames.main);

  static Future<T?> pushReports<T extends Object?>(BuildContext context) =>
      push(context, RouteNames.reports);

  static Future<T?> pushAllMedicines<T extends Object?>(BuildContext context) =>
      push(context, RouteNames.allMedicines);

  static Future<T?> pushEditProfile<T extends Object?>(BuildContext context) =>
      push(context, RouteNames.editProfile);
}
