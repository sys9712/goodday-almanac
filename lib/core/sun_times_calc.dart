import 'dart:math' as math;

import '../utils/date_format.dart';

class CityCoord {
  final String id;
  final String name;
  final String region;
  final double lat;
  final double lng;
  final double utcOffset;

  const CityCoord({
    required this.id,
    required this.name,
    required this.region,
    required this.lat,
    required this.lng,
    required this.utcOffset,
  });

  factory CityCoord.fromJson(Map<String, dynamic> j) => CityCoord(
        id: j['id'] as String? ?? 'taipei',
        name: j['name'] as String? ?? '台北',
        region: j['region'] as String? ?? 'TW',
        lat: (j['lat'] as num?)?.toDouble() ?? 25.0330,
        lng: (j['lng'] as num?)?.toDouble() ?? 121.5654,
        utcOffset: (j['utcOffset'] as num?)?.toDouble() ?? 8.0,
      );

  static const taipei = CityCoord(
    id: 'taipei',
    name: '台北',
    region: 'TW',
    lat: 25.0330,
    lng: 121.5654,
    utcOffset: 8.0,
  );
}

class SunTimesResult {
  final String sunrise;
  final String sunset;
  final String daylightText;
  final String morningGolden;
  final String eveningGolden;

  const SunTimesResult({
    required this.sunrise,
    required this.sunset,
    required this.daylightText,
    required this.morningGolden,
    required this.eveningGolden,
  });
}

/// 零定位純天文公式：離線計算日出、日落、黃金時刻、月相潮汐提示與節氣生活小語
class SunTimesCalc {
  static double _degToRad(double d) => d * math.pi / 180.0;
  static double _radToDeg(double r) => r * 180.0 / math.pi;

  static int _dayOfYear(DateTime date) {
    return calendarDaysBetween(DateTime(date.year, 1, 1), date) + 1;
  }

