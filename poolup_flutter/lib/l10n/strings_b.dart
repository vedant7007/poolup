import 'strings.dart';

// Extra keys (group B: today ride, ride complete, split/UPI). Same shape as _s
// in strings.dart. English matches the restyled sentence-case copy.
const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

const Map<String, Map<AppLang, String>> extraB = {
  // ── today ride ──
  'b_complete_ride': {_en: 'Complete ride', _te: 'రైడ్ పూర్తి చేయండి', _hi: 'राइड पूरी करें'},
  'b_submit_complete': {_en: 'Submit and complete', _te: 'సమర్పించి పూర్తి చేయండి', _hi: 'सबमिट करें और पूरा करें'},
  'b_todays_ride': {_en: "Today's ride", _te: 'ఈరోజు రైడ్', _hi: 'आज की राइड'},
  'b_crew_details': {_en: 'Crew details', _te: 'క్రూ వివరాలు', _hi: 'क्रू की जानकारी'},
  'b_start_ride': {_en: 'Start ride', _te: 'రైడ్ మొదలుపెట్టండి', _hi: 'राइड शुरू करें'},
  'b_plan_commute': {_en: 'Plan commute', _te: 'ప్రయాణం ప్లాన్ చేయండి', _hi: 'सफ़र प्लान करें'},
  'b_rider_view': {_en: 'Rider view', _te: 'రైడర్ వ్యూ', _hi: 'राइडर व्यू'},
  'b_driver_view': {_en: 'Driver view', _te: 'డ్రైవర్ వ్యూ', _hi: 'ड्राइवर व्यू'},
  'b_ride_status': {_en: 'Ride status', _te: 'రైడ్ స్థితి', _hi: 'राइड स्टेटस'},
  'b_todays_crew': {_en: "Today's crew", _te: 'ఈరోజు క్రూ', _hi: 'आज की क्रू'},
  'b_pin_verified_note': {_en: 'PIN check-in, so every ride is verified (no fake rides).', _te: 'PIN చెక్-ఇన్‌తో ప్రతి రైడ్ ధృవీకరించబడుతుంది (నకిలీ రైడ్‌లు ఉండవు).', _hi: 'PIN चेक-इन से हर राइड सत्यापित होती है (कोई नकली राइड नहीं)।'},
  'b_ride_pin': {_en: 'Ride PIN', _te: 'రైడ్ PIN', _hi: 'राइड PIN'},
  'b_live_5s': {_en: 'Live, updates every 5s', _te: 'లైవ్, ప్రతి 5సెకు అప్‌డేట్', _hi: 'लाइव, हर 5 सेकंड में अपडेट'},
  'b_enter_ride_pin': {_en: 'Enter the 4-digit ride PIN', _te: '4 అంకెల రైడ్ PIN నమోదు చేయండి', _hi: '4 अंकों का राइड PIN डालें'},
  'b_enjoy_commute': {_en: 'Enjoy your commute with {driver}. Wait for the driver to complete the ride.', _te: '{driver}తో మీ ప్రయాణం ఆనందించండి. డ్రైవర్ రైడ్ పూర్తి చేసే వరకు వేచి ఉండండి.', _hi: '{driver} के साथ सफ़र का मज़ा लें। ड्राइवर के राइड पूरी करने का इंतज़ार करें।'},
  'b_ask_driver_pin': {_en: "Ask your driver {driver} for today's ride PIN (demo PIN: {pin}).", _te: 'ఈరోజు రైడ్ PIN కోసం మీ డ్రైవర్ {driver}ని అడగండి (డెమో PIN: {pin}).', _hi: 'आज का राइड PIN अपने ड्राइवर {driver} से पूछें (डेमो PIN: {pin})।'},
  'b_check_in': {_en: 'Check in', _te: 'చెక్-ఇన్', _hi: 'चेक-इन'},
  'b_simulate_completion': {_en: 'Simulate ride completion', _te: 'రైడ్ పూర్తి అయినట్లు చూపించండి', _hi: 'राइड पूरी होने का सिमुलेशन'},

  // ── ride complete ──
  'b_back_home': {_en: 'Back to home', _te: 'హోమ్‌కి వెళ్ళండి', _hi: 'होम पर वापस'},
  'b_ride_completed': {_en: 'Ride completed', _te: 'రైడ్ పూర్తయింది', _hi: 'राइड पूरी हुई'},
  'b_great_pool': {_en: 'Great pool', _te: 'అద్భుతమైన పూల్', _hi: 'शानदार पूल'},
  'b_points_earned': {_en: 'PoolPoints earned', _te: 'సంపాదించిన PoolPoints', _hi: 'कमाए PoolPoints'},
  'b_streak': {_en: 'Streak', _te: 'స్ట్రీక్', _hi: 'स्ट्रीक'},
  'b_personal_crew_streak': {_en: 'Personal and crew streak ({n} days)', _te: 'వ్యక్తిగత & క్రూ స్ట్రీక్ ({n} రోజులు)', _hi: 'निजी और क्रू स्ट्रीक ({n} दिन)'},
  'b_receipt': {_en: 'Receipt', _te: 'రసీదు', _hi: 'रसीद'},
  'b_new_badges': {_en: 'New badges', _te: 'కొత్త బ్యాడ్జ్‌లు', _hi: 'नए बैज'},
  'b_days': {_en: 'days', _te: 'రోజులు', _hi: 'दिन'},

  // ── split / UPI ──
  'b_marked_paid': {_en: 'Marked as paid. Waiting for the driver to confirm.', _te: 'చెల్లించినట్లు గుర్తించాం. డ్రైవర్ నిర్ధారణ కోసం వేచి ఉంది.', _hi: 'पेड मार्क हुआ। ड्राइवर की पुष्टि का इंतज़ार है।'},
  'b_payment_settled': {_en: 'Payment settled', _te: 'చెల్లింపు పూర్తయింది', _hi: 'पेमेंट सेटल'},
  'b_dispute_sub': {_en: 'Tell the driver what to fix. We review every dispute.', _te: 'ఏం సరిచేయాలో డ్రైవర్‌కి చెప్పండి. ప్రతి వివాదాన్ని మేము పరిశీలిస్తాం.', _hi: 'ड्राइवर को बताएं क्या ठीक करना है। हम हर शिकायत की जाँच करते हैं।'},
  'b_all_payments': {_en: 'All payments', _te: 'అన్ని చెల్లింపులు', _hi: 'सभी पेमेंट्स'},
  'b_all_settled': {_en: "You're all settled up.", _te: 'మీ లెక్కలన్నీ సరిపోయాయి.', _hi: 'आपका सब हिसाब साफ़ है।'},
  'b_km_per_l': {_en: '{n} km/l', _te: '{n} కి.మీ/లీ', _hi: '{n} किमी/ली'},
  'b_per_l': {_en: '₹{n}/l', _te: '₹{n}/లీ', _hi: '₹{n}/ली'},
  'b_saving': {_en: 'Saving…', _te: 'సేవ్ అవుతోంది…', _hi: 'सेव हो रहा है…'},
  'b_ive_paid': {_en: "I've paid", _te: 'నేను చెల్లించాను', _hi: 'मैंने पे कर दिया'},
  'b_confirm_received': {_en: 'Confirm received (driver)', _te: 'అందినట్లు నిర్ధారించండి (డ్రైవర్)', _hi: 'मिलने की पुष्टि करें (ड्राइवर)'},
  'b_fair_split_note': {_en: 'Fair fuel cost-split, not a fare. Legal cost-sharing via UPI.', _te: 'న్యాయమైన ఇంధన ఖర్చు పంపకం, ఛార్జీ కాదు. UPI ద్వారా చట్టబద్ధమైన ఖర్చు పంపకం.', _hi: 'ईंधन खर्च का उचित बँटवारा, किराया नहीं। UPI से कानूनी खर्च-साझेदारी।'},
  'b_breakdown': {_en: 'Breakdown', _te: 'వివరాలు', _hi: 'हिसाब'},
};
