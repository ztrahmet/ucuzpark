import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';

extension CarParkTypeIcon on CarParkType {
  AppIcons get icon => switch (this) {
    .covered => AppIcons.covered,
    .onStreet => AppIcons.onStreet,
    .openAir || .other => AppIcons.openAir,
  };
}
