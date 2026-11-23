import 'package:flutter/widgets.dart';

/// True when the phone's "reduce motion / remove animations" setting is on,
/// or when the user turned on "Reduce motion" inside the app
/// (see `TransitMaterialApp`, which forwards that setting here).
bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// [normal], or zero when motion is reduced.
Duration motion(BuildContext context, Duration normal) =>
    reduceMotion(context) ? Duration.zero : normal;
