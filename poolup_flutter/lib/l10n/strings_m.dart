import 'strings.dart';

const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

// Group M: accessibility, WhatsApp sharing, shared states.
const Map<String, Map<AppLang, String>> extraM = {
  'm_large_text': {
    _en: 'Large text',
    _te: 'పెద్ద అక్షరాలు',
    _hi: 'बड़े अक्षर',
  },
  'm_large_text_sub': {
    _en: 'Bigger letters, easier to read',
    _te: 'చదవడానికి సులువుగా పెద్ద అక్షరాలు',
    _hi: 'पढ़ने में आसान बड़े अक्षर',
  },
  'm_whatsapp_invite': {
    _en: 'Invite on WhatsApp',
    _te: 'వాట్సాప్‌లో ఆహ్వానించండి',
    _hi: 'WhatsApp पर बुलाएं',
  },
  'm_whatsapp_trip': {
    _en: 'Share trip on WhatsApp',
    _te: 'వాట్సాప్‌లో పంపండి',
    _hi: 'WhatsApp पर भेजें',
  },
  'm_whatsapp_remind': {
    _en: 'Remind on WhatsApp',
    _te: 'వాట్సాప్‌లో గుర్తు చేయండి',
    _hi: 'WhatsApp पर याद दिलाएं',
  },
  'm_whatsapp_failed': {
    _en: 'Could not open WhatsApp. Message copied instead.',
    _te: 'వాట్సాప్ తెరవలేకపోయాం. సందేశం కాపీ చేయబడింది.',
    _hi: 'WhatsApp नहीं खुला। संदेश कॉपी कर दिया गया।',
  },
  'm_invite_msg': {
    _en:
        'Join me on PoolUp, the daily carpool app for Hyderabad. Sign up with my invite code {code} and we both get {n} PoolPoints: {link}',
    _te:
        'హైదరాబాద్ రోజువారీ కార్‌పూల్ యాప్ PoolUp లో నాతో చేరండి. నా ఇన్వైట్ కోడ్ {code} తో సైన్ అప్ చేస్తే మనిద్దరికీ {n} PoolPoints వస్తాయి: {link}',
    _hi:
        'हैदराबाद के रोज़ के कारपूल ऐप PoolUp पर मेरे साथ जुड़ें। मेरे इनवाइट कोड {code} से साइन अप करें, हम दोनों को {n} PoolPoints मिलेंगे: {link}',
  },
  'm_trip_msg': {
    _en:
        'My PoolUp ride today: {crew}.\nFrom {from} to {to}.\nDriver: {driver}.\nCrew: {names}.\nPoolUp: {link}',
    _te:
        'ఈరోజు నా PoolUp రైడ్: {crew}.\n{from} నుండి {to} వరకు.\nడ్రైవర్: {driver}.\nక్రూ: {names}.\nPoolUp: {link}',
    _hi:
        'आज की मेरी PoolUp राइड: {crew}।\n{from} से {to} तक।\nड्राइवर: {driver}।\nक्रू: {names}।\nPoolUp: {link}',
  },
  'm_remind_msg': {
    _en:
        'Hi {name}, a friendly reminder from PoolUp: your fuel share of Rs {amount} for {ride} is still pending. You can pay it in the PoolUp app under Payments. Thank you!',
    _te:
        'హాయ్ {name}, PoolUp నుండి చిన్న గుర్తు: {ride} కోసం మీ ఇంధన వాటా Rs {amount} ఇంకా పెండింగ్‌లో ఉంది. PoolUp యాప్‌లో Payments లో చెల్లించవచ్చు. ధన్యవాదాలు!',
    _hi:
        'नमस्ते {name}, PoolUp से एक छोटी याद: {ride} के लिए आपका ईंधन हिस्सा Rs {amount} अभी बाकी है। आप PoolUp ऐप में Payments में भुगतान कर सकते हैं। धन्यवाद!',
  },
  'm_crewmate': {
    _en: 'there',
    _te: 'మిత్రమా',
    _hi: 'दोस्त',
  },
  'm_your_ride': {
    _en: 'our ride',
    _te: 'మన రైడ్',
    _hi: 'हमारी राइड',
  },
  'm_back_home': {
    _en: 'Back to home',
    _te: 'హోమ్‌కి వెళ్ళండి',
    _hi: 'होम पर जाएं',
  },
  'm_err_title': {
    _en: 'Something went wrong',
    _te: 'ఏదో పొరపాటు జరిగింది',
    _hi: 'कुछ गड़बड़ हो गई',
  },
  'm_err_body': {
    _en: 'Check your internet connection and try again.',
    _te: 'మీ ఇంటర్నెట్ కనెక్షన్ చూసి మళ్ళీ ప్రయత్నించండి.',
    _hi: 'अपना इंटरनेट कनेक्शन देखें और फिर से कोशिश करें।',
  },
  'm_try_again': {
    _en: 'Try again',
    _te: 'మళ్ళీ ప్రయత్నించండి',
    _hi: 'फिर से कोशिश करें',
  },
  'm_save_failed': {
    _en: 'Could not save. Please try again.',
    _te: 'సేవ్ కాలేదు. మళ్ళీ ప్రయత్నించండి.',
    _hi: 'सेव नहीं हुआ। फिर से कोशिश करें।',
  },
  'm_join_requests': {
    _en: 'Join requests',
    _te: 'చేరిక అభ్యర్థనలు',
    _hi: 'जुड़ने के अनुरोध',
  },
  'm_err_requests': {
    _en: "Couldn't load requests",
    _te: 'అభ్యర్థనలు లోడ్ కాలేదు',
    _hi: 'अनुरोध लोड नहीं हुए',
  },
  'm_no_requests': {
    _en: 'No pending requests',
    _te: 'పెండింగ్ అభ్యర్థనలు లేవు',
    _hi: 'कोई अनुरोध बाकी नहीं',
  },
  'm_no_requests_body': {
    _en: 'Requests from riders who want to join your crew will appear here.',
    _te: 'మీ క్రూలో చేరాలనుకునే రైడర్ల అభ్యర్థనలు ఇక్కడ కనిపిస్తాయి.',
    _hi: 'आपकी क्रू में जुड़ना चाहने वाले राइडर्स के अनुरोध यहां दिखेंगे।',
  },
  'm_accepted_into_crew': {
    _en: '{name} joined your crew',
    _te: '{name} మీ క్రూలో చేరారు',
    _hi: '{name} आपकी क्रू में जुड़ गए',
  },
  'm_request_declined': {
    _en: 'Request declined',
    _te: 'అభ్యర్థన తిరస్కరించబడింది',
    _hi: 'अनुरोध मना किया गया',
  },
  'm_reliability_n': {
    _en: '{org}, reliability {n}',
    _te: '{org}, నమ్మకం {n}',
    _hi: '{org}, भरोसा {n}',
  },
  'm_match_n': {
    _en: '{n}% match',
    _te: '{n}% సరిపోలిక',
    _hi: '{n}% मेल',
  },
  'm_rider': {
    _en: 'Rider',
    _te: 'రైడర్',
    _hi: 'राइडर',
  },
  'm_backup_matches': {
    _en: 'Backup matches',
    _te: 'బ్యాకప్ మ్యాచ్\u200cలు',
    _hi: 'बैकअप मैच',
  },
  'm_organisation': {
    _en: 'Organisation',
    _te: 'సంస్థ',
    _hi: 'संस्था',
  },
  // Backup commuters screen.
  'mq_err_backup': {_en: "Couldn't find backup commuters.", _te: 'బ్యాకప్ ప్రయాణికులు దొరకలేదు.', _hi: 'बैकअप यात्री नहीं मिले।'},
  'mq_finding_backup': {_en: 'Finding backup commuters', _te: 'బ్యాకప్ ప్రయాణికుల కోసం వెతుకుతున్నాం', _hi: 'बैकअप यात्री ढूँढ रहे हैं'},
  'mq_checking_nearby': {_en: 'Checking nearby verified riders on your route', _te: 'మీ రూట్‌లో దగ్గరలో ఉన్న ధృవీకరించిన రైడర్లను చూస్తున్నాం', _hi: 'आपके रूट पर पास के सत्यापित राइडर देख रहे हैं'},
  'mq_no_backup': {_en: 'No backup commuters found', _te: 'బ్యాకప్ ప్రయాణికులు ఎవరూ దొరకలేదు', _hi: 'कोई बैकअप यात्री नहीं मिला'},
  'mq_will_notify_crew': {_en: "We'll let your crew know.", _te: 'మీ క్రూకి మేము తెలియజేస్తాం.', _hi: 'हम आपके क्रू को बता देंगे।'},
  'mq_reliability': {_en: 'Reliability {n}', _te: 'నమ్మకత్వం {n}', _hi: 'भरोसा {n}'},
  'mq_new_score': {_en: 'New score: {n}/100.', _te: 'కొత్త స్కోర్: {n}/100.', _hi: 'नया स्कोर: {n}/100।'},
  'mq_suggested_backup': {_en: 'Suggested backup commuters', _te: 'సూచించిన బ్యాకప్ ప్రయాణికులు', _hi: 'सुझाए गए बैकअप यात्री'},
  'mq_back_home': {_en: 'Back to home', _te: 'హోమ్‌కి వెళ్ళండి', _hi: 'होम पर वापस जाएँ'},
  'mq_notified': {_en: 'Notified', _te: 'తెలియజేశాం', _hi: 'बता दिया'},
  'mq_notify': {_en: 'Notify', _te: 'తెలియజేయండి', _hi: 'बताएँ'},
  'mq_notified_crew': {_en: 'Notified your crew and {name}', _te: 'మీ క్రూకి, {name}కి తెలియజేశాం', _hi: 'आपके क्रू और {name} को बता दिया'},
  'mq_match_line': {_en: '{score}% match · {rel} reliability · ±{min} min', _te: '{score}% సరిపోలిక · {rel} నమ్మకత్వం · ±{min} నిమి', _hi: '{score}% मेल · {rel} भरोसा · ±{min} मिनट'},
  'mq_awesome': {_en: 'Awesome!', _te: 'అద్భుతం!', _hi: 'बढ़िया!'},
  'mq_recenter': {_en: 'Recenter', _te: 'మళ్ళీ మధ్యకు', _hi: 'फिर से बीच में'},
  'mq_hl_national': {_en: 'National emergency', _te: 'జాతీయ అత్యవసర నంబర్', _hi: 'राष्ट्रीय आपातकाल'},
  'mq_hl_police': {_en: 'Police', _te: 'పోలీస్', _hi: 'पुलिस'},
  'mq_hl_women': {_en: 'Women helpline', _te: 'మహిళా హెల్ప్‌లైన్', _hi: 'महिला हेल्पलाइन'},
  'mq_err_complete': {_en: 'Could not finish the ride. Please try again.', _te: 'రైడ్ పూర్తి చేయలేకపోయాం. దయచేసి మళ్లీ ప్రయత్నించండి.', _hi: 'राइड पूरी नहीं हो सकी। कृपया फिर से कोशिश करें।'},
  'mq_route': {_en: '{from} to {to}', _te: '{from} నుండి {to}', _hi: '{from} से {to}'},
};
