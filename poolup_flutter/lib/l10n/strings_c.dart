import 'strings.dart';

const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

// Extra keys (group C): voice card, tour, leaderboard, rewards.
const Map<String, Map<AppLang, String>> extraC = {
  // ── voice ──
  'c_powered_gnani': {_en: 'Powered by Gnani · Telugu / Hindi / English', _te: 'Gnani ఆధారితం · తెలుగు / హిందీ / ఇంగ్లీష్', _hi: 'Gnani द्वारा संचालित · तेलुगु / हिंदी / अंग्रेज़ी'},

  // ── tour ──
  'c_step_of': {_en: '{n} of {m}', _te: '{m}లో {n}', _hi: '{m} में से {n}'},
  'c_finish': {_en: 'Finish', _te: 'ముగించండి', _hi: 'खत्म करें'},
  'c_replay_tour': {_en: 'Replay tour', _te: 'టూర్ మళ్ళీ చూడండి', _hi: 'टूर फिर से देखें'},
  'c_tour_streak': {_en: 'Your daily streak. Ride every weekday to keep it going.', _te: 'మీ రోజువారీ స్ట్రీక్. దీన్ని కొనసాగించడానికి ప్రతి వారపు రోజు రైడ్ చేయండి.', _hi: 'आपकी रोज़ की स्ट्रीक। इसे बनाए रखने के लिए हर कामकाजी दिन राइड करें।'},
  'c_tour_crew_streak': {_en: "Shared crew streak: if one person skips, the whole crew's streak breaks.", _te: 'క్రూ ఉమ్మడి స్ట్రీక్: ఒక్కరు రాకపోయినా, మొత్తం క్రూ స్ట్రీక్ తెగిపోతుంది.', _hi: 'क्रू की साझा स्ट्रीक: एक भी व्यक्ति छोड़े तो पूरी क्रू की स्ट्रीक टूट जाती है।'},
  'c_tour_today_ride': {_en: "Today's ride with your crew and route.", _te: 'మీ క్రూ, రూట్‌తో ఈరోజు రైడ్.', _hi: 'आपकी क्रू और रूट के साथ आज की राइड।'},
  'c_tour_pin_checkin': {_en: "Check in with the driver's 4-digit PIN, so every ride is verified.", _te: 'డ్రైవర్ 4 అంకెల PINతో చెక్-ఇన్ చేయండి, ప్రతి రైడ్ ధృవీకరించబడుతుంది.', _hi: 'ड्राइवर के 4 अंकों के PIN से चेक-इन करें, ताकि हर राइड सत्यापित हो।'},
  'c_tour_split': {_en: 'Fuel cost is split fairly and paid by UPI. Cost-sharing, not a fare.', _te: 'ఇంధన ఖర్చు న్యాయంగా పంచుకుని UPIతో చెల్లిస్తారు. ఇది ఖర్చు పంపకం, ఛార్జీ కాదు.', _hi: 'ईंधन का खर्च बराबर बँटता है और UPI से चुकाया जाता है। यह खर्च का बँटवारा है, किराया नहीं।'},
  'c_tour_voice': {_en: 'A reminder the night before, in Telugu, Hindi or English.', _te: 'ముందు రోజు రాత్రి తెలుగు, హిందీ లేదా ఇంగ్లీష్‌లో రిమైండర్.', _hi: 'एक रात पहले तेलुगु, हिंदी या अंग्रेज़ी में रिमाइंडर।'},
  'c_tour_impact': {_en: 'Live Hyderabad impact: money saved, CO₂ cut, cars off the road.', _te: 'హైదరాబాద్ లైవ్ ప్రభావం: ఆదా అయిన డబ్బు, తగ్గిన CO₂, రోడ్డుపై తగ్గిన కార్లు.', _hi: 'हैदराबाद पर लाइव असर: बचा पैसा, कम CO₂, सड़क से कम गाड़ियाँ।'},
  'c_tour_driver_ride': {_en: "Today's ride and who you're picking up.", _te: 'ఈరోజు రైడ్, మీరు ఎవరిని పికప్ చేస్తున్నారు.', _hi: 'आज की राइड और आप किसे पिकअप कर रहे हैं।'},
  'c_tour_driver_pin': {_en: 'Show this PIN to riders so they can check in.', _te: 'రైడర్లు చెక్-ఇన్ చేయడానికి ఈ PIN వారికి చూపించండి.', _hi: 'राइडर्स को यह PIN दिखाएं ताकि वे चेक-इन कर सकें।'},
  'c_tour_ride_actions': {_en: 'Start the ride, then complete it at the drop.', _te: 'రైడ్ మొదలుపెట్టండి, డ్రాప్ దగ్గర పూర్తి చేయండి.', _hi: 'राइड शुरू करें, फिर ड्रॉप पर पूरी करें।'},
  'c_tour_fuel_split': {_en: "Each rider's fuel share comes to you via UPI.", _te: 'ప్రతి రైడర్ ఇంధన వాటా UPI ద్వారా మీకు వస్తుంది.', _hi: 'हर राइडर का ईंधन हिस्सा UPI से आपको मिलता है।'},
  'c_tour_reliability': {_en: 'Your reliability score grows with every on-time ride.', _te: 'సమయానికి చేసే ప్రతి రైడ్‌తో మీ విశ్వసనీయత స్కోర్ పెరుగుతుంది.', _hi: 'हर समय पर राइड के साथ आपका भरोसा स्कोर बढ़ता है।'},
  'c_tour_leaderboard': {_en: 'Climb your college and office leaderboard.', _te: 'మీ కాలేజీ, ఆఫీస్ లీడర్‌బోర్డ్‌లో పైకి ఎక్కండి.', _hi: 'अपने कॉलेज और ऑफ़िस लीडरबोर्ड में ऊपर चढ़ें।'},

  // ── leaderboard ──
  'c_leaderboard': {_en: 'Leaderboard', _te: 'లీడర్‌బోర్డ్', _hi: 'लीडरबोर्ड'},
  'c_err_leaderboard': {_en: "Couldn't load leaderboard.", _te: 'లీడర్‌బోర్డ్ లోడ్ కాలేదు.', _hi: 'लीडरबोर्ड लोड नहीं हुआ।'},
  'c_weekly': {_en: 'Weekly', _te: 'వారం', _hi: 'साप्ताहिक'},
  'c_all_time': {_en: 'All time', _te: 'మొత్తం', _hi: 'अब तक'},
  'c_tab_orgs': {_en: 'Colleges & offices', _te: 'కాలేజీలు & ఆఫీసులు', _hi: 'कॉलेज और ऑफ़िस'},
  'c_tab_my_org': {_en: 'My org', _te: 'నా సంస్థ', _hi: 'मेरी संस्था'},
  'c_tab_crews': {_en: 'Crews', _te: 'క్రూలు', _hi: 'क्रू'},
  'c_tab_city': {_en: 'City', _te: 'నగరం', _hi: 'शहर'},
  'c_no_rankings': {_en: 'No rankings yet', _te: 'ఇంకా ర్యాంకులు లేవు', _hi: 'अभी कोई रैंकिंग नहीं'},
  'c_no_rankings_body': {_en: 'Complete your first pool to rank up.', _te: 'ర్యాంక్ పొందడానికి మీ మొదటి పూల్ పూర్తి చేయండి.', _hi: 'रैंक पाने के लिए अपना पहला पूल पूरा करें।'},
  'c_unit_days': {_en: 'd', _te: 'రో', _hi: 'दिन'},
  'c_unit_pts': {_en: 'pts', _te: 'పా', _hi: 'पॉइंट'},
  'c_you': {_en: 'You', _te: 'మీరు', _hi: 'आप'},

  // ── rewards ──
  'c_left_after': {_en: '{n} left after redeeming.', _te: 'రీడీమ్ చేశాక {n} మిగులుతాయి.', _hi: 'रिडीम के बाद {n} बचेंगे।'},
  'c_redeem': {_en: 'Redeem', _te: 'రీడీమ్ చేయండి', _hi: 'रिडीम करें'},
  'c_cancel': {_en: 'Cancel', _te: 'రద్దు', _hi: 'रद्द करें'},
  'c_err_rewards': {_en: "Couldn't load rewards", _te: 'రివార్డులు లోడ్ కాలేదు', _hi: 'इनाम लोड नहीं हुए'},
  'c_no_rewards': {_en: 'No rewards yet', _te: 'ఇంకా రివార్డులు లేవు', _hi: 'अभी कोई इनाम नहीं'},
  'c_no_rewards_body': {_en: 'Your rewards journey starts with your first pool.', _te: 'మీ రివార్డుల ప్రయాణం మొదటి పూల్‌తో మొదలవుతుంది.', _hi: 'आपके इनाम का सफ़र पहले पूल से शुरू होता है।'},
  'c_balance': {_en: 'PoolPoints balance', _te: 'PoolPoints బ్యాలెన్స్', _hi: 'PoolPoints बैलेंस'},
  'c_all_unlocked': {_en: 'Every reward is unlocked', _te: 'అన్ని రివార్డులు అన్‌లాక్ అయ్యాయి', _hi: 'सारे इनाम अनलॉक हो गए'},
  'c_more_to': {_en: '{n} more to {title}', _te: '{title}కి ఇంకా {n}', _hi: '{title} के लिए {n} और'},
  'c_store': {_en: 'Store', _te: 'స్టోర్', _hi: 'स्टोर'},
  'c_pts_n': {_en: '{n} pts', _te: '{n} పాయింట్లు', _hi: '{n} पॉइंट्स'},
  'c_need_more': {_en: 'Need {n} more', _te: 'ఇంకా {n} కావాలి', _hi: '{n} और चाहिए'},
  'c_voucher_unlocked': {_en: 'Voucher unlocked', _te: 'వోచర్ అన్‌లాక్ అయింది', _hi: 'वाउचर अनलॉक हुआ'},
  'c_your_code': {_en: 'Your code', _te: 'మీ కోడ్', _hi: 'आपका कोड'},
};
