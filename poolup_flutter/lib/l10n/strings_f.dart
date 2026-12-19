import 'strings.dart';

// Extra keys (group F: crew line home, station board PIN, ticket fuel split,
// tonight's call, intro). Same shape as _s in strings.dart.
const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

const Map<String, Map<AppLang, String>> extraF = {
  // intro
  'f_hyderabad_caps': {_en: 'HYDERABAD', _te: 'హైదరాబాద్', _hi: 'हैदराबाद'},
  'f_intro_title': {_en: 'Your commute is a metro line.', _te: 'మీ ప్రయాణం ఒక మెట్రో లైన్.', _hi: 'आपका सफ़र एक मेट्रो लाइन है।'},
  'f_intro_body': {_en: 'Fixed daily crews for Hyderabad colleges and offices. One shared streak, PIN-verified rides, fuel split to the rupee.', _te: 'హైదరాబాద్ కాలేజీలు, ఆఫీసుల కోసం రోజువారీ క్రూలు. ఒకే స్ట్రీక్, PINతో రైడ్, ఇంధన ఖర్చు సమానంగా.', _hi: 'हैदराबाद के कॉलेज और ऑफ़िस के लिए रोज़ की क्रू। एक स्ट्रीक, PIN से राइड, फ़्यूल का खर्च बराबर।'},
  'f_try_demo_caps': {_en: 'TRY THE LIVE DEMO', _te: 'లైవ్ డెమో చూడండి', _hi: 'लाइव डेमो आज़माएं'},
  'f_rider_caps': {_en: 'RIDER', _te: 'రైడర్', _hi: 'राइडर'},
  'f_driver_caps': {_en: 'DRIVER', _te: 'డ్రైవర్', _hi: 'ड्राइवर'},
  'f_name_ravi': {_en: 'Ravi', _te: 'Ravi', _hi: 'Ravi'},
  'f_name_sai': {_en: 'Sai Teja', _te: 'Sai Teja', _hi: 'Sai Teja'},
  'f_rider_detail': {_en: 'Confirms, checks in with the PIN, pays by UPI', _te: 'కన్ఫర్మ్ చేసి, PINతో చెక్-ఇన్, UPIతో చెల్లింపు', _hi: 'कन्फर्म करें, PIN से चेक-इन, UPI से भुगतान'},
  'f_driver_detail': {_en: 'Shows the PIN board, runs the crew line', _te: 'PIN బోర్డు చూపిస్తారు, క్రూ లైన్ నడుపుతారు', _hi: 'PIN बोर्ड दिखाएं, क्रू लाइन चलाएं'},
  // home
  'f_women_crew': {_en: 'Women-only crew', _te: 'మహిళల క్రూ', _hi: 'सिर्फ़ महिलाओं की क्रू'},
  'f_verified_crew': {_en: 'Verified-only crew', _te: 'ధృవీకరించిన క్రూ', _hi: 'सत्यापित क्रू'},
  'f_no_crew_line': {_en: 'No crew line yet', _te: 'ఇంకా క్రూ లైన్ లేదు', _hi: 'अभी कोई क्रू लाइन नहीं'},
  'f_no_crew_body': {_en: 'Find verified commuters on your Hyderabad route. Your crew becomes a line with one shared streak.', _te: 'మీ రూట్‌లో ధృవీకరించిన ప్రయాణికులను కనుగొనండి. మీ క్రూకి ఒకే స్ట్రీక్.', _hi: 'अपने रूट पर सत्यापित यात्री ढूंढें। आपकी क्रू की एक ही स्ट्रीक होगी।'},
  'f_daily_time': {_en: 'Daily {time}', _te: 'రోజూ {time}', _hi: 'रोज़ {time}'},
  'f_open_todays_ride': {_en: "Open today's ride", _te: 'ఈరోజు రైడ్ తెరవండి', _hi: 'आज की राइड खोलें'},
  'f_completed_counted': {_en: 'Completed. Streak counted.', _te: 'పూర్తయింది. స్ట్రీక్ లెక్కించారు.', _hi: 'पूरी हुई। स्ट्रीक गिनी गई।'},
  'f_show_pin_pickup': {_en: 'Show the PIN at pickup', _te: 'పికప్ దగ్గర PIN చూపించండి', _hi: 'पिकअप पर PIN दिखाएं'},
  'f_checked_in_pin': {_en: 'Checked in with PIN', _te: 'PINతో చెక్-ఇన్ అయింది', _hi: 'PIN से चेक-इन हो गया'},
  'f_checkin_driver_pin': {_en: "Check in with the driver's PIN", _te: 'డ్రైవర్ PINతో చెక్-ఇన్ చేయండి', _hi: 'ड्राइवर के PIN से चेक-इन करें'},
  'f_today_caps': {_en: 'TODAY', _te: 'ఈరోజు', _hi: 'आज'},
  'f_verified': {_en: 'Verified', _te: 'ధృవీకరించారు', _hi: 'सत्यापित'},
  'f_your_route': {_en: 'Your route', _te: 'మీ రూట్', _hi: 'आपका रूट'},
  'f_live_car': {_en: 'Live car on your route', _te: 'మీ రూట్‌లో లైవ్ కారు', _hi: 'आपके रूट पर लाइव कार'},
  // today ride
  'f_todays_pin': {_en: "TODAY'S RIDE PIN", _te: 'ఈరోజు రైడ్ PIN', _hi: 'आज का राइड PIN'},
  'f_pin_rule': {_en: 'Riders enter this PIN at pickup. No PIN, no ride, no points.', _te: 'పికప్ దగ్గర రైడర్లు ఈ PIN ఇస్తారు. PIN లేకపోతే రైడ్ లేదు, పాయింట్లు లేవు.', _hi: 'पिकअप पर राइडर यह PIN डालें। PIN नहीं तो राइड नहीं, पॉइंट नहीं।'},
  'f_you': {_en: 'you', _te: 'మీకు', _hi: 'आपको'},
  'f_your_driver': {_en: 'your driver', _te: 'మీ డ్రైవర్', _hi: 'आपके ड्राइवर'},
  'f_each_pays_you': {_en: 'Each rider pays you', _te: 'ప్రతి రైడర్ మీకు ఇస్తారు', _hi: 'हर राइडर आपको देगा'},
  'f_today_estimate': {_en: 'Today, estimate', _te: 'ఈరోజు, అంచనా', _hi: 'आज, अनुमान'},
  'f_live_route_caps': {_en: 'LIVE ROUTE', _te: 'లైవ్ రూట్', _hi: 'लाइव रूट'},
  // ride complete / split
  'f_todays_impact': {_en: "Today's impact", _te: 'ఈరోజు ప్రభావం', _hi: 'आज का असर'},
  'f_fuel_share': {_en: 'Fuel share', _te: 'ఇంధన వాటా', _hi: 'फ़्यूल शेयर'},
  'f_pay_upi_amt': {_en: 'Pay ₹{amount} with UPI', _te: 'UPIతో ₹{amount} చెల్లించండి', _hi: 'UPI से ₹{amount} चुकाएं'},
  // ticket stub / tonight call
  'f_from_caps': {_en: 'FROM', _te: 'నుండి', _hi: 'से'},
  'f_to_caps': {_en: 'TO', _te: 'వరకు', _hi: 'तक'},
  'f_after_drop': {_en: 'After drop', _te: 'డ్రాప్ తర్వాత', _hi: 'ड्रॉप के बाद'},
  'f_body_settled': {_en: '{amount} to {name}. Your streak and points are safe.', _te: '{name}కి {amount}. మీ స్ట్రీక్, పాయింట్లు సురక్షితం.', _hi: '{name} को {amount}। आपकी स्ट्रीक और पॉइंट सुरक्षित हैं।'},
  'f_body_scan': {_en: '{amount} to {name}. Straight to their UPI, PoolUp keeps nothing.', _te: '{name}కి {amount}. నేరుగా వారి UPIకి, PoolUp ఏమీ తీసుకోదు.', _hi: '{name} को {amount}। सीधे उनके UPI में, PoolUp कुछ नहीं रखता।'},
  'f_body_drop': {_en: 'Each rider pays {name} by UPI after the PIN-verified drop.', _te: 'PIN డ్రాప్ తర్వాత ప్రతి రైడర్ {name}కి UPIతో చెల్లిస్తారు.', _hi: 'PIN वाले ड्रॉप के बाद हर राइडर {name} को UPI से देगा।'},
  'f_play_tonight': {_en: "Play tonight's reminder", _te: 'ఈ రాత్రి రిమైండర్ వినండి', _hi: 'आज रात का रिमाइंडर सुनें'},
  // intro video
  'f_vid_1': {_en: 'Every morning, four colleagues drive to CMRTC alone.', _te: 'ప్రతి ఉదయం నలుగురు ఒక్కొక్కరే CMRTCకి డ్రైవ్ చేస్తారు.', _hi: 'हर सुबह चार साथी अकेले-अकेले CMRTC जाते हैं।'},
  'f_vid_2': {_en: 'PoolUp draws one line that picks up the whole crew.', _te: 'PoolUp ఒకే లైన్‌తో క్రూ అందరినీ ఎక్కిస్తుంది.', _hi: 'PoolUp एक लाइन बनाता है जो पूरी क्रू को लेती है।'},
  'f_vid_3': {_en: 'One shared streak. Miss a day and it breaks for all.', _te: 'అందరికీ ఒకే స్ట్రీక్. ఒక్క రోజు మిస్ అయితే అందరిదీ పోతుంది.', _hi: 'सबकी एक स्ट्रीक। एक दिन छूटा तो सबकी टूटेगी।'},
  'f_vid_label': {_en: 'PoolUp intro: four people driving alone become one crew on a single line, with one shared streak.', _te: 'PoolUp పరిచయం: ఒంటరిగా వెళ్ళే నలుగురు ఒకే క్రూ అవుతారు, ఒకే స్ట్రీక్‌తో.', _hi: 'PoolUp परिचय: अकेले जाने वाले चार लोग एक क्रू बनते हैं, एक स्ट्रीक के साथ।'},
};
