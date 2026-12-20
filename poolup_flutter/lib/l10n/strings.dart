// PoolUp UI strings: English / Telugu / Hindi.
//
// Wiring map (literal in file -> key). `{x}` = template arg passed to tr().
//
// home_screen.dart
//   'Good morning' -> good_morning, 'Good afternoon' -> good_afternoon,
//   'Good evening' -> good_evening, '${_greeting()}, $firstName' -> greeting_name {greeting,name}
//   'Confirmed for tomorrow's pool!' -> confirmed_tomorrow
//   'Could not confirm. Please try again.' -> err_confirm
//   'Couldn't load your dashboard' -> err_dashboard
//   'CMRTC verified' -> cmrtc_verified, 'POINTS ›' -> points_link
//   'DAY STREAK' -> day_streak, 'Crew ${n}d' -> crew_days {n}, 'Best ${n}d' -> best_days {n}
//   '${n} freeze'/'freezes' -> freeze_one / freeze_many {n}
//   'YOUR LINE' -> your_line, 'No line yet' -> no_line_yet
//   'Find verified commuters on your Hyderabad route…' -> no_line_body
//   'Find your crew' -> find_your_crew, 'No ride scheduled' -> no_ride_scheduled
//   'Completed' -> completed, 'In progress' -> in_progress, 'Ready at ${t}' -> ready_at {time}
//   'PICKUP' -> pickup_caps, 'DROP' -> drop_caps
//   'I'm in for tomorrow' -> im_in_tomorrow, 'Open ride' -> open_ride
//   _TextLink 'Find crew' -> find_crew, 'View crew' -> view_crew, 'Payments' -> payments
//   'YOUR IMPACT' -> your_impact, 'SAVED' -> saved_caps, 'KG CO₂' -> kg_co2, 'KM POOLED' -> km_pooled
//   'WEEKLY QUESTS' -> weekly_quests, 'Hyderabad impact' -> hyd_impact
//   'What every PoolUp rider saved together' -> hyd_impact_body
//   'Done' -> done, '+${p} pts' -> plus_pts {n}
//   ticker: '₹{x} SAVED BY HYDERABAD POOLING' -> ticker_saved {x},
//     '{x} KG CO₂ CUT' -> ticker_co2 {x}, '{x} CARS OFF ROAD TODAY' -> ticker_cars {x},
//     '{x} RIDES' -> ticker_rides {x}
// login_screen.dart
//   'Could not send OTP. Please try again.' -> err_send_otp
//   'Enter the 4-digit OTP.' -> enter_otp, 'Could not verify OTP' -> err_verify_otp
//   'POOLUP · HYDERABAD' -> brand_city
//   'Pool daily.\nKeep the ' + 'streak.' -> login_hero_lead + login_hero_keyword
//   'MOBILE NUMBER' -> mobile_number, 'Enter a valid 10-digit Indian mobile number' -> err_mobile
//   'Send OTP' -> send_otp, 'OR HOP IN WITH A DEMO TICKET' -> or_demo_ticket
//   'Ravi · Rider' -> demo_rider, 'Sai Teja · Driver' -> demo_driver
//   'VERIFY OTP' -> verify_otp_caps, 'Sent to +91 ${p}' -> sent_to {phone}
//   'Demo OTP: 1234' -> demo_otp, 'Verify & Continue' -> verify_continue
//   'Change number' -> change_number, 'Fill 1234' -> fill_1234
//   'DEMO TICKET' -> demo_ticket, 'OTP 1234 · one tap' -> otp_one_tap
// today_ride_screen.dart
//   'Couldn't load today's ride.' -> err_today_ride, 'Enter all 4 PIN digits.' -> enter_pin_digits
//   'Checked in · +5 PoolPoints' -> checked_in_points, 'Check-in failed' -> err_checkin
//   'Can't make it today?' -> cant_make_it, 'Cancelling close to departure…' -> cancel_warning
//   'Stay in ride' -> stay_in_ride, 'Cancel ride' -> cancel_ride
//   'Complete Ride' -> complete_ride, 'Enter any extra toll or pickup detour km…' -> complete_ride_body
//   'Toll ₹' -> toll_rupee, 'Detour km' -> detour_km, 'km' -> km
//   'Submit & Complete' -> submit_complete, 'Today's Ride' -> todays_ride (also crew-name fallback)
//   'Crew Details' -> crew_details, 'Start Ride' -> start_ride
//   'No ride today' -> no_ride_today, 'Plan your commute to get matched.' -> no_ride_today_body
//   'Plan Commute' -> plan_commute, 'Rider View' -> rider_view, 'Driver View' -> driver_view
//   'TODAY'S CREW' -> todays_crew, 'RIDE STATUS' -> ride_status
//   'Booked' -> booked, 'Checked in' -> checked_in, 'On the way' -> on_the_way, 'Arrived' -> arrived
//   'RIDE PIN' -> ride_pin, 'Copy PIN' -> copy_pin, 'PIN copied' -> pin_copied
//   'Share this PIN with your crew…' -> share_pin_hint, 'Crew check-ins' -> crew_checkins
//   'LIVE · 5S' -> live_5s, 'No crew members yet.' -> no_crew_members
//   'Pickup' -> pickup, 'Drop' -> drop
//   'You are checked in' -> you_checked_in, 'Enter 4-digit Ride PIN' -> enter_ride_pin
//   'Enjoy your commute with Sai Teja!…' -> enjoy_commute {driver}
//   'Ask your driver Sai Teja for today's Ride PIN (Demo PIN: x).' -> ask_driver_pin {driver,pin}
//   'Checking in...' -> checking_in, 'Check In' -> check_in
//   'Fill demo PIN (x)' -> fill_demo_pin {pin}, 'Simulate Ride Completion' -> simulate_completion
//   'Rider ${id}' -> rider_n {n}, 'No-show' -> no_show, 'Cancelled' -> cancelled, 'Pending' -> pending
// ride_complete_screen.dart
//   '7 Day Warrior' -> badge_7day, 'Pooled 7 working days in a row…' -> badge_7day_body
//   'RIDE COMPLETED' -> ride_completed, 'Awesome pool!' -> awesome_pool
//   'POOLPOINTS EARNED' -> points_earned, 'STREAK' -> streak_caps
//   'Personal & crew streak (n days)' -> personal_crew_streak {n}
//   'RECEIPT' -> receipt, 'Saved today' -> saved_today, 'kg' -> kg, 'CO₂ avoided' -> co2_avoided
//   'NEW BADGES' -> new_badges, 'View payments' -> view_payments
//   'Pay your share ₹x' -> pay_your_share {amount}, 'Back to Home' -> back_home, 'DAYS' -> days_caps
// split_upi_screen.dart
//   'Couldn't load fare split.' -> err_split, 'Scan with any UPI app' -> scan_upi
//   '₹x to y' -> amount_to {amount,name}, 'Driver' -> driver, 'Close' -> close
//   'No UPI app found on this device.' -> no_upi_app
//   'Marked as paid! Waiting for driver.' -> marked_paid, 'Payment settled ✓' -> payment_settled
//   'RAISE DISPUTE' -> raise_dispute_caps, 'What went wrong?' -> what_went_wrong, 'Reason' -> reason
//   'Wrong distance' -> wrong_distance, 'Toll not taken' -> toll_not_taken,
//   'Did not ride' -> did_not_ride, 'Other' -> other, 'Note' -> note
//   'Add details for the driver...' -> dispute_hint, 'Submit dispute' -> submit_dispute
//   'Dispute submitted.' -> dispute_submitted, 'Fare split' -> fare_split, 'All Payments' -> all_payments
//   'Split not found' -> split_not_found, 'You're all settled up ✓' -> all_settled
//   _Row: 'Distance' -> distance, 'Vehicle mileage' -> vehicle_mileage, 'Petrol rate' -> petrol_rate,
//     'Fuel cost' -> fuel_cost, 'Toll' -> toll, 'Detour' -> detour, 'Total ride cost' -> total_ride_cost,
//     'Shared among' -> shared_among, '$n people (driver pays own share)' -> people_driver_share {n},
//     'Your share' -> your_share
//   'SCAN WITH ANY UPI APP' -> scan_upi (uppercase it), 'Pay with UPI' -> pay_upi
//   'I've Paid' -> ive_paid, 'Confirm Received (Driver)' -> confirm_received, 'Raise dispute' -> raise_dispute
//   'Unpaid' -> unpaid, 'Awaiting driver' -> awaiting_driver, 'Settled' -> settled, 'Disputed' -> disputed
//   'YOUR SHARE' -> your_share (uppercase it), 'Payable to x' -> payable_to {name}
//   'TRANSPARENT BREAKDOWN' -> breakdown, 'Cost-sharing only. PoolUp never adds…' -> cost_sharing_note
// voice_reminder_card.dart
//   'Could not play the reminder' -> err_reminder, 'Voice reminder' -> voice_reminder
//   'Hear tomorrow's ride reminder in your language.' -> voice_reminder_body
//   'Loading...' -> loading, 'Play reminder' -> play_reminder
//   (segment labels తెలుగు / हिंदी / English are already native — leave as-is)
// responsive_shell.dart (nav)
//   'Home' -> nav_home, 'Rides' -> nav_rides, 'Ranks' -> nav_ranks, 'Rewards' -> nav_rewards, 'Profile' -> nav_profile
// intro_screen.dart
//   'POOL DAILY. KEEP THE STREAK.' -> tagline
//   slide1 'DAILY ROUTE' -> intro1_caption, 'Pool daily. Save ' -> intro1_lead, '/month.' -> intro1_tail,
//     subtitle -> intro1_body, '≈ ₹48/RIDE · COST-SHARING ONLY' -> intro1_fare
//   slide2 'COMMUTE CREW' -> intro2_caption, 'Keep the ' -> intro2_lead, 'streak' -> intro2_keyword,
//     ' with your crew.' -> intro2_tail, subtitle -> intro2_body, 'DAY CREW\nSTREAK' -> day_crew_streak
//   slide3 'POOLPOINTS' -> intro3_caption, 'Earn ' -> intro3_lead, 'rewards' -> intro3_keyword,
//     ' for every ride.' -> intro3_tail, subtitle -> intro3_body, 'POOLPOINTS THIS WEEK' -> points_this_week
//   chips '₹100 Fuel' -> chip_fuel, 'Chai on us' -> chip_chai, 'Metro ₹50' -> chip_metro
//   'Skip' -> skip, 'Next' -> next, 'Get started' -> get_started, 'I have an account' -> have_account
//
// Not translated on purpose: brand 'PoolUp', place names (Kompally, CMR Technical Campus,
// Suchitra, HITEC…), demo person names, server-provided quest/badge titles, '₹3,000' keyword.
// Note: Telugu/Hindi have no case, so .toUpperCase() / overline caps are no-ops there.

