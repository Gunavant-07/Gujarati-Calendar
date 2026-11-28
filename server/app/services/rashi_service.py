from datetime import date
from typing import Dict, List, Optional
from app.models.rashi import (
    RashiPeriodEnum,
    RashiDetailSchema,
    RashiSummaryItem,
    RashiListResponse,
    RashiAspectPrediction,
    RashiLuckyDetails,
)

class RashiService:
    """Service providing 12 Zodiac (Rashi) horoscope predictions & astrological metadata."""

    # Master metadata for all 12 Rashis
    RASHI_DATA: Dict[str, dict] = {
        "mesh": {
            "name_gujarati": "મેષ",
            "name_english": "Aries",
            "symbol_gujarati": "ઘેટું (મેષ)",
            "symbol_english": "Ram",
            "order": 1,
            "date_range": "૨૧ માર્ચ - ૧૯ એપ્રિલ",
            "ruling_planet": "મંગળ",
            "ruling_planet_en": "Mars",
            "element": "અગ્નિ (Fire)",
            "name_letters": ["અ", "લ", "ઈ"],
            "lucky_color": "લાલ / કેસરી",
            "lucky_color_en": "Red / Saffron",
            "lucky_number": 9,
            "lucky_day": "મંગળવાર",
            "lucky_day_en": "Tuesday",
            "predictions": {
                "today": {
                    "headline": "આજનો દિવસ ઉત્સાહ અને નવી તકોથી ભરેલો રહેશે. કાર્યક્ષેત્રમાં માન-સન્માન વધશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 85, "prediction": "આજે તમારો આત્મવિશ્વાસ ઉચ્ચ સ્તરે રહેશે. અટકેલા સરકારી કે મહત્વના કાર્યો પૂર્ણ થવાની શક્યતા છે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 88, "prediction": "નોકરીમાં સહકર્મીઓનો સહયોગ મળશે. વેપારમાં નવી ભાગીદારી અથવા નવા ઓર્ડરથી લાભ થશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 78, "prediction": "માથાનો દુખાવો કે વધુ પરિશ્રમથી થાક અનુભવાય. પૂરતો આરામ અને યોગ-પ્રાણાયામ કરો."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 82, "prediction": "પરિવારમાં માંગલિક પ્રસંગનું વાતાવરણ બનશે. જીવનસાથી સાથે મધુર સંવાદ જળવાશે."},
                    ],
                },
                "weekly": {
                    "headline": "આ અઠવાડિયે નાણાકીય આયોજન ફળદાયી રહેશે. યાત્રા-પ્રવાસના શુભ યોગ છે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 82, "prediction": "સપ્તાહની શરૂઆત સાનુકૂળ રહેશે. બુધવાર અને ગુરુવારે અગત્યના નિર્ણયો લેવાથી વિશેષ લાભ મળશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 85, "prediction": "રોકાણ કરતા પહેલા વડીલો કે નિષ્ણાતોની સલાહ લેવી હિતાવહ છે. નવી રોજગારીની તક મળશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 80, "prediction": "ઋતુગત ફેરફારોથી સાચવવું. બહારનું ખોરાક લેવાનું ટાળવું."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 84, "prediction": "મિત્રો તરફથી સહાય મળશે. જૂના મતભેદો દૂર થશે."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને આધ્યાત્મિક અને વ્યાવસાયિક ઉન્નતિના દ્વાર ખુલશે. આર્થિક સ્થિતિ મજબૂત બનશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 86, "prediction": "મહિના દરમિયાન નસીબનો સાથ મળશે. ધાર્મિક યાત્રા કે પરોપકારના કાર્યોમાં જોડાશો."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 88, "prediction": "પદોન્નતિ કે વેતનવૃદ્ધિના ઉત્તમ સંકેત છે. વ્યવસાયમાં વિસ્તરણ શક્ય બનશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 82, "prediction": "માનસિક શાંતિ જાળવી રાખવા ધ્યાન અને પૂરતી ઊંઘ જરૂરી છે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 85, "prediction": "પરિવારમાં સુખ-શાંતિ રહેશે. સંતાનો તરફથી સારા સમાચાર મળશે."},
                    ],
                },
            },
        },
        "vrishabh": {
            "name_gujarati": "વૃષભ",
            "name_english": "Taurus",
            "symbol_gujarati": "બળદ (વૃષભ)",
            "symbol_english": "Bull",
            "order": 2,
            "date_range": "૨૦ એપ્રિલ - ૨૦ મે",
            "ruling_planet": "શુક્ર",
            "ruling_planet_en": "Venus",
            "element": "પૃથ્વી (Earth)",
            "name_letters": ["બ", "વ", "ઉ"],
            "lucky_color": "સફેદ / ચમકતો ગુલાબી",
            "lucky_color_en": "White / Light Pink",
            "lucky_number": 6,
            "lucky_day": "શુક્રવાર",
            "lucky_day_en": "Friday",
            "predictions": {
                "today": {
                    "headline": "આજે કલા, સાહિત્ય અને ભૌતિક સુખ-સગવડોમાં વૃદ્ધિ થશે. આર્થિક લાભનો યોગ છે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 84, "prediction": "દિવસ આનંદમય વીતશે. કોઈ મોંઘી ચીજવસ્તુ કે આભૂષણની ખરીદી શક્ય છે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 80, "prediction": "વેપારમાં સ્થિરતા જળવાશે. ધીરજપૂર્વક લીધેલા નિર્ણયો ફાયદો કરાવશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 86, "prediction": "સ્વાસ્થ્ય સારું રહેશે. ગળાની સંભાળ રાખવી અને ઠંડા પીણાંથી બચવું."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 88, "prediction": "દાંપત્ય જીવનમાં પ્રેમ અને નિકટતા વધશે. પારિવારિક સ્નેહભાવ રહેશે."},
                    ],
                },
                "weekly": {
                    "headline": "આ સપ્તાહે રચનાત્મક કાર્યોમાં પ્રગતિ થશે. સ્ત્રી પક્ષ તરફથી લાભની સંભાવના છે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 82, "prediction": "નાણાકીય લેવડ-દેવડમાં પારદર્શિતા રાખવી. બિનજરૂરી ખર્ચ પર અંકુશ રાખવો."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 85, "prediction": "કલા, ડિઝાઇનિંગ કે સૌંદર્ય પ્રસાધનોના વ્યવસાયમાં વિશેષ લાભ થશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 82, "prediction": "નિયમિત વ્યાયામ અને સાત્વિક આહાર જાળવો."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 86, "prediction": "ઘરના સભ્યો સાથે યાત્રા કે બહાર જમવાનો પ્લાન બની શકે છે."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને વૈભવ અને સમૃદ્ધિમાં વધારો થશે. મકાન-વાહનના સુખનો યોગ છે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 85, "prediction": "સ્થિર સંપત્તિમાં રોકાણ માટે મહિનો અનુકૂળ છે. મનોકામના પૂર્ણ થશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 84, "prediction": "સિનિયર્સનો સાથ મળશે. પ્રમોશનની શક્યતાઓ પ્રબળ બનશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 83, "prediction": "સ્વાસ્થ્ય સામાન્ય રીતે સારું રહેશે. આંખોની કાળજી લેવી."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 88, "prediction": "સંબંધોમાં વિશ્વાસ વધુ ગાઢ બનશે. શુભ પ્રસંગો ઉજવાશે."},
                    ],
                },
            },
        },
        "mithun": {
            "name_gujarati": "મિથુન",
            "name_english": "Gemini",
            "symbol_gujarati": "જોડકું (મિથુન)",
            "symbol_english": "Twins",
            "order": 3,
            "date_range": "૨૧ મે - ૨૦ જૂન",
            "ruling_planet": "બુધ",
            "ruling_planet_en": "Mercury",
            "element": "વાયુ (Air)",
            "name_letters": ["ક", "છ", "ઘ"],
            "lucky_color": "લીલો / પોપટી",
            "lucky_color_en": "Green / Light Green",
            "lucky_number": 5,
            "lucky_day": "બુધવાર",
            "lucky_day_en": "Wednesday",
            "predictions": {
                "today": {
                    "headline": "વાણી અને બુદ્ધિ ચાતુર્યથી તમામ મુશ્કેલ કાર્યો સરળ બનશે. વિદ્યાભ્યાસમાં પ્રગતિ થશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 86, "prediction": "તમારી તર્કશક્તિ ઉત્તમ રહેશે. લેખન, વાર્તાલાપ કે પ્રચાર ક્ષેત્રે સફળતા મળશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 84, "prediction": "શેરબજાર કે ટ્રેડિંગમાં સમજી-વિચારીને કરેલું કામ ફાયદો કરાવશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 80, "prediction": "ત્વચા સંબંધી તકલીફ કે એલર્જીથી સાચવવું. પ્રવાહી વધુ પીવું."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 82, "prediction": "ભાઈ-બહેનોનો સહકાર મળશે. નવા પરિચયો ઉપયોગી સાબિત થશે."},
                    ],
                },
                "weekly": {
                    "headline": "આ અઠવાડિયે મહત્વપૂર્ણ મિટિંગો અને વાટાઘાટો સફળ રહેશે. આર્થિક પ્રવાહ સારો રહેશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 83, "prediction": "નવી યોજનાઓનું અમલીકરણ કરી શકશો. બૌદ્ધિક ચર્ચાઓમાં વિજય થશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 86, "prediction": "આઈટી, માર્કેટિંગ કે મીડિયા સાથે જોડાયેલા લોકોને વિશેષ સફળતા."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 81, "prediction": "માનસિક તણાવ ઓછો કરવા ધ્યાન અને સંગીતનો સહારો લો."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 83, "prediction": "મિત્રો સાથે સુખદ ક્ષણો વિતાવશો. ગેરસમજ દૂર થશે."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને વેપારમાં ઝડપી વૃદ્ધિ અને નવા સંપર્કોથી ભાગ્યોદય થશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 85, "prediction": "પ્રતિભા પ્રદર્શિત કરવાની ઉત્તમ તક મળશે. વિદેશથી શુભ સમાચાર મળશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 87, "prediction": "નવા કોન્ટ્રાક્ટ કે ગ્રાહકો મળશે. નાણાકીય સ્થિતિ સુધરશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 82, "prediction": "નિયમિત દિનચર્યા રાખવાથી આરોગ્ય ઉત્તમ જળવાશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 84, "prediction": "કુટુંબમાં એકતા અને પ્રેમ વધશે."},
                    ],
                },
            },
        },
        "kark": {
            "name_gujarati": "કર્ક",
            "name_english": "Cancer",
            "symbol_gujarati": "કરચલો (કર્ક)",
            "symbol_english": "Crab",
            "order": 4,
            "date_range": "૨૧ જૂન - ૨૨ જુલાઈ",
            "ruling_planet": "ચંદ્ર",
            "ruling_planet_en": "Moon",
            "element": "જળ (Water)",
            "name_letters": ["ડ", "હ"],
            "lucky_color": "મોતીયો સફેદ / ચાંદી",
            "lucky_color_en": "Pearl White / Silver",
            "lucky_number": 2,
            "lucky_day": "સોમવાર",
            "lucky_day_en": "Monday",
            "predictions": {
                "today": {
                    "headline": "માનસિક શાંતિ અને આધ્યાત્મિક અનુભૂતિ થશે. માતા તરફથી આશીર્વાદ અને સહયોગ મળશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 82, "prediction": "ભાવનાત્મક સંતુલન જાળવવું જરૂરી છે. ઘર-પરિવાર પર ધ્યાન કેન્દ્રિત રહેશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 80, "prediction": "સ્થિર ગતિએ કામ આગળ વધશે. કોઈ અજાણી વ્યક્તિ પર વધુ વિશ્વાસ ન મૂકવો."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 84, "prediction": "પાચનતંત્રનું ધ્યાન રાખવું. હળવો અને તાજો આહાર લેવો."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 90, "prediction": "સ્નેહીજનો સાથે મનનો ભાર હળવો થશે. ઘરમાં સુખદ વાતાવરણ રહેશે."},
                    ],
                },
                "weekly": {
                    "headline": "આ સપ્તાહે ઘરના નવીનીકરણ કે સુશોભનમાં સમય વિતાવશો. નાણાકીય આવક સામાન્ય રહેશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 81, "prediction": "ભાવનાઓ પર કાબૂ રાખવો. શાંત ચિત્તે નિર્ણયો લેવા."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 82, "prediction": "કાર્યસ્થળે વિવાદોથી દૂર રહેવું. તમારી મહેનતનું પરિણામ મળશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 83, "prediction": "ચાલવું અને મોર્નિંગ વૉક સ્વાસ્થ્ય માટે ઉત્તમ રહેશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 88, "prediction": "પરિવારમાં વડીલોનું માર્ગદર્શન ફાયદાકારક રહેશે."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને આધ્યાત્મિક યાત્રા અને પારિવારિક સુખમાં ઉત્તરોત્તર વૃદ્ધિ થશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 84, "prediction": "ધાર્મિક કાર્યોમાં રુચિ વધશે. મન પ્રસન્ન અને સંતુષ્ટ રહેશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 83, "prediction": "પ્રોપર્ટી કે વાહનની ખરીદીના યોગ બની શકે છે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 85, "prediction": "ચિંતામુક્ત રહેવાથી સ્વાસ્થ્ય ઉત્તમ રહેશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 89, "prediction": "સંતાનોના અભ્યાસમાં સંતોષકારક પ્રગતિ જોવા મળશે."},
                    ],
                },
            },
        },
        "simha": {
            "name_gujarati": "સિંહ",
            "name_english": "Leo",
            "symbol_gujarati": "સિંહ",
            "symbol_english": "Lion",
            "order": 5,
            "date_range": "૨૩ જુલાઈ - ૨૨ ઓગસ્ટ",
            "ruling_planet": "સૂર્ય",
            "ruling_planet_en": "Sun",
            "element": "અગ્નિ (Fire)",
            "name_letters": ["મ", "ટ"],
            "lucky_color": "સોનેરી / નારંગી",
            "lucky_color_en": "Gold / Orange",
            "lucky_number": 1,
            "lucky_day": "રવિવાર",
            "lucky_day_en": "Sunday",
            "predictions": {
                "today": {
                    "headline": "નેતૃત્વ શક્તિ ખીલી ઊઠશે. સમાજ અને કાર્યક્ષેત્રમાં તમારો પ્રભાવ અને પ્રતિષ્ઠા વધશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 88, "prediction": "સરકારી કાર્યોમાં સફળતા મળશે. ઉચ્ચ અધિકારીઓ તમારી પ્રશંસા કરશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 90, "prediction": "મોટા પ્રોજેક્ટનું નેતૃત્વ મળી શકે છે. વ્યાપારી લાભ ઉત્તમ રહેશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 82, "prediction": "હૃદય અને બ્લડ પ્રેશર સંબંધી સાવચેતી રાખવી. સૂર્ય નમસ્કાર કરો."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 80, "prediction": "અહંકારનો ત્યાગ કરવો. પરિવારજનો સાથે નમ્રતાપૂર્વક વ્યવહાર રાખવો."},
                    ],
                },
                "weekly": {
                    "headline": "આ અઠવાડિયે મહત્વકાંક્ષાઓ પૂર્ણ થશે. સામાજિક માન-મોભો વધશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 86, "prediction": "નવા લક્ષ્યો નિર્ધારિત કરશો. પ્રભાવશાળી લોકો સાથે મુલાકાત થશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 88, "prediction": "નોકરીમાં નવી જવાબદારી અથવા પ્રમોશનના પ્રબળ યોગ."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 83, "prediction": "ઊર્જાવાન અનુભવશો. પૂરતું પાણી પીવું."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 82, "prediction": "પિતાશ્રી તરફથી માર્ગદર્શન અને આર્થિક સહાય મળશે."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને ભાગ્યોદય થશે. સ્પર્ધાત્મક પરીક્ષાઓ કે ઈન્ટરવ્યુમાં ઝળહળતી સફળતા મળશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 89, "prediction": "તમારો પ્રભાવ વધશે. આર્થિક રીતે મહિનો ખૂબ જ લાભદાયક રહેશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 91, "prediction": "કારોબારમાં નવી ઊંચાઈઓ સર કરશો. મોટા રોકાણથી ફાયદો."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 84, "prediction": "સ્વાસ્થ્ય ઉત્સાહી રહેશે. નિયમિત કસરત ચાલુ રાખવી."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 85, "prediction": "પરિવારમાં તમારા નિર્ણયોનું સન્માન થશે."},
                    ],
                },
            },
        },
        "kanya": {
            "name_gujarati": "કન્યા",
            "name_english": "Virgo",
            "symbol_gujarati": "કન્યા",
            "symbol_english": "Maiden",
            "order": 6,
            "date_range": "૨૩ ઓગસ્ટ - ૨૨ સપ્ટેમ્બર",
            "ruling_planet": "બુધ",
            "ruling_planet_en": "Mercury",
            "element": "પૃથ્વી (Earth)",
            "name_letters": ["પ", "ઠ", "ણ"],
            "lucky_color": "ઘેરો લીલો / બદામી",
            "lucky_color_en": "Dark Green / Brown",
            "lucky_number": 5,
            "lucky_day": "બુધવાર",
            "lucky_day_en": "Wednesday",
            "predictions": {
                "today": {
                    "headline": "બારીકાઈભર્યું કામ સચોટતાથી પૂર્ણ થશે. હિસાબ-કિતાબ અને આયોજનમાં સફળતા મળશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 84, "prediction": "વિશ્લેષણાત્મક શક્તિનો ઉત્તમ ઉપયોગ કરી શકશો. બિનજરૂરી ચિંતા છોડો."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 86, "prediction": "ઓડિટ, એકાઉન્ટિંગ અને મેનેજમેન્ટમાં તમારું કામ વખણાશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 80, "prediction": "પેટની કાળજી લેવી. ફાઈબરયુક્ત તાજો ખોરાક લેવો."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 82, "prediction": "પરિવારમાં કોઈ નાની બાબત પર વધુ જીદ ન કરવી."},
                    ],
                },
                "weekly": {
                    "headline": "આ સપ્તાહે કામની ગુણવત્તા શ્રેષ્ઠ રહેશે. જૂના કરજ કે ઉધારીમાંથી મુક્તિ મળશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 83, "prediction": "સમયપાલન અને નિયમિતતાથી કામ સરળ બનશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 85, "prediction": "સહકર્મીઓનું માર્ગદર્શન તમારા પક્ષમાં રહેશે. નાણાકીય બચત વધશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 81, "prediction": "યોગ અને ધ્યાનથી માનસિક એકાગ્રતા વધશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 83, "prediction": "મોસાળ પક્ષ તરફથી સારા સમાચાર મળશે."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને યોજનાબદ્ધ કાર્યથી લક્ષ્ય હાંસલ થશે. નવું શીખવાની તક મળશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 85, "prediction": "શિક્ષણ અને સંશોધન ક્ષેત્રે મહત્વપૂર્ણ સફળતા મળશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 86, "prediction": "વ્યાપારમાં નવી ટેકનોલોજીનો ઉપયોગ લાભ કરાવશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 83, "prediction": "સ્વાસ્થ્ય સુધરશે. પૌષ્ટિક આહાર લેવો."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 84, "prediction": "ઘરનું વાતાવરણ સુમેળભર્યું રહેશે."},
                    ],
                },
            },
        },
        "tula": {
            "name_gujarati": "તુલા",
            "name_english": "Libra",
            "symbol_gujarati": "ત્રાજવું (તુલા)",
            "symbol_english": "Scales",
            "order": 7,
            "date_range": "૨૩ સપ્ટેમ્બર - ૨૨ ઓક્ટોબર",
            "ruling_planet": "શુક્ર",
            "ruling_planet_en": "Venus",
            "element": "વાયુ (Air)",
            "name_letters": ["ર", "ત"],
            "lucky_color": "આકાશી વાદળી / સફેદ",
            "lucky_color_en": "Sky Blue / White",
            "lucky_number": 6,
            "lucky_day": "શુક્રવાર",
            "lucky_day_en": "Friday",
            "predictions": {
                "today": {
                    "headline": "જીવનમાં સંતુલન અને ન્યાયપ્રિયતા જળવાશે. ભાગીદારી અને દાંપત્ય જીવનમાં મધુરતા રહેશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 85, "prediction": "વિવાદોનું સુખદ નિરાકરણ આવશે. સુંદરતા અને સૌંદર્ય પ્રસાધનો તરફ આકર્ષણ રહેશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 84, "prediction": "ભાગીદારીના ધંધામાં સારો નફો થશે. કાનૂની બાબતોમાં રાહત મળશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 82, "prediction": "કમર કે પીઠના દુખાવાથી સાવચેત રહેવું. નિયમિત સ્ટ્રેચિંગ કરવું."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 89, "prediction": "જીવનસાથી સાથે રોમેન્ટિક સાંજ વિતાવશો. સ્નેહભાવ વધશે."},
                    ],
                },
                "weekly": {
                    "headline": "આ સપ્તાહે સામાજિક મેળાવડા અને મનોરંજનમાં આનંદ મળશે. આર્થિક લાભ થશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 83, "prediction": "નવા મિત્રો બનશે. લોકપ્રિયતામાં વધારો થશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 85, "prediction": "ગ્રાહકો સાથેના સંબંધો મજબૂત થશે. કરાર પર હસ્તાક્ષર થશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 83, "prediction": "સ્વાસ્થ્ય ઉત્તમ રહેશે. મોસમી ફળોનું સેવન કરો."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 87, "prediction": "પરિવારમાં ખુશાલી અને હળવાશભર્યું વાતાવરણ રહેશે."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને ધનલાભ અને પારિવારિક સુખમાં ઉત્કૃષ્ટ વધારો થશે. માંગલિક કાર્યો સંપન્ન થશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 86, "prediction": "જીવનમાં સંતોષ અને શાંતિનો અનુભવ થશે. પ્રગતિના નવા માર્ગ મળશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 88, "prediction": "આવકના નવા સ્ત્રોત ખુલશે. વેપારમાં વૃદ્ધિ થશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 84, "prediction": "માનસિક ઉત્સાહ જળવાશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 89, "prediction": "લગ્નવાંચ્છુકો માટે અનુકૂળ સંબંધ નક્કી થવાના યોગ."},
                    ],
                },
            },
        },
        "vrishchik": {
            "name_gujarati": "વૃશ્ચિક",
            "name_english": "Scorpio",
            "symbol_gujarati": "વીંછી (વૃશ્ચિક)",
            "symbol_english": "Scorpion",
            "order": 8,
            "date_range": "૨૩ ઓક્ટોબર - ૨૧ નવેમ્બર",
            "ruling_planet": "મંગળ",
            "ruling_planet_en": "Mars",
            "element": "જળ (Water)",
            "name_letters": ["ન", "ય"],
            "lucky_color": "ઘેરો લાલ / મરૂન",
            "lucky_color_en": "Dark Red / Maroon",
            "lucky_number": 9,
            "lucky_day": "મંગળવાર",
            "lucky_day_en": "Tuesday",
            "predictions": {
                "today": {
                    "headline": "ગૂઢ રહસ્યો અને સંશોધનમાં સફળતા મળશે. દ્રઢ મનોબળથી અવરોધો પાર કરી શકશો.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 83, "prediction": "કોઈ અણધારી મદદ મળી શકે છે. તમારી સાહસિક વૃત્તિ તમને આગળ લઈ જશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 85, "prediction": "વિરોધીઓ પરાસ્ત થશે. ગુપ્ત શક્તિઓ અને યોજનાઓ ફળશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 79, "prediction": "ગરમી કે પિત્તજન્ય તકલીફોથી બચવું. ઠંડકવાળો આહાર લેવો."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 81, "prediction": "શંકાશીલ સ્વભાવ ટાળવો. સંબંધોમાં ખુલ્લાશ રાખવી."},
                    ],
                },
                "weekly": {
                    "headline": "આ સપ્તાહે અચાનક નાણાકીય લાભ થઈ શકે છે. જૂના રોકાણમાંથી વળતર મળશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 82, "prediction": "આંતરિક શક્તિમાં વધારો થશે. ગહન અધ્યયન માટે ઉત્તમ સમય."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 84, "prediction": "જોખમી કાર્યોમાં સફળતા મળશે પણ સતર્ક રહેવું."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 80, "prediction": "ધ્યાન અને પ્રાણાયામથી મનની શાંતિ જાળવવી."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 83, "prediction": "નજીકના સ્નેહીઓ સાથે વિતાવેલો સમય રાહત આપશે."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને આધ્યાત્મિક જાગૃતિ અને વ્યક્તિગત વિકાસની નવી સફર શરૂ થશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 85, "prediction": "મુશ્કેલીઓને તકમાં ફેરવી શકશો. આત્મબળ સર્વોચ્ચ રહેશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 87, "prediction": "કાર્યસ્થળે નવી સત્તા કે હોદ્દો મળવાની સંભાવના."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 82, "prediction": "ઊર્જાનું સ્તર સારું રહેશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 84, "prediction": "પરિવાર સાથે ગાઢ આત્મીયતા કેળવાશે."},
                    ],
                },
            },
        },
        "dhan": {
            "name_gujarati": "ધન",
            "name_english": "Sagittarius",
            "symbol_gujarati": "ધનુર્ધારી (ધન)",
            "symbol_english": "Archer",
            "order": 9,
            "date_range": "૨૨ નવેમ્બર - ૨૧ ડિસેમ્બર",
            "ruling_planet": "ગુરુ",
            "ruling_planet_en": "Jupiter",
            "element": "અગ્નિ (Fire)",
            "name_letters": ["ભ", "ધ", "ફ", "ઢ"],
            "lucky_color": "પીળો / કેસરિયો",
            "lucky_color_en": "Yellow / Saffron",
            "lucky_number": 3,
            "lucky_day": "ગુરુવાર",
            "lucky_day_en": "Thursday",
            "predictions": {
                "today": {
                    "headline": "નસીબનો સાથ મળશે. ગુરુકૃપા અને વડીલોના આશીર્વાદથી ધારેલા કામ સફળ થશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 89, "prediction": "આશાવાદી દૃષ્ટિકોણ રહેશે. ધાર્મિક સ્થળની મુલાકાત મનને શાંતિ આપશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 88, "prediction": "શિક્ષણ, સલાહકાર કે પ્રવાસન વ્યવસાયમાં વિશેષ લાભ થશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 85, "prediction": "લીવર અને વજન પર નિયંત્રણ રાખવું. મીઠાઈ મર્યાદિત ખાવી."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 87, "prediction": "ઘરમાં ઉત્સવ જેવું વાતાવરણ રહેશે. સંતાનો ખુશી લાવશે."},
                    ],
                },
                "weekly": {
                    "headline": "આ સપ્તાહે લાંબા ગાળાના પ્રોજેક્ટો શરૂ કરવા માટે શ્રેષ્ઠ સમય છે. ધનપ્રાપ્તિ થશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 87, "prediction": "વિદેશ પ્રવાસ કે ઉચ્ચ શિક્ષણના પ્રયાસો સફળ બનશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 89, "prediction": "વેપારનો વિસ્તાર થશે. આર્થિક લાભ પ્રબળ રહેશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 84, "prediction": "તાજગી અને સ્ફૂર્તિ જળવાશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 88, "prediction": "પરિવાર સાથે તીર્થયાત્રાનો સુંદર યોગ."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને જ્ઞાન, સંપત્તિ અને યશ-કીર્તિમાં અભૂતપૂર્વ વધારો થશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 90, "prediction": "સર્વાંગી ઉન્નતિ થશે. સામાજિક સન્માન પ્રાપ્ત થશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 91, "prediction": "ધન-ધાન્યની વૃદ્ધિ થશે. મોટા સોદા પાર પડશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 86, "prediction": "સ્વાસ્થ્ય ઉત્કૃષ્ટ રહેશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 90, "prediction": "કુટુંબમાં માંગલિક પ્રસંગનું આયોજન થશે."},
                    ],
                },
            },
        },
        "makar": {
            "name_gujarati": "મકર",
            "name_english": "Capricorn",
            "symbol_gujarati": "મગર / હરણ (મકર)",
            "symbol_english": "Goat",
            "order": 10,
            "date_range": "૨૨ ડિસેમ્બર - ૧૯ જાન્યુઆરી",
            "ruling_planet": "શનિ",
            "ruling_planet_en": "Saturn",
            "element": "પૃથ્વી (Earth)",
            "name_letters": ["ખ", "જ"],
            "lucky_color": "વાદળી / કાળો",
            "lucky_color_en": "Blue / Black",
            "lucky_number": 8,
            "lucky_day": "શનિવાર",
            "lucky_day_en": "Saturday",
            "predictions": {
                "today": {
                    "headline": "સખત પરિશ્રમનું મીઠું ફળ મળશે. વ્યવહારુ વલણ અને શિસ્તથી કામમાં સફળતા મળશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 84, "prediction": "ધીરજ અને સંયમથી કામ લેવું. મોટો નિર્ણય લેતા પહેલા પૂર્ણ તપાસ કરો."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 87, "prediction": "કર્મક્ષેત્રે તમારી મહેનત રંગ લાવશે. સિનિયર્સનો ભરોસો જીતશો."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 80, "prediction": "સાંધા કે ઘૂંટણના દુખાવામાં સાવચેત રહેવું. તેલ માલિશ હિતાવહ છે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 81, "prediction": "પરિવાર પ્રત્યેની જવાબદારીઓ સુપેરે નિભાવી શકશો."},
                    ],
                },
                "weekly": {
                    "headline": "આ સપ્તાહે પ્રોપર્ટી કે જમીન-મકાનના કામોમાં પ્રગતિ થશે. સ્થિરતા વધશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 83, "prediction": "કાનૂની કે વહીવટી કાર્યોમાં સાનુકૂળતા રહેશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 86, "prediction": "ઉદ્યોગ, મેન્યુફેક્ચરિંગ કે બાંધકામ ક્ષેત્રે સારો નફો."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 81, "prediction": "યોગ્ય આરામ અને કસરતથી શરીર સ્ફૂર્તિલું રહેશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 82, "prediction": "વડીલોની સેવા કરવાથી મનને પરમ શાંતિ મળશે."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને કારકિર્દીમાં સ્થિરતા અને દીર્ઘકાલીન આર્થિક આયોજન સફળ બનશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 86, "prediction": "મહેનત અનુસાર પરિણામ મળશે. પાયા મજબૂત થશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 88, "prediction": "વ્યવસાયમાં નવી શાખા કે પ્રોડક્ટ લોન્ચ થઈ શકે છે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 83, "prediction": "નિયમિત દિનચર્યાથી આરોગ્ય ઉત્તમ રહેશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 84, "prediction": "ઘરના સભ્યોનો સાથ-સહકાર પ્રાપ્ત થશે."},
                    ],
                },
            },
        },
        "kumbh": {
            "name_gujarati": "કુંભ",
            "name_english": "Aquarius",
            "symbol_gujarati": "ઘડો (કુંભ)",
            "symbol_english": "Water Bearer",
            "order": 11,
            "date_range": "૨૦ જાન્યુઆરી - ૧૮ ફેબ્રુઆરી",
            "ruling_planet": "શનિ",
            "ruling_planet_en": "Saturn",
            "element": "વાયુ (Air)",
            "name_letters": ["ગ", "શ", "સ", "ષ"],
            "lucky_color": "જાંબલી / વાદળી",
            "lucky_color_en": "Purple / Navy Blue",
            "lucky_number": 8,
            "lucky_day": "શનિવાર",
            "lucky_day_en": "Saturday",
            "predictions": {
                "today": {
                    "headline": "નવીનતમ વિચારો અને સામાજિક કાર્યોમાં રુચિ વધશે. મિત્રોનો ઉત્તમ સાથ મળશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 85, "prediction": "માનવતાવાદી કાર્યોમાં જોડાશો. ટેકનોલોજી અને સંશોધનમાં રસ વધશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 86, "prediction": "ટીમવર્કથી મોટો પ્રોજેક્ટ પૂર્ણ થશે. નવી ઓળખાણો લાભદાયી રહેશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 81, "prediction": "પગ અને પગની ઘૂંટીઓની કાળજી લેવી. વધુ ચાલતી વખતે સાવચેત રહેવું."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 85, "prediction": "મિત્રવર્તુળ મોટું થશે. પરિવાર સાથે મુક્ત ચર્ચા થશે."},
                    ],
                },
                "weekly": {
                    "headline": "આ સપ્તાહે સામાજિક નેટવર્કિંગથી મોટો ફાયદો થશે. આર્થિક મુશ્કેલીઓ હલ થશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 84, "prediction": "વિચારોમાં સ્પષ્ટતા રહેશે. સામાજિક સંસ્થાઓમાં માન મળશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 86, "prediction": "ઓનલાઇન બિઝનેસ કે સ્ટાર્ટઅપમાં પ્રગતિના સારા યોગ."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 82, "prediction": "માનસિક શાંતિ માટે કુદરતી વાતાવરણમાં સમય વિતાવો."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 85, "prediction": "જૂના મિત્રો સાથે સુખદ પુનઃમિલન થઈ શકે છે."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને આવકના સ્ત્રોત વધશે. અણધાર્યા સ્ત્રોતોમાંથી ધનલાભ થવાની સંભાવના છે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 87, "prediction": "દૂરંદેશી નિર્ણયો સાચા સાબિત થશે. લોકહિતના કાર્યો થશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 89, "prediction": "કરિયરમાં નવી દિશા મળશે. પ્રમોશનના પ્રબળ યોગ."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 84, "prediction": "ઊર્જા અને તાજગીથી ભરપૂર રહેશો."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 86, "prediction": "દાંપત્ય જીવનમાં સુમેળ અને પ્રેમ વધશે."},
                    ],
                },
            },
        },
        "meen": {
            "name_gujarati": "મીન",
            "name_english": "Pisces",
            "symbol_gujarati": "માછલી (મીન)",
            "symbol_english": "Fishes",
            "order": 12,
            "date_range": "૧૯ ફેબ્રુઆરી - ૨૦ માર્ચ",
            "ruling_planet": "ગુરુ",
            "ruling_planet_en": "Jupiter",
            "element": "જળ (Water)",
            "name_letters": ["દ", "ચ", "ઝ", "થ"],
            "lucky_color": "પીળો / કેસરી",
            "lucky_color_en": "Yellow / Light Orange",
            "lucky_number": 3,
            "lucky_day": "ગુરુવાર",
            "lucky_day_en": "Thursday",
            "predictions": {
                "today": {
                    "headline": "કલ્પનાશક્તિ અને અંતઃપ્રેરણા પ્રબળ બનશે. દાન-પુણ્ય અને ધાર્મિક કાર્યોમાં મન પરોવાશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 86, "prediction": "અધ્યાત્મ અને સંગીત તરફ ઝુકાવ રહેશે. મન શાંત અને પ્રસન્ન રહેશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 83, "prediction": "સર્જનાત્મક ક્ષેત્રે કામ કરતા લોકોને પ્રશંસા અને ધનલાભ થશે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 83, "prediction": "પગના તળિયા અને આંખોનું ધ્યાન રાખવું. પૂરતી ઊંઘ લેવી."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 88, "prediction": "સ્નેહીજનો પ્રત્યે સહાનુભૂતિ વધશે. મનદુઃખ દૂર થશે."},
                    ],
                },
                "weekly": {
                    "headline": "આ સપ્તાહે આધ્યાત્મિક શાંતિ મળશે. વિદેશથી કે દૂરના સ્થળેથી સારા સમાચાર આવશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 85, "prediction": "અંતરાત્માનો અવાજ સાંભળીને નિર્ણયો લેવા. પરોપકારમાં આનંદ મળશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 85, "prediction": "હસ્તકળા, લેખન કે સાહિત્યમાં મોટી તક મળી શકે છે."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 84, "prediction": "ધ્યાન અને યોગથી સ્વાસ્થ્ય ઉત્તમ રહેશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 87, "prediction": "પરિવાર સાથે શાંત અને સુખદ વાતાવરણમાં સમય વિતાવશો."},
                    ],
                },
                "monthly": {
                    "headline": "આ મહિને આધ્યાત્મિક અને આર્થિક સમૃદ્ધિ વધશે. મનોવાંછિત ફળની પ્રાપ્તિ થશે.",
                    "aspects": [
                        {"category": "સામાન્ય", "category_en": "General", "score": 88, "prediction": "ઈશ્વરકૃપાનો અનુભવ થશે. સંકટો આપોઆપ દૂર થઈ જશે."},
                        {"category": "કારકિર્દી / વ્યવસાય", "category_en": "Career", "score": 87, "prediction": "નવી યોજનાઓ સફળ થશે. આવકમાં સંતોષકારક વૃદ્ધિ."},
                        {"category": "આરોગ્ય", "category_en": "Health", "score": 85, "prediction": "શારીરિક અને માનસિક સુખાકારી જળવાશે."},
                        {"category": "સંબંધો / પરિવાર", "category_en": "Relationships", "score": 89, "prediction": "કુટુંબમાં પ્રેમ અને એકતાનો માહોલ રહેશે."},
                    ],
                },
            },
        },
    }

    def get_all_rashis(self) -> RashiListResponse:
        """Get summary list of all 12 Rashis for the selector grid/strip."""
        items: List[RashiSummaryItem] = []
        for r_id, data in self.RASHI_DATA.items():
            today_pred = data["predictions"]["today"]
            items.append(
                RashiSummaryItem(
                    id=r_id,
                    name_gujarati=data["name_gujarati"],
                    name_english=data["name_english"],
                    symbol_gujarati=data["symbol_gujarati"],
                    symbol_english=data["symbol_english"],
                    order=data["order"],
                    name_letters=data["name_letters"],
                    ruling_planet=data["ruling_planet"],
                    lucky_color=data["lucky_color"],
                    lucky_number=data["lucky_number"],
                    headline=today_pred["headline"],
                )
            )
        # Sort by zodiac order 1 to 12
        items.sort(key=lambda x: x.order)
        return RashiListResponse(
            rashis=items,
            date=date.today().isoformat(),
            total=len(items),
        )

    def get_rashi_detail(
        self,
        rashi_id: str,
        period: RashiPeriodEnum = RashiPeriodEnum.TODAY,
    ) -> Optional[RashiDetailSchema]:
        """Get full horoscope detail for a specific Rashi and timeframe."""
        rashi_key = rashi_id.lower().strip()
        data = self.RASHI_DATA.get(rashi_key)
        if not data:
            return None

        period_key = period.value
        period_pred = data["predictions"].get(period_key, data["predictions"]["today"])

        period_labels = {
            RashiPeriodEnum.TODAY: "આજનું રાશિફળ (Today)",
            RashiPeriodEnum.WEEKLY: "સાપ્તાહિક રાશિફળ (Weekly)",
            RashiPeriodEnum.MONTHLY: "માસિક રાશિફળ (Monthly)",
        }

        aspects = [
            RashiAspectPrediction(
                category=a["category"],
                category_en=a["category_en"],
                score=a["score"],
                prediction=a["prediction"],
            )
            for a in period_pred["aspects"]
        ]

        lucky = RashiLuckyDetails(
            lucky_color=data["lucky_color"],
            lucky_color_en=data["lucky_color_en"],
            lucky_number=data["lucky_number"],
            lucky_day=data["lucky_day"],
            lucky_day_en=data["lucky_day_en"],
            ruling_planet=data["ruling_planet"],
            ruling_planet_en=data["ruling_planet_en"],
            element=data["element"],
            name_letters=data["name_letters"],
        )

        return RashiDetailSchema(
            id=rashi_key,
            name_gujarati=data["name_gujarati"],
            name_english=data["name_english"],
            symbol_gujarati=data["symbol_gujarati"],
            symbol_english=data["symbol_english"],
            order=data["order"],
            date_range=data["date_range"],
            period=period,
            period_label_gujarati=period_labels.get(period, "આજનું રાશિફળ"),
            headline=period_pred["headline"],
            aspects=aspects,
            lucky=lucky,
        )

rashi_service = RashiService()
