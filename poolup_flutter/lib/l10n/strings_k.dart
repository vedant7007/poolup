import 'strings.dart';

const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

// Group K: conversational voice assistant.
const Map<String, Map<AppLang, String>> extraK = {
  'k_title': {
    _en: 'Talk to PoolUp',
    _te: 'PoolUp తో మాట్లాడండి',
    _hi: 'PoolUp से बात करें',
  },
  'k_greet': {
    _en: 'Hello {name}. I am PoolUp. Tap the big circle and tell me what you need, or type below.',
    _te: 'నమస్కారం {name}. నేను PoolUp. పెద్ద వృత్తాన్ని తాకి మీకు ఏం కావాలో చెప్పండి, లేదా కింద టైప్ చేయండి.',
    _hi: 'नमस्ते {name}। मैं PoolUp हूँ। बड़े गोले को छूकर बताइए आपको क्या चाहिए, या नीचे लिखिए।',
  },
  'k_greet_spoken': {
    _en: 'Hello {name}. How can I help you?',
    _te: 'నమస్కారం {name}. నేను మీకు ఎలా సహాయం చేయగలను?',
    _hi: 'नमस्ते {name}। मैं आपकी क्या मदद करूँ?',
  },
  'k_state_idle': {
    _en: 'Tap the circle to talk',
    _te: 'మాట్లాడటానికి వృత్తాన్ని తాకండి',
    _hi: 'बोलने के लिए गोले को छुएं',
  },
  'k_state_listening': {
    _en: 'Listening. Please speak now.',
    _te: 'వింటున్నాను. ఇప్పుడు మాట్లాడండి.',
    _hi: 'सुन रहा हूँ। अब बोलिए।',
  },
  'k_state_thinking': {
    _en: 'Thinking',
    _te: 'ఆలోచిస్తున్నాను',
    _hi: 'सोच रहा हूँ',
  },
  'k_state_speaking': {
    _en: 'Speaking. Tap the circle to interrupt.',
    _te: 'మాట్లాడుతున్నాను. ఆపడానికి వృత్తాన్ని తాకండి.',
    _hi: 'बोल रहा हूँ। रोकने के लिए गोले को छुएं।',
  },
  'k_state_error': {
    _en: 'Something went wrong. Tap the circle to try again.',
    _te: 'ఏదో తప్పు జరిగింది. మళ్లీ ప్రయత్నించడానికి వృత్తాన్ని తాకండి.',
    _hi: 'कुछ गड़बड़ हुई। फिर से कोशिश करने के लिए गोले को छुएं।',
  },
  'k_sem_start': {
    _en: 'Start talking to PoolUp',
    _te: 'PoolUp తో మాట్లాడటం ప్రారంభించండి',
    _hi: 'PoolUp से बात शुरू करें',
  },
  'k_sem_stop': {
    _en: 'Stop listening',
    _te: 'వినడం ఆపండి',
    _hi: 'सुनना बंद करें',
  },
  'k_sem_interrupt': {
    _en: 'Stop speaking and let me talk',
    _te: 'మాట్లాడటం ఆపి నన్ను మాట్లాడనివ్వండి',
    _hi: 'बोलना रोकें और मुझे बोलने दें',
  },
  'k_sem_cancel': {
    _en: 'Cancel this question',
    _te: 'ఈ ప్రశ్నను రద్దు చేయండి',
    _hi: 'यह सवाल रद्द करें',
  },
  'k_no_mic': {
    _en: 'Voice input is not available on this device. You can type below.',
    _te: 'ఈ పరికరంలో వాయిస్ ఇన్‌పుట్ అందుబాటులో లేదు. కింద టైప్ చేయవచ్చు.',
    _hi: 'इस डिवाइस पर आवाज़ से बोलना उपलब्ध नहीं है। आप नीचे लिख सकते हैं।',
  },
  'k_mic_blocked': {
    _en: 'Microphone access is blocked. Please allow it in settings, or type below.',
    _te: 'మైక్రోఫోన్ అనుమతి లేదు. సెట్టింగ్స్‌లో అనుమతించండి, లేదా కింద టైప్ చేయండి.',
    _hi: 'माइक्रोफ़ोन की अनुमति नहीं है। सेटिंग्स में अनुमति दें, या नीचे लिखें।',
  },
  'k_retry_prompt': {
    _en: 'Sorry, I did not catch that. Please say it again.',
    _te: 'క్షమించండి, నాకు వినిపించలేదు. దయచేసి మళ్లీ చెప్పండి.',
    _hi: 'माफ़ कीजिए, मैं समझ नहीं पाया। कृपया फिर से बोलिए।',
  },
  'k_gave_up': {
    _en: 'I could not hear you. Tap the circle when you are ready.',
    _te: 'మీ మాట వినిపించలేదు. సిద్ధంగా ఉన్నప్పుడు వృత్తాన్ని తాకండి.',
    _hi: 'मुझे आपकी आवाज़ नहीं सुनाई दी। तैयार हों तो गोले को छुएं।',
  },
  'k_net_error': {
    _en: 'I could not reach PoolUp right now. Please check your internet and try again.',
    _te: 'ఇప్పుడు PoolUp కి కనెక్ట్ కాలేకపోయాను. ఇంటర్నెట్ చూసి మళ్లీ ప్రయత్నించండి.',
    _hi: 'अभी PoolUp से जुड़ नहीं पाया। इंटरनेट देखकर फिर से कोशिश करें।',
  },
  'k_login_needed': {
    _en: 'Please log in first, then talk to me.',
    _te: 'ముందు లాగిన్ అవ్వండి, తర్వాత నాతో మాట్లాడండి.',
    _hi: 'पहले लॉग इन करें, फिर मुझसे बात करें।',
  },
  'k_type_hint': {
    _en: 'Or type your question',
    _te: 'లేదా మీ ప్రశ్న టైప్ చేయండి',
    _hi: 'या अपना सवाल लिखें',
  },
  'k_send': {_en: 'Send', _te: 'పంపండి', _hi: 'भेजें'},
  'k_new_chat': {
    _en: 'New conversation',
    _te: 'కొత్త సంభాషణ',
    _hi: 'नई बातचीत',
  },
  'k_new_chat_done': {
    _en: 'Started a new conversation.',
    _te: 'కొత్త సంభాషణ ప్రారంభమైంది.',
    _hi: 'नई बातचीत शुरू हुई।',
  },
  'k_mute': {
    _en: 'Turn off spoken replies',
    _te: 'మాట్లాడే జవాబులు ఆపండి',
    _hi: 'बोलकर जवाब बंद करें',
  },
  'k_unmute': {
    _en: 'Turn on spoken replies',
    _te: 'మాట్లాడే జవాబులు ఆన్ చేయండి',
    _hi: 'बोलकर जवाब चालू करें',
  },
  'k_you': {_en: 'You', _te: 'మీరు', _hi: 'आप'},
  'k_poolup': {_en: 'PoolUp', _te: 'PoolUp', _hi: 'PoolUp'},
  'k_sos_banner': {
    _en: 'Help is being alerted',
    _te: 'సహాయానికి సమాచారం పంపుతున్నాం',
    _hi: 'मदद को सूचना दी जा रही है',
  },
  'k_sos_body': {
    _en: 'Your emergency contacts are being told where you are. If you are in danger, call 112 now.',
    _te: 'మీ అత్యవసర కాంటాక్ట్‌లకు మీరు ఎక్కడ ఉన్నారో తెలియజేస్తున్నాం. ప్రమాదంలో ఉంటే ఇప్పుడే 112 కి కాల్ చేయండి.',
    _hi: 'आपके इमरजेंसी संपर्कों को आपकी जगह बताई जा रही है। खतरे में हों तो अभी 112 पर कॉल करें।',
  },
  'k_call_112': {
    _en: 'Call 112',
    _te: '112 కి కాల్ చేయండి',
    _hi: '112 पर कॉल करें',
  },
  'k_open_safety': {
    _en: 'Open safety',
    _te: 'భద్రత తెరవండి',
    _hi: 'सुरक्षा खोलें',
  },
  'k_dismiss': {_en: 'Dismiss', _te: 'మూసివేయండి', _hi: 'बंद करें'},
  'k_suggest': {
    _en: 'You can say',
    _te: 'మీరు ఇలా చెప్పవచ్చు',
    _hi: 'आप ऐसे बोल सकते हैं',
  },
  'k_chip_bus': {
    _en: 'I missed my bus',
    _te: 'నా బస్ మిస్ అయింది',
    _hi: 'मेरी बस छूट गई',
  },
  'k_chip_book': {
    _en: 'Book a ride to college at 9',
    _te: '9 గంటలకు కాలేజీకి రైడ్ బుక్ చేయండి',
    _hi: '9 बजे कॉलेज के लिए राइड बुक करो',
  },
  'k_chip_when': {
    _en: 'When is my ride?',
    _te: 'నా రైడ్ ఎప్పుడు?',
    _hi: 'मेरी राइड कब है?',
  },
  'k_chip_save': {
    _en: 'How much did I save?',
    _te: 'నేను ఎంత ఆదా చేశాను?',
    _hi: 'मैंने कितना बचाया?',
  },
  'k_chip_help': {
    _en: "Help, I'm not safe",
    _te: 'సహాయం, నేను సురక్షితంగా లేను',
    _hi: 'मदद करो, मैं सुरक्षित नहीं हूँ',
  },
  'k_lang_label': {_en: 'Language', _te: 'భాష', _hi: 'भाषा'},
  'k_fab': {_en: 'Ask PoolUp', _te: 'PoolUp ని అడగండి', _hi: 'PoolUp से पूछें'},
  'k_fab_hint': {
    _en: 'Talk to PoolUp by voice',
    _te: 'వాయిస్‌తో PoolUp తో మాట్లాడండి',
    _hi: 'आवाज़ से PoolUp से बात करें',
  },
  'k_end': {
    _en: 'End conversation',
    _te: 'సంభాషణ ముగించండి',
    _hi: 'बातचीत खत्म करें',
  },
  'k_heard': {
    _en: 'I heard',
    _te: 'నాకు వినిపించింది',
    _hi: 'मैंने सुना',
  },
};
