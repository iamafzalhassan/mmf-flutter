abstract final class DateFormatter {
  static String dateTime(DateTime value) => '${_twoDigits(value.day)}/${_twoDigits(value.month)}/${value.year} ${_twoDigits(value.hour)}:${_twoDigits(value.minute)}';

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