  static String _fmtMinutes(double totalMinutes) {
    var m = totalMinutes.round() % 1440;
    if (m < 0) m += 1440;
    final hh = (m ~/ 60).toString().padLeft(2, '0');
    final mm = (m % 60).toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// NOAA 簡化太陽赤緯與時角公式（誤差約 ±2 分鐘，完全離線、零 GPS）
  static SunTimesResult compute(DateTime date, CityCoord city) {
    final n = _dayOfYear(date);
    final gamma = 2 * math.pi / 365.0 * (n - 1);

    final eqTime = 229.18 *
        (0.000075 +
            0.001868 * math.cos(gamma) -
            0.032077 * math.sin(gamma) -
            0.014615 * math.cos(2 * gamma) -
            0.040849 * math.sin(2 * gamma));

    final decl = 0.006918 -
        0.399912 * math.cos(gamma) +
        0.070257 * math.sin(gamma) -
        0.006758 * math.cos(2 * gamma) +
        0.000907 * math.sin(2 * gamma) -
        0.002697 * math.cos(3 * gamma) +
        0.00148 * math.sin(3 * gamma);

    final latRad = _degToRad(city.lat);
    final zenithRad = _degToRad(90.833);
    final cosH = (math.cos(zenithRad) / (math.cos(latRad) * math.cos(decl)) -
            math.tan(latRad) * math.tan(decl))
        .clamp(-1.0, 1.0);
    final haDeg = _radToDeg(math.acos(cosH));

    final sunriseMin =
        720 - 4 * (city.lng + haDeg) - eqTime + city.utcOffset * 60;
    final sunsetMin =
        720 - 4 * (city.lng - haDeg) - eqTime + city.utcOffset * 60;
    final daylightMin = (sunsetMin - sunriseMin).round().clamp(0, 1440);
    final dh = daylightMin ~/ 60;
    final dm = daylightMin % 60;

    return SunTimesResult(
      sunrise: _fmtMinutes(sunriseMin),
      sunset: _fmtMinutes(sunsetMin),
      daylightText: '$dh 小時 $dm 分',
      morningGolden:
          '${_fmtMinutes(sunriseMin)}–${_fmtMinutes(sunriseMin + 50)}',
      eveningGolden:
          '${_fmtMinutes(sunsetMin - 50)}–${_fmtMinutes(sunsetMin)}',
    );
  }

  /// 依農曆日提供簡易潮汐參考（非精確港灣潮汐表）
  static String tideHint(int lunarDay) {
    if (lunarDay == 1 ||
        lunarDay == 2 ||
        lunarDay == 15 ||
        lunarDay == 16 ||
        lunarDay == 30) {
      return '大潮期（潮差較大，海邊活動留意漲退潮）';
    }
    if (lunarDay == 7 || lunarDay == 8 || lunarDay == 22 || lunarDay == 23) {
      return '小潮期（潮差較平緩，適合沿岸觀察與散步）';
    }
    return '中潮期（一般潮差，戶外活動請留意氣象與海象）';
  }

  static const Map<String, String> _termNotes = {
    '立春': '立春落雨透清明。適合早起伸展、飲食宜清淡帶辛香。',
    '雨水': '雨水連綿春耕忙。留意濕氣與早晚溫差，適度喝溫熱茶飲。',
    '驚蟄': '驚蟄聞雷萬物生。空氣轉濕潤，適合通風除濕與戶外散步。',
    '春分': '春分秋分晝夜平。作息宜早睡早起，均衡攝取當季蔬果。',
    '清明': '清明時節雨紛紛。適合踏青掃墓、注意保暖與防潮。',
    '穀雨': '雨生百穀春將盡。多雨微悶，適合吃清爽湯品與補充水分。',
    '立夏': '立夏補老父。日漸炎熱，少油少鹽多吃瓜果與補水。',
    '小滿': '小滿江河滿。氣候悶熱潮濕，留意午間防曬與規律作息。',
    '芒種': '芒種夏至檨仔落蒂。梅雨午後雷陣雨多，出門備傘。',
    '夏至': '夏至日最長。白天最長、紫外線強，戶外活動避開正午。',
    '小暑': '小暑大暑熱如煮。宜補充電解質、保持室內通風。',
    '大暑': '大暑大熱宜靜心。避免烈日曝曬，飲食宜清爽好消化。',
    '立秋': '立秋暑氣未盡消。早晚略涼，留意換季補水與護膚。',
    '處暑': '處暑出暑秋風起。暑熱漸退，適合傍晚慢跑與賞夕陽。',
    '白露': '白露秋分一夜涼。日夜溫差加大，外出建議搭件薄外套。',
    '秋分': '秋分晝夜等長。氣候乾燥，適合多吃梨子、白木耳等潤燥食材。',
    '寒露': '寒露露水漸轉冷。氣溫明顯轉涼，早起活動先暖身。',
    '霜降': '霜降補冬先補霜。適合溫潤湯品與早點休息蓄力。',
    '立冬': '立冬補冬補嘴空。可適度溫補但避免過度油膩。',
    '小雪': '小雪風寒日漸短。傍晚入夜快，戶外運動建議改至日間。',
    '大雪': '大雪冬深宜藏精。注意手腳保暖與保持室內空氣流通。',
    '冬至': '冬至大如年。一年黑夜最長，吃湯圓團聚並注意保暖。',
    '小寒': '小寒大寒冷成團。晨間低溫，長輩起床宜放慢節奏。',
    '大寒': '大寒歲暮迎新春。適合開始年終大掃除與整理居家環境。',
  };

  static String seasonalNote(String? solarTerm, int lunarMonth) {
    if (solarTerm != null && _termNotes.containsKey(solarTerm)) {
      return _termNotes[solarTerm]!;
    }
    if (lunarMonth <= 3) return '春季時令：萬物萌發，適合安排踏青與清理居家通風。';
    if (lunarMonth <= 6) return '夏季時令：日照較長，記得防曬補水與維持清淡飲食。';
    if (lunarMonth <= 9) return '秋季時令：早晚轉涼乾燥，適合多喝溫水並搭薄外套。';
    return '冬季時令：日落較早，留意手腳保暖與規律作息。';
  }
}
