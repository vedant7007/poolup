import 'strings.dart';

const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

// Group G: live pool (ride now), safety, invite.
const Map<String, Map<AppLang, String>> extraG = {
  // ── live pool ──
  'h_missed_bus': {_en: 'Missed your bus? Find a car now', _te: 'బస్ మిస్ అయ్యారా? ఇప్పుడే కారు', _hi: 'बस छूट गई? अभी कार ढूंढें'},
  'h_sos_share': {_en: 'SOS, trip share, driver card', _te: 'SOS, ట్రిప్ షేర్, డ్రైవర్ కార్డ్', _hi: 'SOS, ट्रिप शेयर, ड्राइवर कार्ड'},
  'f_ride_now': {_en: 'Ride now', _te: 'ఇప్పుడే రైడ్', _hi: 'अभी राइड'},
  'f_missed_bus': {
    _en: 'Missed your bus? Ask drivers going your way right now.',
    _te: 'బస్ మిస్ అయ్యారా? ఇప్పుడు మీ దారిలో వెళ్తున్న డ్రైవర్లను అడగండి.',
    _hi: 'बस छूट गई? अभी आपके रास्ते जा रहे ड्राइवरों से पूछें।',
  },
  'f_from': {_en: 'From', _te: 'నుండి', _hi: 'कहाँ से'},
  'f_to': {_en: 'To', _te: 'వరకు', _hi: 'कहाँ तक'},
  'f_find_now': {
    _en: 'Find a ride now',
    _te: 'ఇప్పుడే రైడ్ వెతకండి',
    _hi: 'अभी राइड खोजें',
  },
  'f_searching': {
    _en: 'Looking for drivers on your route',
    _te: 'మీ దారిలో డ్రైవర్ల కోసం చూస్తున్నాం',
    _hi: 'आपके रास्ते पर ड्राइवर खोज रहे हैं',
  },
  'f_time_left': {
    _en: '{m} min left',
    _te: '{m} నిమిషాలు మిగిలాయి',
    _hi: '{m} मिनट बाकी',
  },
  'f_nearby': {
    _en: '{n} drivers can see your request',
    _te: '{n} డ్రైవర్లు మీ అభ్యర్థనను చూడగలరు',
    _hi: '{n} ड्राइवर आपका अनुरोध देख सकते हैं',
  },
  'f_accepted': {
    _en: 'Driver on the way',
    _te: 'డ్రైవర్ వస్తున్నారు',
    _hi: 'ड्राइवर आ रहे हैं',
  },
  'f_eta': {
    _en: 'Pickup in about {m} min',
    _te: 'సుమారు {m} నిమిషాల్లో పికప్',
    _hi: 'लगभग {m} मिनट में पिकअप',
  },
  'f_share_est': {
    _en: 'Your fuel cost share about Rs {x}',
    _te: 'మీ ఇంధన ఖర్చు వాటా సుమారు రూ. {x}',
    _hi: 'आपका ईंधन खर्च हिस्सा लगभग रु. {x}',
  },
  'f_expired': {
    _en: 'No driver this time',
    _te: 'ఈసారి డ్రైవర్ దొరకలేదు',
    _hi: 'इस बार ड्राइवर नहीं मिला',
  },
  'f_cancelled': {_en: 'Cancelled', _te: 'రద్దు చేశారు', _hi: 'रद्द किया'},
  'f_cancel': {
    _en: 'Cancel request',
    _te: 'అభ్యర్థన రద్దు',
    _hi: 'अनुरोध रद्द करें',
  },
  'f_try_again': {
    _en: 'Try again',
    _te: 'మళ్ళీ ప్రయత్నించండి',
    _hi: 'फिर कोशिश करें',
  },
  'f_transit': {
    _en: 'PUBLIC TRANSPORT (APPROXIMATE)',
    _te: 'ప్రజా రవాణా (సుమారు)',
    _hi: 'सार्वजनिक परिवहन (अनुमानित)',
  },
  'f_transit_mins': {
    _en: 'About {m} min, about Rs {x}',
    _te: 'సుమారు {m} నిమి, సుమారు రూ. {x}',
    _hi: 'लगभग {m} मिनट, लगभग रु. {x}',
  },
  'f_night_rule': {
    _en: 'After 9 PM only verified drivers are shown.',
    _te: 'రాత్రి 9 తర్వాత ధృవీకరించిన డ్రైవర్లు మాత్రమే కనిపిస్తారు.',
    _hi: 'रात 9 बजे के बाद केवल सत्यापित ड्राइवर दिखते हैं।',
  },
  'f_driver_requests': {
    _en: 'RIDERS WAITING ON YOUR ROUTE',
    _te: 'మీ దారిలో ఎదురుచూస్తున్న రైడర్లు',
    _hi: 'आपके रास्ते पर इंतज़ार कर रहे राइडर',
  },
  'f_none_waiting': {
    _en: 'No one is waiting on your route right now.',
    _te: 'ఇప్పుడు మీ దారిలో ఎవరూ ఎదురుచూడటం లేదు.',
    _hi: 'अभी आपके रास्ते पर कोई इंतज़ार नहीं कर रहा।',
  },
  'f_accept': {_en: 'Accept', _te: 'అంగీకరించు', _hi: 'स्वीकार करें'},
  'f_pickup_km': {
    _en: '{km} km from your route',
    _te: 'మీ దారి నుండి {km} కి.మీ',
    _hi: 'आपके रास्ते से {km} किमी',
  },
  // ── driver card ──
  'f_licence_ok': {
    _en: 'Licence verified',
    _te: 'లైసెన్స్ ధృవీకరించబడింది',
    _hi: 'लाइसेंस सत्यापित',
  },
  'f_org_ok': {
    _en: 'Org verified',
    _te: 'సంస్థ ధృవీకరించబడింది',
    _hi: 'संस्था सत्यापित',
  },
  'f_rides': {_en: '{n} rides', _te: '{n} రైడ్లు', _hi: '{n} राइड'},
  'f_safety_score': {
    _en: 'Safety score {n}',
    _te: 'భద్రతా స్కోరు {n}',
    _hi: 'सुरक्षा स्कोर {n}',
  },
  // ── safety ──
  'f_safety': {_en: 'Safety', _te: 'భద్రత', _hi: 'सुरक्षा'},
  'f_sos_hold': {
    _en: 'Hold for 2 seconds for SOS',
    _te: 'SOS కోసం 2 సెకన్లు నొక్కి ఉంచండి',
    _hi: 'SOS के लिए 2 सेकंड दबाए रखें',
  },
  'f_sos_sent': {
    _en: 'SOS recorded. Call for help below.',
    _te: 'SOS నమోదైంది. క్రింద సహాయం కోసం కాల్ చేయండి.',
    _hi: 'SOS दर्ज हुआ। नीचे मदद के लिए कॉल करें।',
  },
  'f_no_trip': {
    _en: 'SOS works during a live ride. Helplines are always here.',
    _te:
        'SOS లైవ్ రైడ్ సమయంలో పనిచేస్తుంది. హెల్ప్‌లైన్లు ఎప్పుడూ ఇక్కడ ఉంటాయి.',
    _hi: 'SOS लाइव राइड के दौरान काम करता है। हेल्पलाइन हमेशा यहाँ हैं।',
  },
  'f_helplines': {_en: 'HELPLINES', _te: 'హెల్ప్‌లైన్లు', _hi: 'हेल्पलाइन'},
  'f_call': {_en: 'Call', _te: 'కాల్', _hi: 'कॉल'},
  'f_contacts': {
    _en: 'EMERGENCY CONTACTS',
    _te: 'అత్యవసర సంప్రదింపులు',
    _hi: 'आपातकालीन संपर्क',
  },
  'f_contacts_hint': {
    _en: 'Up to 3 people. They are shown to you in an SOS.',
    _te: 'గరిష్టంగా 3 మంది. SOS లో వారు మీకు కనిపిస్తారు.',
    _hi: 'अधिकतम 3 लोग। SOS में वे आपको दिखेंगे।',
  },
  'f_add_contact': {
    _en: 'Add contact',
    _te: 'సంప్రదింపు జోడించు',
    _hi: 'संपर्क जोड़ें',
  },
  'f_name': {_en: 'Name', _te: 'పేరు', _hi: 'नाम'},
  'f_phone': {_en: 'Mobile number', _te: 'మొబైల్ నంబర్', _hi: 'मोबाइल नंबर'},
  'f_relation': {
    _en: 'Relation (optional)',
    _te: 'సంబంధం (ఐచ్ఛికం)',
    _hi: 'रिश्ता (वैकल्पिक)',
  },
  'f_save': {_en: 'Save', _te: 'సేవ్', _hi: 'सेव करें'},
  'f_remove': {_en: 'Remove', _te: 'తొలగించు', _hi: 'हटाएँ'},
  'f_share_trip': {
    _en: 'Share live trip',
    _te: 'లైవ్ ట్రిప్ షేర్ చేయండి',
    _hi: 'लाइव ट्रिप शेयर करें',
  },
  'f_share_trip_text': {
    _en: 'Follow my PoolUp trip: {url}',
    _te: 'నా PoolUp ట్రిప్‌ను అనుసరించండి: {url}',
    _hi: 'मेरी PoolUp ट्रिप देखें: {url}',
  },
  // ── invite ──
  'f_invite': {
    _en: 'Invite friends',
    _te: 'స్నేహితులను ఆహ్వానించండి',
    _hi: 'दोस्तों को बुलाएँ',
  },
  'f_your_code': {_en: 'YOUR CODE', _te: 'మీ కోడ్', _hi: 'आपका कोड'},
  'f_both_get': {
    _en: 'You both get {n} PoolPoints when they finish a ride.',
    _te: 'వారు ఒక రైడ్ పూర్తి చేసినప్పుడు మీ ఇద్దరికీ {n} PoolPoints.',
    _hi: 'उनकी पहली राइड पूरी होने पर दोनों को {n} PoolPoints।',
  },
  'f_first_free': {
    _en: 'Their first ride: the fuel share is on PoolUp.',
    _te: 'వారి మొదటి రైడ్: ఇంధన వాటా PoolUp భరిస్తుంది.',
    _hi: 'उनकी पहली राइड: ईंधन हिस्सा PoolUp देगा।',
  },
  'f_progress': {
    _en: '{n} of {goal} friends joined',
    _te: '{goal} లో {n} స్నేహితులు చేరారు',
    _hi: '{goal} में से {n} दोस्त जुड़े',
  },
  'f_share_invite': {
    _en: 'Share invite',
    _te: 'ఆహ్వానం షేర్ చేయండి',
    _hi: 'न्योता शेयर करें',
  },
  'f_copied': {_en: 'Copied', _te: 'కాపీ అయింది', _hi: 'कॉपी हुआ'},
  'f_load_failed': {
    _en: "Couldn't load. Pull to retry.",
    _te: 'లోడ్ కాలేదు. మళ్ళీ ప్రయత్నించడానికి లాగండి.',
    _hi: 'लोड नहीं हुआ। दोबारा कोशिश के लिए खींचें।',
  },
};
