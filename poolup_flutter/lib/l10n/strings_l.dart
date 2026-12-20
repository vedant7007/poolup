import 'strings.dart';

const _en = AppLang.en, _te = AppLang.te, _hi = AppLang.hi;

// Group L: SOS family alerts, WhatsApp location and quick 112 call.
const Map<String, Map<AppLang, String>> extraL = {
  'l_family_alerted': {
    _en: 'Family alerted',
    _te: 'కుటుంబానికి సమాచారం పంపాము',
    _hi: 'परिवार को सूचना भेजी गई',
  },
  'l_family_alerted_hint': {
    _en: 'They got your location and live trip link.',
    _te: 'వారికి మీ లొకేషన్, లైవ్ ట్రిప్ లింక్ వెళ్ళాయి.',
    _hi: 'उन्हें आपकी लोकेशन और लाइव ट्रिप लिंक मिल गया है।',
  },
  'l_family_not_alerted': {
    _en:
        'We could not message your family automatically. Send them your location on WhatsApp below.',
    _te:
        'మీ కుటుంబానికి ఆటోమేటిక్‌గా మెసేజ్ పంపలేకపోయాము. కింద WhatsApp లో మీ లొకేషన్ పంపండి.',
    _hi:
        'हम आपके परिवार को अपने आप मैसेज नहीं भेज पाए। नीचे WhatsApp पर अपनी लोकेशन भेजिए।',
  },
  'l_quick_help': {
    _en: 'Quick help',
    _te: 'త్వరిత సహాయం',
    _hi: 'तुरंत मदद',
  },
  'l_send_location_wa': {
    _en: 'Send my live location on WhatsApp',
    _te: 'నా లైవ్ లొకేషన్ WhatsApp లో పంపండి',
    _hi: 'मेरी लाइव लोकेशन WhatsApp पर भेजें',
  },
  'l_call_112': {
    _en: 'Call 112',
    _te: '112 కి కాల్ చేయండి',
    _hi: '112 पर कॉल करें',
  },
  'l_wa_text': {
    _en: 'I am on a PoolUp ride. This is my current location: {map}',
    _te: 'నేను PoolUp రైడ్‌లో ఉన్నాను. ఇది నా ప్రస్తుత లొకేషన్: {map}',
    _hi: 'मैं PoolUp राइड पर हूँ। यह मेरी अभी की लोकेशन है: {map}',
  },
  'l_wa_text_sos': {
    _en: 'I need help. I pressed SOS on my PoolUp ride. My location: {map}',
    _te: 'నాకు సహాయం కావాలి. నా PoolUp రైడ్‌లో SOS నొక్కాను. నా లొకేషన్: {map}',
    _hi:
        'मुझे मदद चाहिए। मैंने अपनी PoolUp राइड पर SOS दबाया है। मेरी लोकेशन: {map}',
  },
  'l_wa_live_link': {
    _en: 'Live trip: {url}',
    _te: 'లైవ్ ట్రిప్: {url}',
    _hi: 'लाइव ट्रिप: {url}',
  },
  'l_locating': {
    _en: 'Finding your location',
    _te: 'మీ లొకేషన్ వెతుకుతున్నాము',
    _hi: 'आपकी लोकेशन ढूँढ रहे हैं',
  },
  'l_wa_failed': {
    _en: 'Could not open WhatsApp',
    _te: 'WhatsApp తెరవలేకపోయాము',
    _hi: 'WhatsApp नहीं खुल पाया',
  },
};
