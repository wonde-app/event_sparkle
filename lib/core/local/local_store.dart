import 'package:hive_flutter/hive_flutter.dart';

class LocalStore {
  static const String usersBoxName = 'users';
  static const String sessionBoxName = 'session';
  static const String eventsBoxName = 'events';
  static const String bookingsBoxName = 'bookings';
  static const String notificationsBoxName = 'notifications';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<Map>(usersBoxName),
      Hive.openBox(sessionBoxName),
      Hive.openBox<Map>(eventsBoxName),
      Hive.openBox<Map>(bookingsBoxName),
      Hive.openBox<Map>(notificationsBoxName),
    ]);
  }

  static Box<Map> get usersBox => Hive.box<Map>(usersBoxName);
  static Box get sessionBox => Hive.box(sessionBoxName);
  static Box<Map> get eventsBox => Hive.box<Map>(eventsBoxName);
  static Box<Map> get bookingsBox => Hive.box<Map>(bookingsBoxName);
  static Box<Map> get notificationsBox =>
      Hive.box<Map>(notificationsBoxName);
}
