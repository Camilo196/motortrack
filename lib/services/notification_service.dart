import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/app_colors.dart';
import '../models/reminder_model.dart';
import '../models/vehicle_model.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

class NotificationService {
  static const _channelId = 'motortrack_alerts';
  static const _channelName = 'MotorTrack Alertas';
  static const _channelDescription =
      'Alertas de mantenimientos, documentos y recordatorios importantes';
  static const _summaryNotificationId = 90001;
  static const _signatureKey = 'notification.alert.signature';
  static const _shownAtKey = 'notification.alert.shown_at';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings);

    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
      importance: Importance.max,
    );

    final androidImplementation = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.createNotificationChannel(channel);
    await androidImplementation?.requestNotificationsPermission();

    _initialized = true;
  }

  Future<void> syncReminderAlerts({
    required List<Reminder> reminders,
    required List<Vehicle> vehicles,
  }) async {
    await initialize();

    final vehicleMap = {for (final vehicle in vehicles) vehicle.id: vehicle};
    final candidates = <_ReminderAlert>[];

    for (final reminder in reminders) {
      final vehicle = vehicleMap[reminder.vehicleId];
      if (vehicle == null) continue;

      final estado = reminder.calcularEstado(vehicle.kmActuales);
      if (estado == EstadoRecordatorio.alDia) continue;

      candidates.add(
        _ReminderAlert(
          reminder: reminder,
          vehicle: vehicle,
          estado: estado,
        ),
      );
    }

    if (candidates.isEmpty) {
      await clearReminderAlerts();
      return;
    }

    candidates.sort((a, b) {
      final priorityA = a.estado == EstadoRecordatorio.urgente ? 0 : 1;
      final priorityB = b.estado == EstadoRecordatorio.urgente ? 0 : 1;
      if (priorityA != priorityB) return priorityA.compareTo(priorityB);
      return a.reminder.nombre.compareTo(b.reminder.nombre);
    });

    final urgentCount = candidates
        .where((item) => item.estado == EstadoRecordatorio.urgente)
        .length;
    final signature = candidates
        .take(8)
        .map((item) => '${item.reminder.id}:${item.estado.name}:${item.vehicle.kmActuales}')
        .join('|');

    final prefs = await SharedPreferences.getInstance();
    final lastSignature = prefs.getString(_signatureKey);
    final lastShownAt = prefs.getInt(_shownAtKey);

    if (lastSignature == signature && lastShownAt != null) {
      final lastShownDate = DateTime.fromMillisecondsSinceEpoch(lastShownAt);
      if (DateTime.now().difference(lastShownDate).inHours < 8) {
        return;
      }
    }

    final title = urgentCount > 0
        ? 'MotorTrack: $urgentCount alertas urgentes'
        : 'MotorTrack: ${candidates.length} alertas proximas';

    final bodyLines = candidates.take(3).map((item) {
      final status = item.estado == EstadoRecordatorio.urgente ? 'Urgente' : 'Proximo';
      return '$status: ${item.reminder.nombre} - ${item.vehicle.displayName}';
    }).toList();
    final body = bodyLines.join(' | ');

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        color: AppColors.accent,
      ),
    );

    await _plugin.show(
      _summaryNotificationId,
      title,
      body,
      details,
      payload: 'reminders',
    );

    await prefs.setString(_signatureKey, signature);
    await prefs.setInt(_shownAtKey, DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> clearReminderAlerts() async {
    await initialize();
    await _plugin.cancel(_summaryNotificationId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_signatureKey);
    await prefs.remove(_shownAtKey);
  }
}

class _ReminderAlert {
  final Reminder reminder;
  final Vehicle vehicle;
  final EstadoRecordatorio estado;

  const _ReminderAlert({
    required this.reminder,
    required this.vehicle,
    required this.estado,
  });
}
