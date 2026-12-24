import 'package:intl/intl.dart';

/// Formate une date en français : "samedi 14 juin 2027".
String formatDateLong(DateTime date) =>
    DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(date);

/// Formate une date courte : "14/06/2027".
String formatDateShort(DateTime date) =>
    DateFormat('dd/MM/yyyy', 'fr_FR').format(date);