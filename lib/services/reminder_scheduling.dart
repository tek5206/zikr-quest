/// Pure scheduling-math helpers for daily reminders, pulled out of
/// [NotificationService] (see `notification_service.dart`) so this logic —
/// and its edge cases around midnight — can be unit tested without touching
/// the notifications plugin or a timezone database. Both functions here
/// take plain [DateTime]s; the caller is responsible for timezone handling
/// (NotificationService passes `tz.TZDateTime`s, which are DateTimes).
library;

import '../models/reminder.dart';

/// Derives a notification id from a reminder's own id — stable across
/// reschedules (the same reminder always gets the same id, so rescheduling
/// cancels/replaces it rather than piling up duplicates), and always a
/// non-negative 31-bit int, since that's what the notifications plugin's
/// id type can hold.
int notificationIdFor(String reminderId) => reminderId.hashCode & 0x7fffffff;

/// The next moment a daily reminder at [reminder.hour]:[reminder.minute]
/// should fire, given the current moment [now]: today at that time if it
/// hasn't passed yet, otherwise tomorrow at that time.
DateTime nextFireTime(Reminder reminder, DateTime now) {
  var scheduled = DateTime(now.year, now.month, now.day, reminder.hour, reminder.minute);
  if (scheduled.isBefore(now)) {
    scheduled = scheduled.add(const Duration(days: 1));
  }
  return scheduled;
}
