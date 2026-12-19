import 'strings.dart';

const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

// Group H: voice assistant ("Talk to PoolUp") and the listening reminder call.
const Map<String, Map<AppLang, String>> extraH = {
  'v_title': {
    _en: 'Talk to PoolUp',
    _te: 'PoolUpతో మాట్లాడండి',
    _hi: 'PoolUp से बात करें',
  },
  'v_open': {
    _en: 'Talk to PoolUp',
    _te: 'PoolUpతో మాట్లాడండి',
    _hi: 'PoolUp से बात करें',
  },
  'v_hint': {
    _en: 'Tap the mic and speak in English, Hindi or Telugu.',
    _te: 'మైక్ నొక్కి తెలుగు, హిందీ లేదా ఇంగ్లీష్‌లో మాట్లాడండి.',
    _hi: 'माइक दबाएँ और हिंदी, तेलुगु या अंग्रेज़ी में बोलें।',
  },
  'v_listening': {_en: 'Listening', _te: 'వింటున్నాం', _hi: 'सुन रहे हैं'},
  'v_tap_to_talk': {
    _en: 'Tap to talk',
    _te: 'మాట్లాడటానికి నొక్కండి',
    _hi: 'बोलने के लिए दबाएँ',
  },
  'v_tap_to_stop': {
    _en: 'Tap to stop',
    _te: 'ఆపడానికి నొక్కండి',
    _hi: 'रोकने के लिए दबाएँ',
  },
  'v_no_mic': {
    _en: 'Voice input is not available in this browser. Type instead.',
    _te: 'ఈ బ్రౌజర్‌లో వాయిస్ ఇన్‌పుట్ లేదు. టైప్ చేయండి.',
    _hi: 'इस ब्राउज़र में वॉइस इनपुट उपलब्ध नहीं है। टाइप करें।',
  },
  'v_type_hint': {
    _en: 'Type a command',
    _te: 'కమాండ్ టైప్ చేయండి',
    _hi: 'कमांड टाइप करें',
  },
  'v_send': {_en: 'Send', _te: 'పంపండి', _hi: 'भेजें'},
  'v_try': {_en: 'TRY SAYING', _te: 'ఇలా చెప్పండి', _hi: 'ऐसे बोलें'},
  'v_chip_in': {
    _en: "I'm in tomorrow",
    _te: 'రేపు వస్తాను',
    _hi: 'कल आ रहा हूँ',
  },
  'v_chip_out': {_en: 'Not coming', _te: 'రేపు రాను', _hi: 'कल नहीं आऊंगा'},
  'v_chip_now': {
    _en: 'Missed my bus',
    _te: 'బస్ మిస్ అయింది',
    _hi: 'बस छूट गई',
  },
  'v_chip_save': {
    _en: 'How much did I save',
    _te: 'ఎంత ఆదా చేశాను',
    _hi: 'कितना बचाया',
  },
  'v_chip_streak': {_en: 'My streak', _te: 'నా స్ట్రీక్', _hi: 'मेरी स्ट्रीक'},
  'v_chip_when': {
    _en: 'When is my ride',
    _te: 'నా రైడ్ ఎప్పుడు',
    _hi: 'मेरी राइड कब है',
  },
  'v_chip_sos': {_en: 'Help', _te: 'సహాయం', _hi: 'मदद'},
  'v_you': {_en: 'You', _te: 'మీరు', _hi: 'आप'},
  'v_poolup': {_en: 'PoolUp', _te: 'PoolUp', _hi: 'PoolUp'},
  'v_greet': {
    _en: 'Hi {name}. Ask me about your ride, your savings or your streak.',
    _te: 'నమస్తే {name}. మీ రైడ్, ఆదా లేదా స్ట్రీక్ గురించి అడగండి.',
    _hi: 'नमस्ते {name}। अपनी राइड, बचत या स्ट्रीक के बारे में पूछिए।',
  },
  // replies
  'v_r_confirmed': {
    _en: "Done. You're in for tomorrow's ride. Your crew has been told.",
    _te: 'సరే. రేపటి రైడ్‌కి మీరు కన్ఫర్మ్ అయ్యారు. మీ క్రూకి తెలియజేశాం.',
    _hi: 'हो गया। कल की राइड के लिए आप कन्फर्म हैं। आपकी क्रू को बता दिया है।',
  },
  'v_r_declined': {
    _en: "Okay, I've marked you as not coming tomorrow.",
    _te: 'సరే, రేపు మీరు రావడం లేదని నమోదు చేశాం.',
    _hi: 'ठीक है, कल के लिए आपको नहीं आ रहे मार्क कर दिया है।',
  },
  'v_r_no_crew': {
    _en:
        "You don't have a crew for tomorrow yet. Plan your commute to get matched.",
    _te:
        'రేపటికి మీకు ఇంకా క్రూ లేదు. మ్యాచ్ కావడానికి మీ ప్రయాణం ప్లాన్ చేయండి.',
    _hi:
        'कल के लिए अभी आपकी कोई क्रू नहीं है। मैच होने के लिए अपना सफ़र प्लान करें।',
  },
  'v_r_ride_now': {
    _en: 'Opening Ride now. Drivers on your route will see your request.',
    _te:
        'ఇప్పుడే రైడ్ తెరుస్తున్నాం. మీ దారిలోని డ్రైవర్లు మీ అభ్యర్థన చూస్తారు.',
    _hi: 'अभी राइड खोल रहे हैं। आपके रास्ते के ड्राइवर आपकी रिक्वेस्ट देखेंगे।',
  },
  'v_r_sos': {
    _en: 'Opening the safety centre. Hold the SOS button if you need help.',
    _te:
        'సేఫ్టీ సెంటర్ తెరుస్తున్నాం. సహాయం కావాలంటే SOS బటన్ నొక్కి పట్టుకోండి.',
    _hi: 'सेफ़्टी सेंटर खोल रहे हैं। मदद चाहिए तो SOS बटन दबाकर रखें।',
  },
  'v_r_savings': {
    _en:
        'You have saved {money} rupees and cut {co2} kilograms of CO2 over {rides} pooled rides.',
    _te:
        '{rides} పూల్ రైడ్‌లలో మీరు {money} రూపాయలు ఆదా చేశారు, {co2} కిలోల CO2 తగ్గించారు.',
    _hi:
        '{rides} पूल राइड्स में आपने {money} रुपये बचाए और {co2} किलो CO2 कम किया।',
  },
  'v_r_streak': {
    _en:
        'Your crew streak is {crew} days and your own streak is {mine} days. Keep it going.',
    _te:
        'మీ క్రూ స్ట్రీక్ {crew} రోజులు, మీ స్ట్రీక్ {mine} రోజులు. కొనసాగించండి.',
    _hi:
        'आपकी क्रू स्ट्रीक {crew} दिन की है और आपकी अपनी स्ट्रीक {mine} दिन की। इसे जारी रखिए।',
  },
  'v_r_streak_solo': {
    _en: 'Your streak is {mine} days. Join a crew to start a shared streak.',
    _te: 'మీ స్ట్రీక్ {mine} రోజులు. ఉమ్మడి స్ట్రీక్ కోసం క్రూలో చేరండి.',
    _hi: 'आपकी स्ट्रीक {mine} दिन की है। साझा स्ट्रीक के लिए क्रू से जुड़िए।',
  },
  'v_r_when': {
    _en: 'Your crew {crew} leaves at {time} {day}. Your driver is {driver}.',
    _te: 'మీ క్రూ {crew} {day} {time}కి బయలుదేరుతుంది. మీ డ్రైవర్ {driver}.',
    _hi:
        'आपकी क्रू {crew} {day} {time} बजे निकलेगी। आपके ड्राइवर {driver} हैं।',
  },
  'v_r_unknown': {
    _en:
        "Sorry, I didn't catch that. Try: I'm in tomorrow, missed my bus, or how much did I save.",
    _te:
        'క్షమించండి, అర్థం కాలేదు. ఇలా చెప్పండి: రేపు వస్తాను, బస్ మిస్ అయింది, లేదా ఎంత ఆదా చేశాను.',
    _hi:
        'माफ़ कीजिए, समझ नहीं आया। ऐसे बोलें: कल आ रहा हूँ, बस छूट गई, या कितना बचाया।',
  },
  'v_r_error': {
    _en: "I couldn't reach PoolUp right now. Please try again.",
    _te: 'ఇప్పుడు PoolUpని చేరుకోలేకపోయాం. మళ్ళీ ప్రయత్నించండి.',
    _hi: 'अभी PoolUp से जुड़ नहीं पाए। फिर से कोशिश करें।',
  },
  // reminder call listening step
  'v_call_listening': {
    _en: 'Say yes or no',
    _te: 'అవును లేదా లేదు అని చెప్పండి',
    _hi: 'हाँ या ना बोलिए',
  },
  'v_call_heard': {
    _en: 'Heard: "{text}"',
    _te: 'విన్నది: "{text}"',
    _hi: 'सुना: "{text}"',
  },
  'v_call_confirmed': {
    _en: 'Confirmed by voice',
    _te: 'వాయిస్‌తో కన్ఫర్మ్ అయింది',
    _hi: 'आवाज़ से कन्फर्म',
  },
  'v_call_declined': {
    _en: 'Marked not coming',
    _te: 'రావడం లేదని నమోదైంది',
    _hi: 'नहीं आ रहे मार्क किया',
  },
  'v_call_unclear': {
    _en: "Didn't catch a yes or no. Tap to answer.",
    _te: 'అవును/లేదు వినిపించలేదు. నొక్కి జవాబు ఇవ్వండి.',
    _hi: 'हाँ या ना सुनाई नहीं दिया। दबाकर जवाब दें।',
  },
  'v_call_answer': {
    _en: 'Answer the call',
    _te: 'కాల్‌కి జవాబు ఇవ్వండి',
    _hi: 'कॉल का जवाब दें',
  },
  'v_yes': {_en: 'Yes, coming', _te: 'అవును, వస్తాను', _hi: 'हाँ, आ रहा हूँ'},
  'v_no': {_en: 'No', _te: 'రాను', _hi: 'नहीं'},
  'v_listen_again': {
    _en: 'Listen again',
    _te: 'మళ్ళీ వినండి',
    _hi: 'फिर से सुनें',
  },
};
