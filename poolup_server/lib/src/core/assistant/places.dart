/// Hyderabad place names the assistant understands, with spoken variants
/// in English, Hindi and Telugu. Pure data and lookups, unit tested.
library;

class Place {
  final String label;
  final double lat;
  final double lng;

  /// Other ways people say or write it (lowercase, any script).
  final List<String> aliases;
  const Place(this.label, this.lat, this.lng, [this.aliases = const []]);
}

/// A resolved location: a known place, the rider's home or work, or the
/// current GPS position.
class ResolvedPlace {
  final String label;
  final double lat;
  final double lng;
  const ResolvedPlace(this.label, this.lat, this.lng);

  Map<String, dynamic> toJson() => {'label': label};
}

class Places {
  /// Same coordinates as the app's place picker and the demo seed, plus
  /// common landmarks. Approximate centres, fine for 3 km matching.
  static const all = <Place>[
    Place('CMR Technical Campus, Kandlakoya', 17.5946, 78.4875, [
      'cmrtc',
      'cmr',
      'cmr college',
      'cmr technical campus',
      'सीएमआर',
      'సీఎంఆర్',
    ]),
    Place('Kandlakoya', 17.5990, 78.4890, ['kandlakoya', 'కండ్లకోయ']),
    Place('HITEC City', 17.4435, 78.3772, [
      'hitec city',
      'hitech city',
      'hi tech city',
      'hitec',
      'cyber towers',
      'हाईटेक सिटी',
      'हाइटेक सिटी',
      'హైటెక్ సిటీ',
    ]),
    Place('Raidurg', 17.4430, 78.3770, ['raidurg', 'raidurgam', 'రాయదుర్గం']),
    Place('Gachibowli', 17.4401, 78.3489, [
      'gachibowli',
      'gachibowli stadium',
      'गचीबोवली',
      'गाचीबोवली',
      'గచ్చిబౌలి',
    ]),
    Place('Kondapur', 17.4647, 78.3639, ['kondapur', 'कोंडापुर', 'కొండాపూర్']),
    Place('Madhapur', 17.4483, 78.3915, ['madhapur', 'माधापुर', 'మాదాపూర్']),
    Place('Financial District', 17.4156, 78.3426, [
      'financial district',
      'nanakramguda',
      'fd',
      'फाइनेंशियल डिस्ट्रिक्ट',
      'ఫైనాన్షియల్ డిస్ట్రిక్ట్',
    ]),
    Place('Ameerpet', 17.4375, 78.4483, ['ameerpet', 'अमीरपेट', 'అమీర్‌పేట్']),
    Place('Secunderabad', 17.4399, 78.4983, [
      'secunderabad',
      'secunderabad station',
      'sikandrabad',
      'सिकंदराबाद',
      'సికింద్రాబాద్',
    ]),
    Place('Kukatpally', 17.4849, 78.4138, [
      'kukatpally',
      'kphb',
      'कुकटपल्ली',
      'కూకట్‌పల్లి',
      'కూకట్పల్లి',
    ]),
    Place('Miyapur', 17.4969, 78.3578, ['miyapur', 'मियापुर', 'మియాపూర్']),
    Place('Kompally', 17.5406, 78.4867, ['kompally', 'कोमपल्ली', 'కొంపల్లి']),
    Place('Kompally X Roads', 17.5370, 78.4840, [
      'kompally x roads',
      'kompally cross roads',
      'kompally crossroads',
    ]),
    Place('Medchal', 17.6297, 78.4814, ['medchal', 'मेडचल', 'మేడ్చల్']),
    Place('Pet Basheerabad', 17.5297, 78.4797, [
      'pet basheerabad',
      'petbasheerabad',
      'basheerabad',
    ]),
    Place('Dulapally', 17.5450, 78.4620, ['dulapally', 'దూలపల్లి']),
    Place('Vasavi College', 17.3846, 78.3843, [
      'vasavi',
      'vasavi college',
      'ibrahimbagh',
    ]),
    Place('RGIA Airport', 17.2403, 78.4294, [
      'airport',
      'rgia',
      'shamshabad',
      'shamshabad airport',
      'hyderabad airport',
      'एयरपोर्ट',
      'हवाई अड्डा',
      'ఎయిర్‌పోర్ట్',
      'ఎయిర్పోర్ట్',
      'విమానాశ్రయం',
    ]),
    Place('Charminar', 17.3616, 78.4747, [
      'charminar',
      'चारमीनार',
      'చార్మినార్',
    ]),
    Place('Banjara Hills', 17.4156, 78.4347, [
      'banjara hills',
      'బంజారా హిల్స్',
    ]),
    Place('Jubilee Hills', 17.4326, 78.4071, [
      'jubilee hills',
      'జూబ్లీ హిల్స్',
    ]),
    Place('Begumpet', 17.4447, 78.4664, ['begumpet', 'బేగంపేట']),
    Place('Paradise', 17.4430, 78.4870, ['paradise', 'paradise circle']),
    Place('Balanagar', 17.4773, 78.4248, ['balanagar', 'బాలానగర్']),
    Place('Jeedimetla', 17.5100, 78.4560, ['jeedimetla', 'జీడిమెట్ల']),
    Place('JNTU', 17.4930, 78.3916, ['jntu', 'jntuh', 'jntu college']),
    Place('Nizampet', 17.5140, 78.3850, ['nizampet', 'నిజాంపేట']),
    Place('Bachupally', 17.5440, 78.3640, ['bachupally', 'బాచుపల్లి']),
    Place('Lingampally', 17.4930, 78.3170, ['lingampally', 'లింగంపల్లి']),
    Place('Narsingi', 17.3880, 78.3540, ['narsingi', 'నార్సింగి']),
    Place('Manikonda', 17.4050, 78.3860, ['manikonda', 'మణికొండ']),
    Place('Kokapet', 17.3960, 78.3350, ['kokapet', 'కోకాపేట']),
    Place('Mehdipatnam', 17.3950, 78.4400, ['mehdipatnam', 'మెహదీపట్నం']),
    Place('Koti', 17.3850, 78.4867, ['koti', 'कोटी', 'కోఠి']),
    Place('Abids', 17.3920, 78.4760, ['abids', 'nampally', 'అబిడ్స్']),
    Place('Dilsukhnagar', 17.3688, 78.5247, ['dilsukhnagar', 'దిల్‌సుఖ్‌నగర్']),
    Place('LB Nagar', 17.3457, 78.5522, [
      'lb nagar',
      'l b nagar',
      'ఎల్బీ నగర్',
    ]),
    Place('Uppal', 17.4058, 78.5591, ['uppal', 'उप्पल', 'ఉప్పల్']),
    Place('Tarnaka', 17.4270, 78.5390, ['tarnaka', 'తార్నాక']),
  ];

