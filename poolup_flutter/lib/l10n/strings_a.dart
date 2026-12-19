import 'strings.dart';

// Extra keys (group A: login, intro, intro video). Same shape as _s in strings.dart.
const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

const Map<String, Map<AppLang, String>> extraA = {
  // intro
  'a_hero': {_en: 'Pool daily. Keep the streak.', _te: 'రోజూ పూల్ చేయండి. స్ట్రీక్ కొనసాగించండి.', _hi: 'रोज़ पूल करें। स्ट्रीक बनाए रखें।'},
  'a_hero_body': {_en: 'Daily carpools for Hyderabad colleges and offices.', _te: 'హైదరాబాద్ కాలేజీలు, ఆఫీసుల కోసం రోజువారీ కార్‌పూల్స్.', _hi: 'हैदराबाद के कॉलेजों और ऑफ़िसों के लिए रोज़ की कारपूल।'},
  'a_create_account': {_en: 'Create account', _te: 'ఖాతా సృష్టించండి', _hi: 'अकाउंट बनाएं'},
  'a_try_rider': {_en: 'Try rider demo', _te: 'రైడర్ డెమో చూడండి', _hi: 'राइडर डेमो आज़माएं'},
  'a_try_driver': {_en: 'Try driver demo', _te: 'డ్రైవర్ డెమో చూడండి', _hi: 'ड्राइवर डेमो आज़माएं'},
  // login
  'a_back': {_en: 'Back', _te: 'వెనక్కి', _hi: 'वापस'},
  'a_enter_code': {_en: 'Enter the code', _te: 'కోడ్ నమోదు చేయండి', _hi: 'कोड डालें'},
  'a_welcome_back': {_en: 'Welcome back', _te: 'మళ్ళీ స్వాగతం', _hi: 'फिर से स्वागत है'},
  'a_code_sent': {_en: 'We sent a 4-digit code to +91 {phone}', _te: '+91 {phone}కి 4 అంకెల కోడ్ పంపాం', _hi: 'हमने +91 {phone} पर 4 अंकों का कोड भेजा है'},
  'a_signin_body': {_en: 'Sign in with your mobile number to find your commute crew.', _te: 'మీ కమ్యూట్ క్రూని కనుగొనడానికి మొబైల్ నంబర్‌తో సైన్ ఇన్ చేయండి.', _hi: 'अपनी कम्यूट क्रू ढूंढने के लिए मोबाइल नंबर से साइन इन करें।'},
  'a_mobile_number': {_en: 'Mobile number', _te: 'మొబైల్ నంబర్', _hi: 'मोबाइल नंबर'},
  'a_continue': {_en: 'Continue', _te: 'కొనసాగించండి', _hi: 'आगे बढ़ें'},
  'a_try_demo': {_en: 'Try a demo account', _te: 'డెమో ఖాతా ప్రయత్నించండి', _hi: 'डेमो अकाउंट आज़माएं'},
  'a_one_tap': {_en: 'One tap, no OTP needed.', _te: 'ఒక్క ట్యాప్, OTP అవసరం లేదు.', _hi: 'एक टैप, OTP की ज़रूरत नहीं।'},
  'a_rider_demo': {_en: 'Rider demo · Ravi', _te: 'రైడర్ డెమో · రవి', _hi: 'राइडर डेमो · रवि'},
  'a_rider_demo_body': {_en: 'Find a ride and join a crew', _te: 'రైడ్ కనుగొని క్రూలో చేరండి', _hi: 'राइड ढूंढें और क्रू से जुड़ें'},
  'a_driver_demo': {_en: 'Driver demo · Sai Teja', _te: 'డ్రైవర్ డెమో · సాయి తేజ', _hi: 'ड्राइवर डेमो · साई तेजा'},
  'a_driver_demo_body': {_en: 'Offer seats on your daily route', _te: 'మీ రోజువారీ రూట్‌లో సీట్లు ఇవ్వండి', _hi: 'अपने रोज़ के रूट पर सीटें ऑफ़र करें'},
  'a_new_here': {_en: 'New here?', _te: 'కొత్తవారా?', _hi: 'नए हैं?'},
  'a_demo_code': {_en: 'Demo code: 1234', _te: 'డెమో కోడ్: 1234', _hi: 'डेमो कोड: 1234'},
  'a_fill_demo_code': {_en: 'Fill demo code', _te: 'డెమో కోడ్ నింపండి', _hi: 'डेमो कोड भरें'},
  // intro video
  'a_video_label': {_en: 'PoolUp intro: share a route, keep a daily streak, split fuel fairly over UPI.', _te: 'PoolUp పరిచయం: రూట్ పంచుకోండి, రోజువారీ స్ట్రీక్ కొనసాగించండి, UPIతో ఇంధన ఖర్చు న్యాయంగా పంచుకోండి.', _hi: 'PoolUp परिचय: रूट शेयर करें, रोज़ की स्ट्रीक बनाए रखें, UPI से ईंधन खर्च बराबर बाँटें।'},
  'a_replay': {_en: 'Replay intro', _te: 'పరిచయం మళ్ళీ చూడండి', _hi: 'परिचय फिर से देखें'},
  'a_pick_up_crew': {_en: 'Pick up your crew', _te: 'మీ క్రూని ఎక్కించుకోండి', _hi: 'अपनी क्रू को पिक करें'},
  'a_seats': {_en: '{n}/3 seats', _te: '{n}/3 సీట్లు', _hi: '{n}/3 सीटें'},
  'a_day_crew_streak': {_en: 'day crew streak', _te: 'రోజుల క్రూ స్ట్రీక్', _hi: 'दिन की क्रू स्ट्रीक'},
  'a_weekdays': {_en: 'M,T,W,T,F,S,S', _te: 'సో,మం,బు,గు,శు,శ,ఆ', _hi: 'सो,मं,बु,गु,शु,श,र'},
  'a_ride_daily': {_en: 'Ride together daily', _te: 'రోజూ కలిసి ప్రయాణించండి', _hi: 'रोज़ साथ चलें'},
  'a_fuel': {_en: 'Fuel ₹120', _te: 'ఇంధనం ₹120', _hi: 'ईंधन ₹120'},
  'a_each': {_en: '₹30 each', _te: 'ఒక్కొక్కరికి ₹30', _hi: '₹30 प्रति व्यक्ति'},
  'a_settled_upi': {_en: 'Settled via UPI', _te: 'UPIతో సెటిల్ అయింది', _hi: 'UPI से सेटल'},
  'a_split_fairly': {_en: 'Split fuel fairly', _te: 'ఇంధన ఖర్చు న్యాయంగా పంచుకోండి', _hi: 'ईंधन खर्च बराबर बाँटें'},
};
