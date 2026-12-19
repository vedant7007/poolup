import 'strings.dart';

const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

// Group I: scheduled trips (one-time future pools).
const Map<String, Map<AppLang, String>> extraI = {
  'i_schedule': {_en: 'Schedule', _te: 'షెడ్యూల్', _hi: 'शेड्यूल'},
  'i_schedule_title': {
    _en: 'Schedule a trip',
    _te: 'ట్రిప్ షెడ్యూల్ చేయండి',
    _hi: 'ट्रिप शेड्यूल करें',
  },
  'i_schedule_tile': {
    _en: 'Planning ahead? Schedule a trip',
    _te: 'ముందే ప్లాన్ చేస్తున్నారా? ట్రిప్ షెడ్యూల్ చేయండి',
    _hi: 'पहले से प्लान? ट्रिप शेड्यूल करें',
  },
  'i_schedule_tile_sub': {
    _en: 'Airport, weekend, exam day: pick a date and time',
    _te: 'ఎయిర్‌పోర్ట్, వీకెండ్, పరీక్ష రోజు: తేదీ, సమయం ఎంచుకోండి',
    _hi: 'एयरपोर्ट, वीकेंड, परीक्षा का दिन: तारीख और समय चुनें',
  },
  'i_schedule_intro': {
    _en:
        'One trip on one day. We match you with people going the same way that day.',
    _te:
        'ఒక రోజు, ఒక ట్రిప్. ఆ రోజు అదే దారిలో వెళ్లేవారితో మిమ్మల్ని జత చేస్తాం.',
    _hi: 'एक दिन, एक ट्रिप। उस दिन उसी रास्ते जाने वालों से आपको मिलाएंगे।',
  },
  'i_need_seat': {
    _en: 'I need a seat',
    _te: 'నాకు సీటు కావాలి',
    _hi: 'मुझे सीट चाहिए',
  },
  'i_offer_seats': {
    _en: 'I am driving',
    _te: 'నేను డ్రైవ్ చేస్తున్నాను',
    _hi: 'मैं गाड़ी चला रहा हूँ',
  },
  'i_date': {_en: 'Date', _te: 'తేదీ', _hi: 'तारीख'},
  'i_time': {_en: 'Leaving at', _te: 'బయలుదేరే సమయం', _hi: 'निकलने का समय'},
  'i_seats': {_en: 'Free seats', _te: 'ఖాళీ సీట్లు', _hi: 'खाली सीटें'},
  'i_save_trip': {
    _en: 'Schedule trip',
    _te: 'ట్రిప్ షెడ్యూల్ చేయండి',
    _hi: 'ट्रिप शेड्यूल करें',
  },
  'i_upcoming': {
    _en: 'UPCOMING TRIPS',
    _te: 'రాబోయే ట్రిప్‌లు',
    _hi: 'आने वाली ट्रिप',
  },
  'i_none': {
    _en: 'No trips scheduled yet. Add one above.',
    _te: 'ఇంకా ట్రిప్‌లు లేవు. పైన జోడించండి.',
    _hi: 'अभी कोई ट्रिप नहीं। ऊपर जोड़ें।',
  },
  'i_driving': {_en: 'Driving', _te: 'డ్రైవింగ్', _hi: 'ड्राइविंग'},
  'i_riding': {_en: 'Need a seat', _te: 'సీటు కావాలి', _hi: 'सीट चाहिए'},
  'i_seats_left': {
    _en: '{n} seats left',
    _te: '{n} సీట్లు మిగిలాయి',
    _hi: '{n} सीटें बाकी',
  },
  'i_matches': {_en: 'Matches', _te: 'మ్యాచ్‌లు', _hi: 'मैच'},
  'i_no_matches': {
    _en: 'No one on this route that day yet. We will keep looking.',
    _te: 'ఆ రోజు ఈ దారిలో ఇంకా ఎవరూ లేరు. వెతుకుతూనే ఉంటాం.',
    _hi: 'उस दिन इस रास्ते पर अभी कोई नहीं। हम ढूंढते रहेंगे।',
  },
  'i_match_line': {
    _en: 'Leaves {time}, pickup {km} km away, about Rs {x} cost-share',
    _te: '{time}కి బయలుదేరుతారు, పికప్ {km} కి.మీ., సుమారు Rs {x} ఖర్చు పంపకం',
    _hi: '{time} निकलते हैं, पिकअप {km} किमी, लगभग Rs {x} खर्च बँटवारा',
  },
  'i_request': {_en: 'Request', _te: 'అభ్యర్థించండి', _hi: 'अनुरोध करें'},
  'i_requested': {_en: 'Requested', _te: 'అభ్యర్థించారు', _hi: 'अनुरोध भेजा'},
  'i_accept': {_en: 'Accept', _te: 'అంగీకరించండి', _hi: 'स्वीकार करें'},
  'i_decline': {_en: 'Decline', _te: 'తిరస్కరించండి', _hi: 'मना करें'},
  'i_wants_to_join': {
    _en: '{name} wants to pool with you',
    _te: '{name} మీతో పూల్ చేయాలనుకుంటున్నారు',
    _hi: '{name} आपके साथ पूल करना चाहते हैं',
  },
  'i_you_asked': {
    _en: 'You asked {name}',
    _te: 'మీరు {name}ని అడిగారు',
    _hi: 'आपने {name} से पूछा',
  },
  'i_status_pending': {_en: 'Waiting', _te: 'వేచి ఉంది', _hi: 'इंतज़ार'},
  'i_status_accepted': {
    _en: 'Confirmed',
    _te: 'నిర్ధారించబడింది',
    _hi: 'पक्का',
  },
  'i_status_declined': {_en: 'Declined', _te: 'తిరస్కరించారు', _hi: 'मना किया'},
  'i_cancel_trip': {
    _en: 'Cancel trip',
    _te: 'ట్రిప్ రద్దు',
    _hi: 'ट्रिप रद्द करें',
  },
  'i_saved': {
    _en: 'Trip scheduled',
    _te: 'ట్రిప్ షెడ్యూల్ అయింది',
    _hi: 'ट्रिप शेड्यूल हो गई',
  },
  'i_same_place': {
    _en: 'Pick different start and end points',
    _te: 'వేర్వేరు ప్రారంభ, ముగింపు ప్రదేశాలు ఎంచుకోండి',
    _hi: 'अलग शुरुआत और मंज़िल चुनें',
  },
  'i_need_vehicle': {
    _en: 'Add a bike or car in your profile to offer seats',
    _te: 'సీట్లు ఇవ్వడానికి ప్రొఫైల్‌లో బైక్ లేదా కారు జోడించండి',
    _hi: 'सीटें देने के लिए प्रोफ़ाइल में बाइक या कार जोड़ें',
  },
  'i_driving_now': {
    _en: 'I am driving now',
    _te: 'నేను ఇప్పుడు డ్రైవ్ చేస్తున్నాను',
    _hi: 'मैं अभी गाड़ी चला रहा हूँ',
  },
  'i_driving_now_sub': {
    _en: 'For the next hour, see riders waiting on your route',
    _te: 'తర్వాతి గంట, మీ దారిలో వేచి ఉన్న రైడర్లను చూడండి',
    _hi: 'अगले एक घंटे, अपने रास्ते पर इंतज़ार कर रहे राइडर देखें',
  },
  'i_no_waiting': {
    _en: 'No one is waiting on your route right now.',
    _te: 'ఇప్పుడు మీ దారిలో ఎవరూ వేచి లేరు.',
    _hi: 'अभी आपके रास्ते पर कोई इंतज़ार नहीं कर रहा।',
  },
};
