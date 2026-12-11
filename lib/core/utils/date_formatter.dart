abstract final class DateFormatter {
  static String formatDdMmYyyy(String? isoDate, {String fallback = 'Tidak tersedia'}) {
    final date = isoDate == null ? null : DateTime.tryParse(isoDate)?.toLocal();
    if (date == null) return fallback;
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}
