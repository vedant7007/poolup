import 'strings.dart';

const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

// Group J: driver live trip and speed monitor.
const Map<String, Map<AppLang, String>> extraJ = {
  'j_pickup_title': {
    _en: 'Pick up {n}',
    _te: '{n} ని ఎక్కించుకోండి',
    _hi: '{n} को पिकअप करें',
  },
  'j_pickup_sub': {
    _en: 'You accepted this ride. The rider can see your card and ETA.',
    _te: 'మీరు ఈ రైడ్ అంగీకరించారు. రైడర్ మీ కార్డ్, ETA చూడగలరు.',
    _hi: 'आपने यह राइड स्वीकार की। राइडर आपका कार्ड और ETA देख सकता है।',
  },
  'j_rider_waiting': {
    _en: 'Rider waiting for you',
    _te: 'రైడర్ మీ కోసం ఎదురుచూస్తున్నారు',
    _hi: 'राइडर आपका इंतज़ार कर रहा है',
  },
  'j_complete': {
    _en: 'Trip complete',
    _te: 'ట్రిప్ పూర్తయింది',
    _hi: 'ट्रिप पूरी हुई',
  },
  'j_completed': {
    _en: 'Trip completed. Thanks for pooling.',
    _te: 'ట్రిప్ పూర్తయింది. పూలింగ్ చేసినందుకు ధన్యవాదాలు.',
    _hi: 'ट्रिप पूरी हुई। पूलिंग के लिए धन्यवाद।',
  },
  'j_speed_title': {
    _en: 'Speed monitor',
    _te: 'స్పీడ్ మానిటర్',
    _hi: 'स्पीड मॉनिटर',
  },
  'j_speed_sub': {
    _en: 'Over 80 km/h for 10 seconds counts as an overspeed event.',
    _te: '10 సెకన్ల పాటు 80 km/h మించితే ఓవర్‌స్పీడ్‌గా లెక్కిస్తారు.',
    _hi: '10 सेकंड तक 80 km/h से ज़्यादा होने पर ओवरस्पीड गिना जाता है।',
  },
  'j_speed_start': {
    _en: 'Start with GPS',
    _te: 'GPS తో ప్రారంభించండి',
    _hi: 'GPS से शुरू करें',
  },
  'j_speed_stop': {_en: 'Stop', _te: 'ఆపండి', _hi: 'रोकें'},
  'j_speed_demo': {
    _en: 'Demo: simulate speed',
    _te: 'డెమో: స్పీడ్ అనుకరించండి',
    _hi: 'डेमो: स्पीड सिम्युलेट करें',
  },
  'j_speed_ok': {
    _en: 'Within the limit',
    _te: 'పరిమితిలోనే ఉంది',
    _hi: 'सीमा के अंदर',
  },
  'j_speed_alert': {
    _en: 'Slow down. Over 80 km/h.',
    _te: 'వేగం తగ్గించండి. 80 km/h మించింది.',
    _hi: 'धीरे चलाएं। 80 km/h से ज़्यादा।',
  },
  'j_speed_events': {
    _en: 'Overspeed events: {n} · Max {m} km/h',
    _te: 'ఓవర్‌స్పీడ్: {n} · గరిష్టం {m} km/h',
    _hi: 'ओवरस्पीड: {n} · अधिकतम {m} km/h',
  },
  'j_gps_off': {
    _en: 'Location is off or not allowed. Use the demo slider.',
    _te: 'లొకేషన్ ఆఫ్‌లో ఉంది లేదా అనుమతి లేదు. డెమో స్లైడర్ వాడండి.',
    _hi: 'लोकेशन बंद है या अनुमति नहीं है। डेमो स्लाइडर इस्तेमाल करें।',
  },
};
