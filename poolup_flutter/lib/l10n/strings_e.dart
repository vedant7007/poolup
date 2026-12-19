import 'strings.dart';

const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

// Extra keys (group E: matches / crew / payments). Same shape as _s in strings.dart.
const Map<String, Map<AppLang, String>> extraE = {
  // ── matches ──
  'e_err_matches': {
    _en: "Couldn't load your matches.",
    _te: 'మీ మ్యాచ్‌లు లోడ్ కాలేదు.',
    _hi: 'आपके मैच लोड नहीं हुए।',
  },
  'e_join_sent': {
    _en: 'Join request sent to {name}',
    _te: '{name}కి చేరిక అభ్యర్థన పంపాం',
    _hi: '{name} को जुड़ने का अनुरोध भेजा गया',
  },
  'e_invite_sent': {
    _en: 'Invite sent to {name}',
    _te: '{name}కి ఆహ్వానం పంపాం',
    _hi: '{name} को न्योता भेजा गया',
  },
  'e_action_failed': {
    _en: 'Action failed. Please try again.',
    _te: 'చర్య విఫలమైంది. మళ్ళీ ప్రయత్నించండి.',
    _hi: 'कार्रवाई नहीं हो सकी। फिर से कोशिश करें।',
  },
  'e_best_matches': {
    _en: 'Best matches',
    _te: 'ఉత్తమ మ్యాచ్‌లు',
    _hi: 'बेहतरीन मैच',
  },
  'e_open_crew': {_en: 'Open crew', _te: 'క్రూ తెరవండి', _hi: 'क्रू खोलें'},
  'e_no_matches': {
    _en: 'No matches yet',
    _te: 'ఇంకా మ్యాచ్‌లు లేవు',
    _hi: 'अभी कोई मैच नहीं',
  },
  'e_no_matches_body': {
    _en: 'Widen your time window to see more riders.',
    _te: 'మరిన్ని రైడర్లను చూడటానికి మీ సమయ పరిధిని పెంచండి.',
    _hi: 'ज़्यादा राइडर्स देखने के लिए अपना समय दायरा बढ़ाएं।',
  },
  'e_try_45': {
    _en: 'Try ±45 minutes',
    _te: '±45 నిమిషాలు ప్రయత్నించండి',
    _hi: '±45 मिनट आज़माएं',
  },
  'e_verified_commuter': {
    _en: 'Verified commuter',
    _te: 'ధృవీకరించిన ప్రయాణికుడు',
    _hi: 'सत्यापित यात्री',
  },
  'e_per_ride': {_en: 'per ride', _te: 'ఒక్కో రైడ్‌కి', _hi: 'प्रति राइड'},
  'e_pickup_km': {
    _en: 'Pickup {km} km',
    _te: 'పికప్ {km} కి.మీ',
    _hi: 'पिकअप {km} किमी',
  },
  'e_drop_km': {
    _en: 'Drop {km} km',
    _te: 'డ్రాప్ {km} కి.మీ',
    _hi: 'ड्रॉप {km} किमी',
  },
  'e_pm_min': {_en: '±{n} min', _te: '±{n} ని', _hi: '±{n} मिनट'},
  'e_hide_details': {
    _en: 'Hide details',
    _te: 'వివరాలు దాచండి',
    _hi: 'जानकारी छिपाएं',
  },
  'e_why_match': {
    _en: 'Why this match',
    _te: 'ఈ మ్యాచ్ ఎందుకు',
    _hi: 'यह मैच क्यों',
  },
  'e_requested': {_en: 'Requested', _te: 'అభ్యర్థించారు', _hi: 'अनुरोध भेजा'},
  'e_request_join': {
    _en: 'Request to join',
    _te: 'చేరడానికి అభ్యర్థించండి',
    _hi: 'जुड़ने का अनुरोध',
  },
  'e_invite': {_en: 'Invite', _te: 'ఆహ్వానించండి', _hi: 'न्योता दें'},
  'e_mon_fri': {_en: 'Mon–Fri', _te: 'సోమ–శుక్ర', _hi: 'सोम–शुक्र'},
  'e_day_initials': {
    _en: 'M,T,W,T,F,S,S',
    _te: 'సో,మం,బు,గు,శు,శ,ఆ',
    _hi: 'सो,मं,बु,गु,शु,श,र',
  },
  'e_score_sem': {
    _en: 'Match score {n} percent',
    _te: 'మ్యాచ్ స్కోర్ {n} శాతం',
    _hi: 'मैच स्कोर {n} प्रतिशत',
  },
  'e_match_dna': {_en: 'MATCH DNA', _te: 'మ్యాచ్ DNA', _hi: 'मैच DNA'},
  'e_overall': {_en: '{n}% overall', _te: 'మొత్తం {n}%', _hi: 'कुल {n}%'},
  'e_pickup_distance': {
    _en: 'Pickup distance',
    _te: 'పికప్ దూరం',
    _hi: 'पिकअप दूरी',
  },
  'e_drop_distance': {
    _en: 'Drop distance',
    _te: 'డ్రాప్ దూరం',
    _hi: 'ड्रॉप दूरी',
  },
  'e_departure_time': {
    _en: 'Departure time',
    _te: 'బయలుదేరే సమయం',
    _hi: 'निकलने का समय',
  },
  'e_shared_days': {_en: 'Shared days', _te: 'ఉమ్మడి రోజులు', _hi: 'साझा दिन'},
  'e_same_org': {_en: 'Same org', _te: 'ఒకే సంస్థ', _hi: 'एक ही संस्था'},
  'e_reliability': {_en: 'Reliability', _te: 'విశ్వసనీయత', _hi: 'भरोसा'},

  // ── crew ──
  'e_err_crew': {
    _en: "Couldn't load crew details.",
    _te: 'క్రూ వివరాలు లోడ్ కాలేదు.',
    _hi: 'क्रू की जानकारी लोड नहीं हुई।',
  },
  'e_leave_crew_q': {
    _en: 'Leave crew?',
    _te: 'క్రూ నుండి వెళ్ళిపోతారా?',
    _hi: 'क्रू छोड़ें?',
  },
  'e_leave_crew_body': {
    _en: 'Leaving your commute crew will end your shared crew streak.',
    _te: 'మీ కమ్యూట్ క్రూని వదిలితే మీ ఉమ్మడి క్రూ స్ట్రీక్ ముగుస్తుంది.',
    _hi: 'कम्यूट क्रू छोड़ने से आपकी साझा क्रू स्ट्रीक खत्म हो जाएगी।',
  },
  'e_leave_crew': {
    _en: 'Leave crew',
    _te: 'క్రూ వదిలేయండి',
    _hi: 'क्रू छोड़ें',
  },
  'e_rider_accepted': {
    _en: 'Rider accepted',
    _te: 'రైడర్‌ను అంగీకరించాం',
    _hi: 'राइडर स्वीकार किया',
  },
  'e_request_rejected': {
    _en: 'Request rejected',
    _te: 'అభ్యర్థన తిరస్కరించాం',
    _hi: 'अनुरोध अस्वीकार किया',
  },
  'e_commute_crew': {
    _en: 'Commute crew',
    _te: 'కమ్యూట్ క్రూ',
    _hi: 'कम्यूट क्रू',
  },
  'e_requests': {_en: 'Requests', _te: 'అభ్యర్థనలు', _hi: 'अनुरोध'},
  'e_no_crew': {
    _en: 'No active crew',
    _te: 'యాక్టివ్ క్రూ లేదు',
    _hi: 'कोई सक्रिय क्रू नहीं',
  },
  'e_no_crew_body': {
    _en: 'Find a crew on your daily route.',
    _te: 'మీ రోజువారీ రూట్‌లో క్రూని కనుగొనండి.',
    _hi: 'अपने रोज़ के रूट पर क्रू ढूंढें।',
  },
  'e_find_matches': {
    _en: 'Find matches',
    _te: 'మ్యాచ్‌లు కనుగొనండి',
    _hi: 'मैच ढूंढें',
  },
  'e_crew_members': {
    _en: 'Crew members',
    _te: 'క్రూ సభ్యులు',
    _hi: 'क्रू सदस्य',
  },
  'e_pending_requests': {
    _en: 'Pending requests',
    _te: 'పెండింగ్ అభ్యర్థనలు',
    _hi: 'बाकी अनुरोध',
  },
  'e_day_streak': {
    _en: '{n}-day streak',
    _te: '{n} రోజుల స్ట్రీక్',
    _hi: '{n} दिन की स्ट्रीक',
  },
  'e_crew_schedule': {
    _en: '8:30 AM · Mon–Fri · Best streak {n} days',
    _te: 'ఉ. 8:30 · సోమ–శుక్ర · ఉత్తమ స్ట్రీక్ {n} రోజులు',
    _hi: 'सुबह 8:30 · सोम–शुक्र · बेस्ट स्ट्रीक {n} दिन',
  },
  'e_open_todays_ride': {
    _en: "Open today's ride",
    _te: 'ఈరోజు రైడ్ తెరవండి',
    _hi: 'आज की राइड खोलें',
  },
  'e_member_line': {
    _en: 'Reliability {r}/100 · {n}-day streak',
    _te: 'విశ్వసనీయత {r}/100 · {n} రోజుల స్ట్రీక్',
    _hi: 'भरोसा {r}/100 · {n} दिन की स्ट्रीक',
  },
  'e_rider': {_en: 'Rider', _te: 'రైడర్', _hi: 'राइडर'},
  'e_request_line': {
    _en: '{org} · Reliability {r}',
    _te: '{org} · విశ్వసనీయత {r}',
    _hi: '{org} · भरोसा {r}',
  },
  'e_decline': {_en: 'Decline', _te: 'తిరస్కరించండి', _hi: 'मना करें'},
  'e_accept': {_en: 'Accept', _te: 'అంగీకరించండి', _hi: 'स्वीकारें'},

  // ── payments ──
  'e_accept_dispute_q': {
    _en: 'Accept dispute?',
    _te: 'వివాదాన్ని అంగీకరిస్తారా?',
    _hi: 'शिकायत स्वीकार करें?',
  },
  'e_reject_dispute_q': {
    _en: 'Reject dispute?',
    _te: 'వివాదాన్ని తిరస్కరిస్తారా?',
    _hi: 'शिकायत अस्वीकार करें?',
  },
  'e_accept_dispute_body': {
    _en: 'The server will recalculate the ride split.',
    _te: 'సర్వర్ రైడ్ విభజనను మళ్ళీ లెక్కిస్తుంది.',
    _hi: 'सर्वर राइड का बँटवारा दोबारा निकालेगा।',
  },
  'e_reject_dispute_body': {
    _en: 'The dispute will be marked rejected.',
    _te: 'వివాదం తిరస్కరించినట్లు గుర్తించబడుతుంది.',
    _hi: 'शिकायत को अस्वीकृत माना जाएगा।',
  },
  'e_reject': {_en: 'Reject', _te: 'తిరస్కరించండి', _hi: 'अस्वीकारें'},
  'e_dispute_accepted': {
    _en: 'Dispute accepted',
    _te: 'వివాదం అంగీకరించాం',
    _hi: 'शिकायत स्वीकार की',
  },
  'e_dispute_rejected': {
    _en: 'Dispute rejected',
    _te: 'వివాదం తిరస్కరించాం',
    _hi: 'शिकायत अस्वीकार की',
  },
  'e_to_pay': {_en: 'To pay', _te: 'చెల్లించాల్సినవి', _hi: 'देना है'},
  'e_to_receive': {_en: 'To receive', _te: 'రావాల్సినవి', _hi: 'मिलना है'},
  'e_disputes': {_en: 'Disputes', _te: 'వివాదాలు', _hi: 'शिकायतें'},
  'e_err_payments': {
    _en: "Couldn't load payments",
    _te: 'చెల్లింపులు లోడ్ కాలేదు',
    _hi: 'पेमेंट्स लोड नहीं हुए',
  },
  'e_all_settled': {
    _en: "You're all settled up",
    _te: 'మీ లెక్కలన్నీ సరిపోయాయి',
    _hi: 'आपका सब हिसाब साफ़ है',
  },
  'e_no_to_pay': {
    _en: 'No pending ride splits to pay.',
    _te: 'చెల్లించాల్సిన రైడ్ విభజనలు లేవు.',
    _hi: 'चुकाने के लिए कोई राइड बँटवारा बाकी नहीं।',
  },
  'e_err_receivables': {
    _en: "Couldn't load receivables",
    _te: 'రావాల్సినవి లోడ్ కాలేదు',
    _hi: 'मिलने वाली रकम लोड नहीं हुई',
  },
  'e_nothing_receive': {
    _en: 'Nothing to receive',
    _te: 'రావాల్సినది ఏమీ లేదు',
    _hi: 'कुछ मिलना बाकी नहीं',
  },
  'e_nothing_receive_body': {
    _en: 'Splits owed to you will appear here.',
    _te: 'మీకు రావాల్సిన విభజనలు ఇక్కడ కనిపిస్తాయి.',
    _hi: 'आपको मिलने वाले बँटवारे यहाँ दिखेंगे।',
  },
  'e_err_disputes': {
    _en: "Couldn't load disputes",
    _te: 'వివాదాలు లోడ్ కాలేదు',
    _hi: 'शिकायतें लोड नहीं हुईं',
  },
  'e_no_disputes': {
    _en: 'No disputes',
    _te: 'వివాదాలు లేవు',
    _hi: 'कोई शिकायत नहीं',
  },
  'e_no_disputes_body': {
    _en: 'Transparent cost-sharing keeps everyone aligned.',
    _te: 'పారదర్శక ఖర్చు పంపకం అందరినీ ఒకే మాటపై ఉంచుతుంది.',
    _hi: 'पारदर्शी खर्च बँटवारा सबको एक राय पर रखता है।',
  },
  'e_ride_n': {
    _en: 'PoolUp ride #{n}',
    _te: 'PoolUp రైడ్ #{n}',
    _hi: 'PoolUp राइड #{n}',
  },
  'e_commuter': {_en: 'Commuter', _te: 'ప్రయాణికుడు', _hi: 'यात्री'},
  'e_open': {_en: 'Open', _te: 'తెరిచి ఉంది', _hi: 'खुली'},
  'e_accepted': {_en: 'Accepted', _te: 'అంగీకరించారు', _hi: 'स्वीकृत'},
  'e_rejected': {_en: 'Rejected', _te: 'తిరస్కరించారు', _hi: 'अस्वीकृत'},
  'e_escalated': {
    _en: 'Escalated',
    _te: 'పై స్థాయికి పంపారు',
    _hi: 'आगे बढ़ाई गई',
  },
};