import 'strings_a.dart';
import 'strings_b.dart';
import 'strings_c.dart';
import 'strings_d.dart';
import 'strings_e.dart';
import 'strings_f.dart';
import 'strings_g.dart';
import 'strings_h.dart';
import 'strings_i.dart';
import 'strings_j.dart';
import 'strings_k.dart';
import 'strings_l.dart';
import 'strings_m.dart';

enum AppLang { en, te, hi }

String tr(String key, AppLang lang, [Map<String, Object> args = const {}]) {
  final m = _s[key] ?? extraA[key] ?? extraB[key] ?? extraC[key] ?? extraD[key] ?? extraE[key] ?? extraF[key] ?? extraG[key] ?? extraH[key] ?? extraI[key] ?? extraJ[key] ?? extraK[key] ?? extraL[key] ?? extraM[key];
  var out = m?[lang] ?? m?[AppLang.en] ?? key;
  args.forEach((k, v) => out = out.replaceAll('{$k}', '$v'));
  return out;
}

const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

const Map<String, Map<AppLang, String>> _s = {
  // ── home ──
  'good_morning': {_en: 'Good morning', _te: 'శుభోదయం', _hi: 'सुप्रभात'},
  'good_afternoon': {_en: 'Good afternoon', _te: 'నమస్కారం', _hi: 'नमस्ते'},
  'good_evening': {_en: 'Good evening', _te: 'శుభ సాయంత్రం', _hi: 'शुभ संध्या'},
  'greeting_name': {_en: '{greeting}, {name}', _te: '{greeting}, {name}', _hi: '{greeting}, {name}'},
  'confirmed_tomorrow': {_en: "Confirmed for tomorrow's pool!", _te: 'రేపటి పూల్‌కి కన్ఫర్మ్ అయింది!', _hi: 'कल के पूल के लिए कन्फर्म!'},
  'err_confirm': {_en: 'Could not confirm. Please try again.', _te: 'కన్ఫర్మ్ కాలేదు. మళ్ళీ ప్రయత్నించండి.', _hi: 'कन्फर्म नहीं हो सका। फिर से कोशिश करें।'},
  'err_dashboard': {_en: "Couldn't load your dashboard", _te: 'మీ డాష్‌బోర్డ్ లోడ్ కాలేదు', _hi: 'आपका डैशबोर्ड लोड नहीं हुआ'},
  'cmrtc_verified': {_en: 'CMRTC verified', _te: 'CMRTC ధృవీకరించబడింది', _hi: 'CMRTC सत्यापित'},
  'points_link': {_en: 'POINTS ›', _te: 'పాయింట్లు ›', _hi: 'पॉइंट्स ›'},
  'day_streak': {_en: 'DAY STREAK', _te: 'రోజుల స్ట్రీక్', _hi: 'दिन की स्ट्रीक'},
  'crew_days': {_en: 'Crew {n}d', _te: 'క్రూ {n} రోజులు', _hi: 'क्रू {n} दिन'},
  'best_days': {_en: 'Best {n}d', _te: 'ఉత్తమం {n} రోజులు', _hi: 'बेस्ट {n} दिन'},
  'freeze_one': {_en: '{n} freeze', _te: '{n} ఫ్రీజ్', _hi: '{n} फ्रीज़'},
  'freeze_many': {_en: '{n} freezes', _te: '{n} ఫ్రీజ్‌లు', _hi: '{n} फ्रीज़'},
  'your_line': {_en: 'YOUR LINE', _te: 'మీ రూట్', _hi: 'आपकी लाइन'},
  'no_line_yet': {_en: 'No line yet', _te: 'ఇంకా రూట్ లేదు', _hi: 'अभी कोई लाइन नहीं'},
  'no_line_body': {_en: 'Find verified commuters on your Hyderabad route and start your streak.', _te: 'మీ హైదరాబాద్ రూట్‌లో ధృవీకరించిన ప్రయాణికులను కనుగొని, మీ స్ట్రీక్ మొదలుపెట్టండి.', _hi: 'अपने हैदराबाद रूट पर सत्यापित यात्री ढूंढें और अपनी स्ट्रीक शुरू करें।'},
  'find_your_crew': {_en: 'Find your crew', _te: 'మీ క్రూని కనుగొనండి', _hi: 'अपनी क्रू ढूंढें'},
  'no_ride_scheduled': {_en: 'No ride scheduled', _te: 'రైడ్ షెడ్యూల్ కాలేదు', _hi: 'कोई राइड तय नहीं'},
  'completed': {_en: 'Completed', _te: 'పూర్తయింది', _hi: 'पूरी हुई'},
  'in_progress': {_en: 'In progress', _te: 'జరుగుతోంది', _hi: 'चल रही है'},
  'ready_at': {_en: 'Ready at {time}', _te: '{time}కి సిద్ధం', _hi: '{time} पर तैयार'},
  'pickup_caps': {_en: 'PICKUP', _te: 'పికప్', _hi: 'पिकअप'},
  'drop_caps': {_en: 'DROP', _te: 'డ్రాప్', _hi: 'ड्रॉप'},
  'im_in_tomorrow': {_en: "I'm in for tomorrow", _te: 'రేపు నేను వస్తాను', _hi: 'कल मैं आ रहा हूँ'},
  'open_ride': {_en: 'Open ride', _te: 'రైడ్ తెరవండి', _hi: 'राइड खोलें'},
  'find_crew': {_en: 'Find crew', _te: 'క్రూ కనుగొనండి', _hi: 'क्रू ढूंढें'},
  'view_crew': {_en: 'View crew', _te: 'క్రూ చూడండి', _hi: 'क्रू देखें'},
  'payments': {_en: 'Payments', _te: 'చెల్లింపులు', _hi: 'पेमेंट्स'},
  'your_impact': {_en: 'YOUR IMPACT', _te: 'మీ ప్రభావం', _hi: 'आपका असर'},
  'saved_caps': {_en: 'SAVED', _te: 'ఆదా', _hi: 'बचत'},
  'kg_co2': {_en: 'KG CO₂', _te: 'కిలో CO₂', _hi: 'किलो CO₂'},
  'km_pooled': {_en: 'KM POOLED', _te: 'పూల్ చేసిన కి.మీ', _hi: 'पूल किए किमी'},
  'weekly_quests': {_en: 'WEEKLY QUESTS', _te: 'వారపు క్వెస్ట్‌లు', _hi: 'साप्ताहिक क्वेस्ट'},
  'hyd_impact': {_en: 'Hyderabad impact', _te: 'హైదరాబాద్ ప్రభావం', _hi: 'हैदराबाद पर असर'},
  'hyd_impact_body': {_en: 'What every PoolUp rider saved together', _te: 'PoolUp రైడర్లందరూ కలిసి ఆదా చేసింది', _hi: 'सभी PoolUp राइडर्स ने मिलकर कितना बचाया'},
  'done': {_en: 'Done', _te: 'పూర్తి', _hi: 'पूरा'},
  'plus_pts': {_en: '+{n} pts', _te: '+{n} పాయింట్లు', _hi: '+{n} पॉइंट्स'},
  'ticker_saved': {_en: '₹{x} SAVED BY HYDERABAD POOLING', _te: 'హైదరాబాద్ పూలింగ్‌తో ₹{x} ఆదా', _hi: 'हैदराबाद पूलिंग से ₹{x} की बचत'},
  'ticker_co2': {_en: '{x} KG CO₂ CUT', _te: '{x} కిలో CO₂ తగ్గింది', _hi: '{x} किलो CO₂ कम'},
  'ticker_cars': {_en: '{x} CARS OFF ROAD TODAY', _te: 'ఈరోజు రోడ్డుపై {x} కార్లు తగ్గాయి', _hi: 'आज सड़क से {x} गाड़ियाँ कम'},
  'ticker_rides': {_en: '{x} RIDES', _te: '{x} రైడ్‌లు', _hi: '{x} राइड्स'},

  'h_confirmed': {_en: "Confirmed for tomorrow's pool", _te: 'రేపటి పూల్‌కి కన్ఫర్మ్ అయింది', _hi: 'कल के पूल के लिए कन्फर्म'},
  'h_theme_light': {_en: 'Switch to light theme', _te: 'లైట్ థీమ్‌కి మార్చండి', _hi: 'लाइट थीम पर जाएं'},
  'h_theme_dark': {_en: 'Switch to dark theme', _te: 'డార్క్ థీమ్‌కి మార్చండి', _hi: 'डार्क थीम पर जाएं'},
  'h_day_streak': {_en: 'day streak', _te: 'రోజుల స్ట్రీక్', _hi: 'दिन की स्ट्रीक'},
  'h_crew_days': {_en: 'Crew {n} days', _te: 'క్రూ {n} రోజులు', _hi: 'क्रू {n} दिन'},
  'h_best_days': {_en: 'Best {n} days', _te: 'ఉత్తమం {n} రోజులు', _hi: 'बेस्ट {n} दिन'},
  'h_no_crew': {_en: 'No crew yet', _te: 'ఇంకా క్రూ లేదు', _hi: 'अभी कोई क्रू नहीं'},
  'h_your_crew': {_en: 'Your crew', _te: 'మీ క్రూ', _hi: 'आपकी क्रू'},
  'h_member_one': {_en: '{n} member', _te: '{n} సభ్యుడు', _hi: '{n} सदस्य'},
  'h_member_many': {_en: '{n} members', _te: '{n} సభ్యులు', _hi: '{n} सदस्य'},
  'h_shared_streak': {_en: "Shared streak: if one person skips, the whole crew's streak breaks.", _te: 'ఉమ్మడి స్ట్రీక్: ఒక్కరు రాకపోయినా, మొత్తం క్రూ స్ట్రీక్ తెగిపోతుంది.', _hi: 'साझा स्ट्रीक: एक भी व्यक्ति छोड़े तो पूरी क्रू की स्ट्रीक टूट जाती है।'},
  'h_pin_checkin': {_en: 'PIN check-in', _te: 'PIN చెక్-ఇన్', _hi: 'PIN चेक-इन'},
  'h_your_impact': {_en: 'Your impact', _te: 'మీ ప్రభావం', _hi: 'आपका असर'},
  'h_saved': {_en: 'Saved', _te: 'ఆదా', _hi: 'बचत'},
  'h_kg_co2_cut': {_en: 'kg CO₂ cut', _te: 'కిలో CO₂ తగ్గింది', _hi: 'किलो CO₂ कम'},
  'h_km_pooled': {_en: 'km pooled', _te: 'పూల్ చేసిన కి.మీ', _hi: 'पूल किए किमी'},
  'h_weekly_quests': {_en: 'Weekly quests', _te: 'వారపు క్వెస్ట్‌లు', _hi: 'साप्ताहिक क्वेस्ट'},
  'h_live_impact': {_en: 'LIVE HYDERABAD IMPACT · SDG 11', _te: 'హైదరాబాద్ ప్రత్యక్ష ప్రభావం · SDG 11', _hi: 'हैदराबाद पर लाइव असर · SDG 11'},
  'h_see_all': {_en: 'See all', _te: 'అన్నీ చూడండి', _hi: 'सभी देखें'},
  'h_saved_pooling': {_en: 'Saved by pooling', _te: 'పూలింగ్‌తో ఆదా', _hi: 'पूलिंग से बचत'},
  'h_cars_off': {_en: 'Cars off road today', _te: 'ఈరోజు తగ్గిన కార్లు', _hi: 'आज सड़क से हटी गाड़ियाँ'},
  'h_rides_pooled': {_en: '{n} rides pooled across Hyderabad', _te: 'హైదరాబాద్ అంతటా {n} రైడ్‌లు పూల్ అయ్యాయి', _hi: 'पूरे हैदराबाद में {n} राइड्स पूल हुईं'},

  // ── login ──
  'err_send_otp': {_en: 'Could not send OTP. Please try again.', _te: 'OTP పంపలేకపోయాం. మళ్ళీ ప్రయత్నించండి.', _hi: 'OTP नहीं भेजा जा सका। फिर से कोशिश करें।'},
  'enter_otp': {_en: 'Enter the 4-digit OTP.', _te: '4 అంకెల OTP నమోదు చేయండి.', _hi: '4 अंकों का OTP डालें।'},
  'err_verify_otp': {_en: 'Could not verify OTP', _te: 'OTP ధృవీకరించలేకపోయాం', _hi: 'OTP सत्यापित नहीं हो सका'},
  'brand_city': {_en: 'POOLUP · HYDERABAD', _te: 'PoolUp · హైదరాబాద్', _hi: 'PoolUp · हैदराबाद'},
  'login_hero_lead': {_en: 'Pool daily.\nKeep the ', _te: 'రోజూ పూల్ చేయండి.\nకొనసాగించండి మీ ', _hi: 'रोज़ पूल करें।\nबनाए रखें अपनी '},
  'login_hero_keyword': {_en: 'streak.', _te: 'స్ట్రీక్.', _hi: 'स्ट्रीक।'},
  'mobile_number': {_en: 'MOBILE NUMBER', _te: 'మొబైల్ నంబర్', _hi: 'मोबाइल नंबर'},
  'err_mobile': {_en: 'Enter a valid 10-digit Indian mobile number', _te: 'సరైన 10 అంకెల మొబైల్ నంబర్ నమోదు చేయండి', _hi: 'सही 10 अंकों का मोबाइल नंबर डालें'},
  'send_otp': {_en: 'Send OTP', _te: 'OTP పంపండి', _hi: 'OTP भेजें'},
  'or_demo_ticket': {_en: 'OR HOP IN WITH A DEMO TICKET', _te: 'లేదా డెమో టికెట్‌తో ఎక్కండి', _hi: 'या डेमो टिकट से चढ़ें'},
  'demo_rider': {_en: 'Ravi · Rider', _te: 'రవి · రైడర్', _hi: 'रवि · राइडर'},
  'demo_driver': {_en: 'Sai Teja · Driver', _te: 'సాయి తేజ · డ్రైవర్', _hi: 'साई तेजा · ड्राइवर'},
  'verify_otp_caps': {_en: 'VERIFY OTP', _te: 'OTP ధృవీకరించండి', _hi: 'OTP सत्यापित करें'},
  'sent_to': {_en: 'Sent to +91 {phone}', _te: '+91 {phone}కి పంపాం', _hi: '+91 {phone} पर भेजा गया'},
  'demo_otp': {_en: 'Demo OTP: 1234', _te: 'డెమో OTP: 1234', _hi: 'डेमो OTP: 1234'},
  'verify_continue': {_en: 'Verify & Continue', _te: 'ధృవీకరించి కొనసాగండి', _hi: 'सत्यापित करें और आगे बढ़ें'},
  'change_number': {_en: 'Change number', _te: 'నంబర్ మార్చండి', _hi: 'नंबर बदलें'},
  'fill_1234': {_en: 'Fill 1234', _te: '1234 నింపండి', _hi: '1234 भरें'},
  'demo_ticket': {_en: 'DEMO TICKET', _te: 'డెమో టికెట్', _hi: 'डेमो टिकट'},
  'otp_one_tap': {_en: 'OTP 1234 · one tap', _te: 'OTP 1234 · ఒక్క ట్యాప్', _hi: 'OTP 1234 · एक टैप'},

  // ── today ride ──
  'err_today_ride': {_en: "Couldn't load today's ride.", _te: 'ఈరోజు రైడ్ లోడ్ కాలేదు.', _hi: 'आज की राइड लोड नहीं हुई।'},
  'enter_pin_digits': {_en: 'Enter all 4 PIN digits.', _te: 'PIN లోని 4 అంకెలు నమోదు చేయండి.', _hi: 'PIN के चारों अंक डालें।'},
  'checked_in_points': {_en: 'Checked in · +5 PoolPoints', _te: 'చెక్-ఇన్ అయింది · +5 PoolPoints', _hi: 'चेक-इन हो गया · +5 PoolPoints'},
  'err_checkin': {_en: 'Check-in failed', _te: 'చెక్-ఇన్ విఫలమైంది', _hi: 'चेक-इन नहीं हुआ'},
  'cant_make_it': {_en: "Can't make it today?", _te: 'ఈరోజు రాలేకపోతున్నారా?', _hi: 'आज नहीं आ पाएंगे?'},
  'cancel_warning': {_en: 'Cancelling close to departure affects your reliability score and notifies backup commuters.', _te: 'బయలుదేరే సమయానికి దగ్గరగా రద్దు చేస్తే మీ విశ్వసనీయత స్కోర్ తగ్గుతుంది, బ్యాకప్ ప్రయాణికులకు సమాచారం వెళ్తుంది.', _hi: 'निकलने के समय के पास कैंसल करने से आपका भरोसा स्कोर घटता है और बैकअप यात्रियों को सूचना जाती है।'},
  'stay_in_ride': {_en: 'Stay in ride', _te: 'రైడ్‌లోనే ఉండండి', _hi: 'राइड में रहें'},
  'cancel_ride': {_en: 'Cancel ride', _te: 'రైడ్ రద్దు చేయండి', _hi: 'राइड कैंसल करें'},
  'complete_ride': {_en: 'Complete Ride', _te: 'రైడ్ పూర్తి చేయండి', _hi: 'राइड पूरी करें'},
  'complete_ride_body': {_en: 'Enter any extra toll or pickup detour km. The server computes the exact cost split.', _te: 'అదనపు టోల్ లేదా పికప్ డిటూర్ కి.మీ నమోదు చేయండి. ఖచ్చితమైన ఖర్చు విభజన సర్వర్ లెక్కిస్తుంది.', _hi: 'कोई अतिरिक्त टोल या पिकअप डिटूर किमी डालें। सही खर्च बँटवारा सर्वर निकालेगा।'},
  'toll_rupee': {_en: 'Toll ₹', _te: 'టోల్ ₹', _hi: 'टोल ₹'},
  'detour_km': {_en: 'Detour km', _te: 'డిటూర్ కి.మీ', _hi: 'डिटूर किमी'},
  'km': {_en: 'km', _te: 'కి.మీ', _hi: 'किमी'},
  'submit_complete': {_en: 'Submit & Complete', _te: 'సమర్పించి పూర్తి చేయండి', _hi: 'सबमिट करें और पूरा करें'},
  'todays_ride': {_en: "Today's Ride", _te: 'ఈరోజు రైడ్', _hi: 'आज की राइड'},
  'crew_details': {_en: 'Crew Details', _te: 'క్రూ వివరాలు', _hi: 'क्रू की जानकारी'},
  'start_ride': {_en: 'Start Ride', _te: 'రైడ్ మొదలుపెట్టండి', _hi: 'राइड शुरू करें'},
  'no_ride_today': {_en: 'No ride today', _te: 'ఈరోజు రైడ్ లేదు', _hi: 'आज कोई राइड नहीं'},
  'no_ride_today_body': {_en: 'Plan your commute to get matched.', _te: 'మ్యాచ్ కావడానికి మీ ప్రయాణం ప్లాన్ చేయండి.', _hi: 'मैच होने के लिए अपना सफ़र प्लान करें।'},
  'plan_commute': {_en: 'Plan Commute', _te: 'ప్రయాణం ప్లాన్ చేయండి', _hi: 'सफ़र प्लान करें'},
  'rider_view': {_en: 'Rider View', _te: 'రైడర్ వ్యూ', _hi: 'राइडर व्यू'},
  'driver_view': {_en: 'Driver View', _te: 'డ్రైవర్ వ్యూ', _hi: 'ड्राइवर व्यू'},
  'todays_crew': {_en: "TODAY'S CREW", _te: 'ఈరోజు క్రూ', _hi: 'आज की क्रू'},
  'ride_status': {_en: 'RIDE STATUS', _te: 'రైడ్ స్థితి', _hi: 'राइड स्टेटस'},
  'booked': {_en: 'Booked', _te: 'బుక్ అయింది', _hi: 'बुक हुई'},
  'checked_in': {_en: 'Checked in', _te: 'చెక్-ఇన్ అయింది', _hi: 'चेक-इन हुआ'},
  'on_the_way': {_en: 'On the way', _te: 'దారిలో ఉంది', _hi: 'रास्ते में'},
  'arrived': {_en: 'Arrived', _te: 'చేరుకుంది', _hi: 'पहुँच गए'},
  'ride_pin': {_en: 'RIDE PIN', _te: 'రైడ్ PIN', _hi: 'राइड PIN'},
  'copy_pin': {_en: 'Copy PIN', _te: 'PIN కాపీ చేయండి', _hi: 'PIN कॉपी करें'},
  'pin_copied': {_en: 'PIN copied', _te: 'PIN కాపీ అయింది', _hi: 'PIN कॉपी हुआ'},
  'share_pin_hint': {_en: 'Share this PIN with your crew to verify check-in', _te: 'చెక్-ఇన్ ధృవీకరణకు ఈ PIN మీ క్రూతో పంచుకోండి', _hi: 'चेक-इन के लिए यह PIN अपनी क्रू को बताएं'},
  'crew_checkins': {_en: 'Crew check-ins', _te: 'క్రూ చెక్-ఇన్‌లు', _hi: 'क्रू चेक-इन'},
  'live_5s': {_en: 'LIVE · 5S', _te: 'లైవ్ · 5సె', _hi: 'लाइव · 5से'},
  'no_crew_members': {_en: 'No crew members yet.', _te: 'ఇంకా క్రూ సభ్యులు లేరు.', _hi: 'अभी क्रू में कोई नहीं।'},
  'pickup': {_en: 'Pickup', _te: 'పికప్', _hi: 'पिकअप'},
  'drop': {_en: 'Drop', _te: 'డ్రాప్', _hi: 'ड्रॉप'},
  'you_checked_in': {_en: 'You are checked in', _te: 'మీరు చెక్-ఇన్ అయ్యారు', _hi: 'आपका चेक-इन हो गया'},
  'enter_ride_pin': {_en: 'Enter 4-digit Ride PIN', _te: '4 అంకెల రైడ్ PIN నమోదు చేయండి', _hi: '4 अंकों का राइड PIN डालें'},
  'enjoy_commute': {_en: 'Enjoy your commute with {driver}! Wait for the driver to complete the ride.', _te: '{driver}తో మీ ప్రయాణం ఆనందించండి! డ్రైవర్ రైడ్ పూర్తి చేసే వరకు వేచి ఉండండి.', _hi: '{driver} के साथ सफ़र का मज़ा लें! ड्राइवर के राइड पूरी करने का इंतज़ार करें।'},
  'ask_driver_pin': {_en: "Ask your driver {driver} for today's Ride PIN (Demo PIN: {pin}).", _te: 'ఈరోజు రైడ్ PIN కోసం మీ డ్రైవర్ {driver}ని అడగండి (డెమో PIN: {pin}).', _hi: 'आज का राइड PIN अपने ड्राइवर {driver} से पूछें (डेमो PIN: {pin})।'},
  'checking_in': {_en: 'Checking in...', _te: 'చెక్-ఇన్ అవుతోంది...', _hi: 'चेक-इन हो रहा है...'},
  'check_in': {_en: 'Check In', _te: 'చెక్-ఇన్', _hi: 'चेक-इन'},
  'fill_demo_pin': {_en: 'Fill demo PIN ({pin})', _te: 'డెమో PIN నింపండి ({pin})', _hi: 'डेमो PIN भरें ({pin})'},
  'simulate_completion': {_en: 'Simulate Ride Completion', _te: 'రైడ్ పూర్తి అయినట్లు చూపించండి', _hi: 'राइड पूरी होने का सिमुलेशन'},
  'rider_n': {_en: 'Rider {n}', _te: 'రైడర్ {n}', _hi: 'राइडर {n}'},
  'no_show': {_en: 'No-show', _te: 'రాలేదు', _hi: 'नहीं आए'},
  'cancelled': {_en: 'Cancelled', _te: 'రద్దయింది', _hi: 'कैंसल'},
  'pending': {_en: 'Pending', _te: 'పెండింగ్', _hi: 'बाकी'},

  // ── ride complete ──
  'badge_7day': {_en: '7 Day Warrior', _te: '7 రోజుల యోధుడు', _hi: '7 दिन का योद्धा'},
  'badge_7day_body': {_en: 'Pooled 7 working days in a row without breaking.', _te: 'విరామం లేకుండా వరుసగా 7 పని రోజులు పూల్ చేశారు.', _hi: 'बिना रुके लगातार 7 कामकाजी दिन पूल किया।'},
  'ride_completed': {_en: 'RIDE COMPLETED', _te: 'రైడ్ పూర్తయింది', _hi: 'राइड पूरी हुई'},
  'awesome_pool': {_en: 'Awesome pool!', _te: 'అద్భుతమైన పూల్!', _hi: 'शानदार पूल!'},
  'points_earned': {_en: 'POOLPOINTS EARNED', _te: 'సంపాదించిన PoolPoints', _hi: 'कमाए PoolPoints'},
  'streak_caps': {_en: 'STREAK', _te: 'స్ట్రీక్', _hi: 'स्ट्रीक'},
  'personal_crew_streak': {_en: 'Personal & crew streak ({n} days)', _te: 'వ్యక్తిగత & క్రూ స్ట్రీక్ ({n} రోజులు)', _hi: 'निजी और क्रू स्ट्रीक ({n} दिन)'},
  'receipt': {_en: 'RECEIPT', _te: 'రసీదు', _hi: 'रसीद'},
  'saved_today': {_en: 'Saved today', _te: 'ఈరోజు ఆదా', _hi: 'आज की बचत'},
  'kg': {_en: 'kg', _te: 'కిలో', _hi: 'किलो'},
  'co2_avoided': {_en: 'CO₂ avoided', _te: 'తగ్గిన CO₂', _hi: 'CO₂ बचाया'},
  'new_badges': {_en: 'NEW BADGES', _te: 'కొత్త బ్యాడ్జ్‌లు', _hi: 'नए बैज'},
  'view_payments': {_en: 'View payments', _te: 'చెల్లింపులు చూడండి', _hi: 'पेमेंट्स देखें'},
  'pay_your_share': {_en: 'Pay your share ₹{amount}', _te: 'మీ వాటా ₹{amount} చెల్లించండి', _hi: 'अपना हिस्सा ₹{amount} चुकाएं'},
  'back_home': {_en: 'Back to Home', _te: 'హోమ్‌కి వెళ్ళండి', _hi: 'होम पर वापस'},
  'days_caps': {_en: 'DAYS', _te: 'రోజులు', _hi: 'दिन'},

  // ── split / UPI ──
  'err_split': {_en: "Couldn't load the fuel split.", _te: 'ఇంధన ఖర్చు విభజన లోడ్ కాలేదు.', _hi: 'ईंधन खर्च का बँटवारा लोड नहीं हुआ।'},
  'scan_upi': {_en: 'Scan with any UPI app', _te: 'ఏదైనా UPI యాప్‌తో స్కాన్ చేయండి', _hi: 'किसी भी UPI ऐप से स्कैन करें'},
  'amount_to': {_en: '₹{amount} to {name}', _te: '{name}కి ₹{amount}', _hi: '{name} को ₹{amount}'},
  'driver': {_en: 'Driver', _te: 'డ్రైవర్', _hi: 'ड्राइवर'},
  'close': {_en: 'Close', _te: 'మూసివేయండి', _hi: 'बंद करें'},
  'no_upi_app': {_en: 'No UPI app found on this device.', _te: 'ఈ డివైస్‌లో UPI యాప్ లేదు.', _hi: 'इस डिवाइस पर कोई UPI ऐप नहीं मिला।'},
  'marked_paid': {_en: 'Marked as paid! Waiting for driver.', _te: 'చెల్లించినట్లు గుర్తించాం! డ్రైవర్ కోసం వేచి ఉంది.', _hi: 'पेड मार्क हुआ! ड्राइवर का इंतज़ार है।'},
  'payment_settled': {_en: 'Payment settled ✓', _te: 'చెల్లింపు పూర్తయింది ✓', _hi: 'पेमेंट सेटल ✓'},
  'raise_dispute_caps': {_en: 'RAISE DISPUTE', _te: 'వివాదం లేవనెత్తండి', _hi: 'शिकायत दर्ज करें'},
  'what_went_wrong': {_en: 'What went wrong?', _te: 'ఏం తప్పు జరిగింది?', _hi: 'क्या गड़बड़ हुई?'},
  'reason': {_en: 'Reason', _te: 'కారణం', _hi: 'वजह'},
  'wrong_distance': {_en: 'Wrong distance', _te: 'దూరం తప్పు', _hi: 'दूरी गलत'},
  'toll_not_taken': {_en: 'Toll not taken', _te: 'టోల్ వెళ్ళలేదు', _hi: 'टोल नहीं लिया'},
  'did_not_ride': {_en: 'Did not ride', _te: 'రైడ్‌కి రాలేదు', _hi: 'राइड नहीं की'},
  'other': {_en: 'Other', _te: 'ఇతర', _hi: 'अन्य'},
  'note': {_en: 'Note', _te: 'గమనిక', _hi: 'नोट'},
  'dispute_hint': {_en: 'Add details for the driver...', _te: 'డ్రైవర్ కోసం వివరాలు రాయండి...', _hi: 'ड्राइवर के लिए जानकारी लिखें...'},
  'submit_dispute': {_en: 'Submit dispute', _te: 'వివాదం సమర్పించండి', _hi: 'शिकायत भेजें'},
  'dispute_submitted': {_en: 'Dispute submitted.', _te: 'వివాదం సమర్పించాం.', _hi: 'शिकायत भेज दी गई।'},
  'fare_split': {_en: 'Fuel split', _te: 'ఇంధన ఖర్చు విభజన', _hi: 'ईंधन खर्च बँटवारा'},
  'all_payments': {_en: 'All Payments', _te: 'అన్ని చెల్లింపులు', _hi: 'सभी पेमेंट्स'},
  'split_not_found': {_en: 'Split not found', _te: 'విభజన దొరకలేదు', _hi: 'बँटवारा नहीं मिला'},
  'all_settled': {_en: "You're all settled up ✓", _te: 'మీ లెక్కలన్నీ సరిపోయాయి ✓', _hi: 'आपका सब हिसाब साफ़ ✓'},
  'distance': {_en: 'Distance', _te: 'దూరం', _hi: 'दूरी'},
  'vehicle_mileage': {_en: 'Vehicle mileage', _te: 'వాహన మైలేజ్', _hi: 'गाड़ी का माइलेज'},
  'petrol_rate': {_en: 'Petrol rate', _te: 'పెట్రోల్ ధర', _hi: 'पेट्रोल रेट'},
  'fuel_cost': {_en: 'Fuel cost', _te: 'ఇంధన ఖర్చు', _hi: 'ईंधन खर्च'},
  'toll': {_en: 'Toll', _te: 'టోల్', _hi: 'टोल'},
  'detour': {_en: 'Detour', _te: 'డిటూర్', _hi: 'डिटूर'},
  'total_ride_cost': {_en: 'Total ride cost', _te: 'మొత్తం రైడ్ ఖర్చు', _hi: 'राइड का कुल खर्च'},
  'shared_among': {_en: 'Shared among', _te: 'పంచుకున్నవారు', _hi: 'किसमें बँटा'},
  'people_driver_share': {_en: '{n} people (driver pays own share)', _te: '{n} మంది (డ్రైవర్ తన వాటా చెల్లిస్తారు)', _hi: '{n} लोग (ड्राइवर अपना हिस्सा देता है)'},
  'your_share': {_en: 'Your share', _te: 'మీ వాటా', _hi: 'आपका हिस्सा'},
  'pay_upi': {_en: 'Pay with UPI', _te: 'UPIతో చెల్లించండి', _hi: 'UPI से पे करें'},
  'ive_paid': {_en: "I've Paid", _te: 'నేను చెల్లించాను', _hi: 'मैंने पे कर दिया'},
  'confirm_received': {_en: 'Confirm Received (Driver)', _te: 'అందినట్లు నిర్ధారించండి (డ్రైవర్)', _hi: 'मिलने की पुष्टि करें (ड्राइवर)'},
  'raise_dispute': {_en: 'Raise dispute', _te: 'వివాదం లేవనెత్తండి', _hi: 'शिकायत करें'},
  'unpaid': {_en: 'Unpaid', _te: 'చెల్లించలేదు', _hi: 'बकाया'},
  'awaiting_driver': {_en: 'Awaiting driver', _te: 'డ్రైవర్ కోసం వేచి ఉంది', _hi: 'ड्राइवर का इंतज़ार'},
  'settled': {_en: 'Settled', _te: 'సెటిల్ అయింది', _hi: 'सेटल'},
  'disputed': {_en: 'Disputed', _te: 'వివాదంలో ఉంది', _hi: 'विवादित'},
  'payable_to': {_en: 'Payable to {name}', _te: '{name}కి చెల్లించాలి', _hi: '{name} को देना है'},
  'breakdown': {_en: 'TRANSPARENT BREAKDOWN', _te: 'పారదర్శక వివరాలు', _hi: 'पारदर्शी हिसाब'},
  'cost_sharing_note': {_en: 'Cost-sharing only. PoolUp never adds a profit fare.', _te: 'కేవలం ఖర్చు పంపకం మాత్రమే. PoolUp ఎప్పుడూ లాభం కోసం ఛార్జీ వేయదు.', _hi: 'सिर्फ़ खर्च का बँटवारा। PoolUp कभी मुनाफ़े का किराया नहीं जोड़ता।'},

  // ── voice reminder ──
  'err_reminder': {_en: 'Could not play the reminder', _te: 'రిమైండర్ ప్లే కాలేదు', _hi: 'रिमाइंडर नहीं चल सका'},
  'voice_reminder': {_en: 'Voice reminder', _te: 'వాయిస్ రిమైండర్', _hi: 'वॉइस रिमाइंडर'},
  'voice_reminder_body': {_en: "Hear tomorrow's ride reminder in your language.", _te: 'రేపటి రైడ్ రిమైండర్‌ను మీ భాషలో వినండి.', _hi: 'कल की राइड का रिमाइंडर अपनी भाषा में सुनें।'},
  'loading': {_en: 'Loading...', _te: 'లోడ్ అవుతోంది...', _hi: 'लोड हो रहा है...'},
  'play_reminder': {_en: 'Play reminder', _te: 'రిమైండర్ ప్లే చేయండి', _hi: 'रिमाइंडर चलाएं'},

  // ── nav ──
  'nav_home': {_en: 'Home', _te: 'హోమ్', _hi: 'होम'},
  'nav_rides': {_en: 'Rides', _te: 'రైడ్‌లు', _hi: 'राइड्स'},
  'nav_ranks': {_en: 'Ranks', _te: 'ర్యాంకులు', _hi: 'रैंक'},
  'nav_rewards': {_en: 'Rewards', _te: 'రివార్డులు', _hi: 'इनाम'},
  'nav_profile': {_en: 'Profile', _te: 'ప్రొఫైల్', _hi: 'प्रोफ़ाइल'},

  // ── intro ──
  'tagline': {_en: 'POOL DAILY. KEEP THE STREAK.', _te: 'రోజూ పూల్ చేయండి. స్ట్రీక్ కొనసాగించండి.', _hi: 'रोज़ पूल करें। स्ट्रीक बनाए रखें।'},
  'intro1_caption': {_en: 'DAILY ROUTE', _te: 'రోజువారీ రూట్', _hi: 'रोज़ का रूट'},
  'intro1_lead': {_en: 'Pool daily. Save ', _te: 'రోజూ పూల్ చేయండి. ఆదా చేయండి ', _hi: 'रोज़ पूल करें। बचाएं '},
  'intro1_tail': {_en: '/month.', _te: '/నెల.', _hi: '/महीना।'},
  'intro1_body': {_en: 'Match with verified Hyderabad commuters on your exact daily route and split fuel fairly.', _te: 'మీ రోజువారీ రూట్‌లోనే ధృవీకరించిన హైదరాబాద్ ప్రయాణికులతో జత కట్టి, ఇంధన ఖర్చు న్యాయంగా పంచుకోండి.', _hi: 'अपने रोज़ के रूट पर सत्यापित हैदराबाद यात्रियों से मैच करें और ईंधन का खर्च बराबर बाँटें।'},
  'intro1_fare': {_en: '≈ ₹48/RIDE · COST-SHARING ONLY', _te: '≈ ₹48/రైడ్ · కేవలం ఖర్చు పంపకం', _hi: '≈ ₹48/राइड · सिर्फ़ खर्च बँटवारा'},
  'intro2_caption': {_en: 'COMMUTE CREW', _te: 'కమ్యూట్ క్రూ', _hi: 'कम्यूट क्रू'},
  'intro2_lead': {_en: 'Keep the ', _te: 'మీ క్రూతో ', _hi: 'अपनी क्रू के साथ '},
  'intro2_keyword': {_en: 'streak', _te: 'స్ట్రీక్', _hi: 'स्ट्रीक'},
  'intro2_tail': {_en: ' with your crew.', _te: ' కొనసాగించండి.', _hi: ' बनाए रखें।'},
  'intro2_body': {_en: 'Join a recurring Commute Crew. Show up on time with your 4-digit ride PIN and build your streak together.', _te: 'రెగ్యులర్ కమ్యూట్ క్రూలో చేరండి. మీ 4 అంకెల రైడ్ PINతో సమయానికి రండి, కలిసి స్ట్రీక్ పెంచుకోండి.', _hi: 'एक नियमित कम्यूट क्रू से जुड़ें। अपने 4 अंकों के राइड PIN के साथ समय पर आएं और मिलकर स्ट्रीक बनाएं।'},
  'day_crew_streak': {_en: 'DAY CREW\nSTREAK', _te: 'రోజుల క్రూ\nస్ట్రీక్', _hi: 'दिन की क्रू\nस्ट्रीक'},
  'intro3_caption': {_en: 'POOLPOINTS', _te: 'PoolPoints', _hi: 'PoolPoints'},
  'intro3_lead': {_en: 'Earn ', _te: 'ప్రతి రైడ్‌కి ', _hi: 'हर राइड पर '},
  'intro3_keyword': {_en: 'rewards', _te: 'రివార్డులు', _hi: 'इनाम'},
  'intro3_tail': {_en: ' for every ride.', _te: ' పొందండి.', _hi: ' कमाएं।'},
  'intro3_body': {_en: 'Collect PoolPoints, unlock badges, climb your college or office leaderboard, and redeem real vouchers.', _te: 'PoolPoints సేకరించండి, బ్యాడ్జ్‌లు అన్‌లాక్ చేయండి, మీ కాలేజీ లేదా ఆఫీస్ లీడర్‌బోర్డ్‌లో పైకి ఎక్కండి, నిజమైన వోచర్లు పొందండి.', _hi: 'PoolPoints जमा करें, बैज अनलॉक करें, अपने कॉलेज या ऑफ़िस लीडरबोर्ड में ऊपर जाएं और असली वाउचर पाएं।'},
  'points_this_week': {_en: 'POOLPOINTS THIS WEEK', _te: 'ఈ వారం PoolPoints', _hi: 'इस हफ़्ते PoolPoints'},
  'chip_fuel': {_en: '₹100 Fuel', _te: '₹100 ఇంధనం', _hi: '₹100 फ़्यूल'},
  'chip_chai': {_en: 'Chai on us', _te: 'చాయ్ మాది', _hi: 'चाय हमारी तरफ़ से'},
  'chip_metro': {_en: 'Metro ₹50', _te: 'మెట్రో ₹50', _hi: 'मेट्रो ₹50'},
  'skip': {_en: 'Skip', _te: 'దాటవేయండి', _hi: 'छोड़ें'},
  'next': {_en: 'Next', _te: 'తదుపరి', _hi: 'आगे'},
  'get_started': {_en: 'Get started', _te: 'మొదలుపెట్టండి', _hi: 'शुरू करें'},
  'have_account': {_en: 'I have an account', _te: 'నాకు ఖాతా ఉంది', _hi: 'मेरा अकाउंट है'},
  // ── signature components (lib/design/signature.dart) ──
  'crew_line_caps': {_en: 'YOUR CREW LINE', _te: 'మీ క్రూ లైన్', _hi: 'आपकी क्रू लाइन'},
  'day_crew_streak_l': {_en: 'day crew streak', _te: 'రోజుల క్రూ స్ట్రీక్', _hi: 'दिन की क्रू स्ट्रीक'},
  'best_shared': {_en: 'Best {best} days. One streak, shared by {n}.', _te: 'ఉత్తమం {best} రోజులు. {n} మందికి ఒకే స్ట్రీక్.', _hi: 'बेस्ट {best} दिन। {n} लोगों की एक स्ट्रीक।'},
  'line_rule': {_en: 'Miss one day and the line breaks for all {n} of you.', _te: 'ఒక్క రోజు మిస్ అయితే {n} మందికీ లైన్ తెగిపోతుంది.', _hi: 'एक दिन छूटा तो {n} लोगों की लाइन टूट जाएगी।'},
  'st_driver': {_en: 'Pickup', _te: 'పికప్', _hi: 'पिकअप'},
  'st_in': {_en: 'Confirmed', _te: 'కన్ఫర్మ్', _hi: 'कन्फर्म'},
  'st_checked': {_en: 'Checked in', _te: 'చెక్-ఇన్', _hi: 'चेक-इन'},
  'st_waiting': {_en: 'Waiting', _te: 'వేచి ఉంది', _hi: 'इंतज़ार'},
  'st_missed': {_en: 'Missed', _te: 'మిస్', _hi: 'छूटा'},
  'st_drop': {_en: 'Drop', _te: 'డ్రాప్', _hi: 'ड्रॉप'},
  'fuel_share_caps': {_en: 'FUEL SHARE TICKET', _te: 'ఇంధన వాటా టికెట్', _hi: 'फ़्यूल शेयर टिकट'},
  'your_fuel_share': {_en: 'Your fuel share', _te: 'మీ ఇంధన వాటా', _hi: 'आपका फ़्यूल शेयर'},
  'split_ways': {_en: 'Split {n} ways to the rupee. Cost-sharing, never a fare.', _te: '{n} మందికి సమానంగా. ఖర్చు పంపకం, ఛార్జీ కాదు.', _hi: '{n} लोगों में बराबर। खर्च बांटना, किराया नहीं।'},
  'settled_upi': {_en: 'Settled via UPI', _te: 'UPI ద్వారా చెల్లించారు', _hi: 'UPI से चुकाया'},
  'qr_at_drop': {_en: 'UPI QR at the drop', _te: 'డ్రాప్ దగ్గర UPI QR', _hi: 'ड्रॉप पर UPI QR'},
  'tonight_caps': {_en: 'TONIGHT, 9:00 PM', _te: 'ఈ రాత్రి 9 గంటలకు', _hi: 'आज रात 9 बजे'},
  'poolup_calls': {_en: 'PoolUp calls you', _te: 'PoolUp మీకు కాల్ చేస్తుంది', _hi: 'PoolUp आपको कॉल करेगा'},
  'call_body': {_en: "A spoken reminder for tomorrow's ride, in your language. Tap the green button to hear it.", _te: 'రేపటి రైడ్ గురించి మీ భాషలో గుర్తు చేస్తుంది.', _hi: 'कल की राइड की याद, आपकी भाषा में।'},
  'live_impact_caps': {_en: 'LIVE HYDERABAD IMPACT', _te: 'హైదరాబాద్ లైవ్ ప్రభావం', _hi: 'हैदराबाद लाइव असर'},
  'imp_saved': {_en: 'saved by pooling', _te: 'పూలింగ్‌తో ఆదా', _hi: 'पूलिंग से बचत'},
  'imp_co2': {_en: 'kg CO₂ cut', _te: 'kg CO₂ తగ్గింది', _hi: 'kg CO₂ कम'},
  'imp_cars': {_en: 'cars off road today', _te: 'ఈరోజు తగ్గిన కార్లు', _hi: 'आज कम कारें'},
};