  static const _homeWords = {
    'home',
    'my home',
    'house',
    'my house',
    'ghar',
    'mera ghar',
    'घर',
    'मेरा घर',
    'illu',
    'intiki',
    'maa illu',
    'ఇల్లు',
    'ఇంటికి',
    'ఇంటి',
  };

  static const _workWords = {
    'work',
    'office',
    'my office',
    'college',
    'my college',
    'daftar',
    'ऑफिस',
    'दफ्तर',
    'कॉलेज',
    'ఆఫీస్',
    'కాలేజీ',
  };

  static const _hereWords = {
    'here',
    'current location',
    'my location',
    'where i am',
    'yahan',
    'yaha',
    'यहाँ',
    'यहां',
    'ikkada',
    'ఇక్కడ',
    'gps',
  };

  /// Lowercase, punctuation stripped, spaces collapsed. Keeps letters of
  /// every script so Hindi and Telugu names survive.
  static String norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[.,!?;:()"\x27\-_/]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// The known place for [query], or null. Exact label or alias first,
  /// then containment either way (so "near Kompally bus stop" works).
  static Place? find(String query) {
    final q = norm(query);
    if (q.isEmpty) return null;
    for (final p in all) {
      if (norm(p.label) == q || p.aliases.contains(q)) return p;
    }
    Place? best;
    var bestLen = 0;
    for (final p in all) {
      for (final name in [norm(p.label), ...p.aliases]) {
        if (name.length < 3) continue;
        final hit = q.contains(name) || (q.length >= 4 && name.contains(q));
        if (hit && name.length > bestLen) {
          best = p;
          bestLen = name.length;
        }
      }
    }
    return best;
  }

  static bool isHome(String q) => _homeWords.contains(norm(q));
  static bool isWork(String q) => _workWords.contains(norm(q));
  static bool isHere(String q) => _hereWords.contains(norm(q));

  /// Resolves what the user said to coordinates: "home", "office",
  /// "current location", a known place, or the rider's saved home or work
  /// label typed out. Null when unknown.
  static ResolvedPlace? resolve(
    String? query, {
    String? homeLabel,
    double? homeLat,
    double? homeLng,
    String? workLabel,
    double? workLat,
    double? workLng,
    double? lat,
    double? lng,
  }) {
    if (query == null || query.trim().isEmpty) return null;
    final q = norm(query);
    final hasHome = homeLat != null && homeLng != null;
    final hasWork = workLat != null && workLng != null;
    if (isHere(q)) {
      if (lat == null || lng == null) return null;
      return ResolvedPlace('Current location', lat, lng);
    }
    if (isHome(q) || (hasHome && homeLabel != null && norm(homeLabel) == q)) {
      return hasHome
          ? ResolvedPlace(homeLabel ?? 'Home', homeLat, homeLng)
          : null;
    }
    if (isWork(q) || (hasWork && workLabel != null && norm(workLabel) == q)) {
      return hasWork
          ? ResolvedPlace(workLabel ?? 'Work', workLat, workLng)
          : null;
    }
    final p = find(q);
    if (p != null) return ResolvedPlace(p.label, p.lat, p.lng);
    return null;
  }

  static List<String> labels() => [for (final p in all) p.label];
}
