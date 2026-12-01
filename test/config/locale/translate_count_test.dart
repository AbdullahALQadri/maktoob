import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maktoob/config/locale/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppLocalizations> load(String lang) async {
    final l = AppLocalizations(Locale(lang));
    await l.load();
    return l;
  }

  test('Arabic counts take the right form', () async {
    final ar = await load('ar');
    expect(ar.translateCount('home_card_guests', 1), 'ضيف واحد');
    expect(ar.translateCount('home_card_guests', 2), 'ضيفان');
    expect(ar.translateCount('home_card_guests', 3), '3 ضيوف');
    expect(ar.translateCount('home_card_guests', 10), '10 ضيوف');
    expect(ar.translateCount('home_card_guests', 11), '11 ضيفاً');
    expect(ar.translateCount('door_minutes_ago', 5), 'قبل 5 دقائق');
    expect(ar.translateCount('door_minutes_ago', 20), 'قبل 20 دقيقة');
    expect(ar.translateCount('event_door_checked_in', 0), 'لم يدخل أحد بعد');
    expect(ar.translateCount('event_door_checked_in', 0 + 12), 'دخل 12 ضيفاً');
  });

  test('English uses "one" for 1 and the plain key otherwise', () async {
    final en = await load('en');
    expect(en.translateCount('home_card_guests', 1), '1 guest');
    expect(en.translateCount('home_card_guests', 2), '2 guests');
    expect(en.translateCount('staff_client_events', 1), '1 event');
    expect(en.translateCount('staff_client_events', 7), '7 events');
  });
}
