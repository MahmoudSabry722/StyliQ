/// Pure helpers that turn a temperature and a WMO weather code (what
/// Open-Meteo returns) into what the AI backend and the UI need.
class WeatherAdvice {
  const WeatherAdvice._();

  static bool isRain(int code) =>
      (code >= 51 && code <= 67) || (code >= 80 && code <= 82) || code >= 95;

  static bool isSnow(int code) =>
      (code >= 71 && code <= 77) || code == 85 || code == 86;

  /// `weather.condition` accepted by the backend:
  /// clear | cloudy | rain | snow | windy.
  static String backendCondition(int code, double windKph) {
    if (isRain(code)) return 'rain';
    if (isSnow(code)) return 'snow';
    if (windKph >= 35) return 'windy';
    if (code >= 2) return 'cloudy'; // partly cloudy, overcast, fog
    return 'clear';
  }

  /// Short feel label for the temperature.
  static String feelLabel(double tempC, {required bool isArabic}) {
    final (en, ar) = switch (tempC) {
      < 12 => ('Cold', 'بارد'),
      < 20 => ('Cool', 'منعش'),
      < 27 => ('Mild', 'معتدل'),
      < 33 => ('Warm', 'دافئ'),
      _ => ('Hot', 'حار'),
    };
    return isArabic ? ar : en;
  }

  /// One-line dressing tip based on temperature and rain/snow.
  static String hint(double tempC, int code, {required bool isArabic}) {
    final wet = isRain(code) || isSnow(code);
    final (en, ar) = switch (tempC) {
      < 12 => (
        'Cold: a warm coat and closed shoes.',
        'الجو بارد: معطف دافئ وحذاء مغلق.',
      ),
      < 18 => (
        'Cool: a light jacket or knit works well.',
        'الجو منعش: جاكيت خفيف أو تريكو مناسب.',
      ),
      < 27 => (
        'Mild: light layers are enough.',
        'الجو معتدل: طبقات خفيفة تكفي.',
      ),
      _ => (
        'Hot: pick breathable, light fabrics.',
        'الجو حار: اختر أقمشة خفيفة تسمح بالتهوية.',
      ),
    };
    if (!wet) return isArabic ? ar : en;
    return isArabic
        ? '$ar أضف طبقة مقاومة للماء.'
        : '$en Add a water-resistant layer.';
  }
}
