"""Curated Gujarati & English Knowledge Base for Panchang and Vedic Astrology Concepts (Phase 12 RAG)."""

from typing import List, Dict, Any

KNOWLEDGE_DOCUMENTS: List[Dict[str, Any]] = [
    {
        "id": "choghadiya_concept",
        "title": "ચોઘડિયા એટલે શું? (What is Choghadiya?)",
        "keywords": ["ચોઘડિયા", "ચોઘડિયું", "choghadiya", "ચોઘડીયા", "શુભ ચોઘડિયા", "અમૃત", "શુભ", "લાભ", "કાળ", "રોગ", "ઉદ્વેગ", "ચલ"],
        "content_gujarati": (
            "ચોઘડિયા એ પ્રાચીન ભારતીય જ્યોતિષમાં દિવસ અને રાત્રિના સમયનું શુભ-અશુભ વિભાજન છે.\n"
            "• 'ચોઘડિયું' શબ્દ 'ચૌ-ઘડી' (ચાર ઘડી = આશરે ૯૬ મિનિટ અથવા ૧.૫ કલાક) પરથી આવ્યો છે.\n"
            "• સૂર્યોદયથી સૂર્યાસ્ત સુધી ૮ દિવસના ચોઘડિયા અને સૂર્યાસ્તથી સૂર્યોદય સુધી ૮ રાત્રિના ચોઘડિયા હોય છે.\n\n"
            "૭ પ્રકારના ચોઘડિયા અને તેમનું ફળ:\n"
            "૧. અમૃત (ચંદ્ર) - અતિ ઉત્તમ; બધા શુભ કાર્યો, યાત્રા અને પૂજન માટે શ્રેષ્ઠ.\n"
            "૨. શુભ (ગુરુ) - ઉત્તમ; લગ્ન, ધાર્મિક વિધિ, શિક્ષણ અને ગૃહ પ્રવેશ માટે સર્વશ્રેષ્ઠ.\n"
            "૩. લાભ (બુધ) - લાભદાયી; વેપાર, નવો ધંધો શરૂ કરવા, ખરીદી અને નાણાકીય રોકાણ માટે શ્રેષ્ઠ.\n"
            "૪. ચલ (શુક્ર) - સામાન્ય; પ્રવાસ અને હલનચલન સંબંધી કાર્યો માટે અનુકૂળ.\n"
            "૫. કાળ (શનિ) - અશુભ; કાળ ચોઘડિયામાં નવું કાર્ય કરવાથી વિઘ્ન આવે છે.\n"
            "૬. રોગ (મંગળ) - અશુભ; બીમારી અને વિવાદ થઈ શકે છે, મહત્વના નિર્ણયો ટાળવા.\n"
            "૭. ઉદ્વેગ (સૂર્ય) - અશુભ; માનસિક ચિંતા અને અશાંતિ વધે છે, શુભ કાર્ય ન કરવું."
        ),
        "content_english": (
            "Choghadiya is a traditional Vedic time system used to determine auspicious and inauspicious hours.\n"
            "• Derived from 'Chau-Ghadi' (4 Ghatis = approx 96 minutes or 1.5 hours).\n"
            "• Day has 8 day slots and night has 8 night slots.\n"
            "• Auspicious slots: Amrut (nectar/best), Shubh (auspicious), Labh (gain/commerce), Chal (neutral/travel).\n"
            "• Inauspicious slots: Kaal (Saturn/destruction), Rog (Mars/disease), Udveg (Sun/anxiety)."
        )
    },
    {
        "id": "rahu_kaal_concept",
        "title": "રાહુ કાળ શું છે અને કેમ અશુભ મનાય છે? (What is Rahu Kaal?)",
        "keywords": ["રાહુ કાળ", "રાહુકાળ", "rahu kaal", "rahukaal", "રાહુ", "અશુભ સમય"],
        "content_gujarati": (
            "રાહુ કાળ એ દિવસનો આશરે ૯૦ મિનિટ (દોઢ કલાક)નો એવો સમય છે જે રાહુ ગ્રહના પ્રભાવ હેઠળ હોય છે.\n"
            "• રાહુ છાયા ગ્રહ અને અશુભ પરિબળ મનાય છે. આ સમયગાળામાં શરૂ કરેલા કાર્યોમાં સફળતા મળતી નથી અથવા વિઘ્નો આવે છે.\n"
            "• નિયમો: રાહુ કાળ દરમિયાન કોઈપણ નવું કાર્ય, પૂજા-પાઠનો પ્રારંભ, કરાર પર સહી, વાહન ખરીદી કે યાત્રા શરૂ કરવી જોઈએ નહીં.\n"
            "• પહેલેથી ચાલુ રહેલા કાર્યો ચાલુ રાખી શકાય છે.\n\n"
            "અઠવાડિયાના વાર પ્રમાણે રાહુ કાળનો અંદાજિત સમય:\n"
            "• સોમવાર: સવારે ૭:૩૦ થી ૯:૦૦\n"
            "• મંગળવાર: બપોરે ૩:૦૦ થી ૪:૩૦\n"
            "• બુધવાર: બપોરે ૧૨:૦૦ થી ૧:૩૦\n"
            "• ગુરુવાર: બપોરે ૧:૩૦ થી ૩:૦૦\n"
            "• શુક્રવાર: સવારે ૧૦:૩૦ થી ૧૨:૦૦\n"
            "• શનિવાર: સવારે ૯:૦૦ થી ૧૦:૩૦\n"
            "• રવિવાર: સાંજે ૪:૩૦ થી ૬:૦૦"
        ),
        "content_english": (
            "Rahu Kaal is an inauspicious window of approx 90 minutes each day governed by Rahu.\n"
            "• Starting new ventures, journeys, contracts, or spiritual ceremonies is strictly avoided during Rahu Kaal.\n"
            "• Ongoing regular work can continue uninterrupted."
        )
    },
    {
        "id": "tithi_paksha_concept",
        "title": "તિથિ અને પક્ષ એટલે શું? (What is Tithi & Paksha?)",
        "keywords": ["તિથિ", "tithi", "પક્ષ", "સુદ", "વદ", "શુક્લ પક્ષ", "કૃષ્ણ પક્ષ", "પૂનમ", "અમાસ", "paksha"],
        "content_gujarati": (
            "તિથિ એ સૂર્ય અને ચંદ્ર વચ્ચેના ૧૨ ડિગ્રીના કોણીય અંતર (Angular distance) દ્વારા રચાતો ચંદ્ર દિવસ (Lunar Day) છે.\n"
            "• એક ચંદ્ર મહિનામાં ૩૦ તિથિઓ હોય છે, જે બે પક્ષમાં વહેંચાયેલી છે:\n\n"
            "૧. સુદ (શુક્લ પક્ષ - શ્વેત પક્ષ): ચંદ્ર વધે છે (Waxing Phase). એકમથી શરૂ થઈ ૧૫મી તિથિએ 'પૂનમ' (પૂર્ણ ચંદ્ર) આવે છે. સુદ પક્ષ સામાન્ય રીતે માંગલિક કાર્યો માટે શુભ મનાય છે.\n"
            "૨. વદ (કૃષ્ણ પક્ષ - શ્યામ પક્ષ): ચંદ્ર ઘટે છે (Waning Phase). એકમથી શરૂ થઈ ૧૫મી તિથિએ 'અમાસ' (નવો ચંદ્ર/અંધારી રાત) આવે છે.\n\n"
            "તિથિઓના ક્રમ: એકમ (૧), બીજ (૨), ત્રીજ (૩), ચોથ (૪), પાંચમ (૫), છઠ (૬), સાતમ (૭), આઠમ (૮), નોમ (૯), દસમ (૧૦), અગિયારસ/એકાદશી (૧૧), બારસ (૧૨), તેરસ (૧૩), ચૌદસ (૧૪), પૂનમ અથવા અમાસ (૧૫)."
        ),
        "content_english": (
            "A Tithi is a lunar day representing 12 degrees of angular distance between Sun and Moon.\n"
            "• Sud (Shukla Paksha): Waxing cycle ending in Punam (Full Moon).\n"
            "• Vad (Krishna Paksha): Waning cycle ending in Amas (New Moon).\n"
            "• 30 Tithis make up a complete lunar month."
        )
    },
    {
        "id": "nakshatra_concept",
        "title": "૨૭ નક્ષત્ર અને તેમનું મહત્વ (The 27 Nakshatras)",
        "keywords": ["નક્ષત્ર", "nakshatra", "નક્ષત્રો", "તારામંડળ", "જ્યોતિષ નક્ષત્ર"],
        "content_gujarati": (
            "નક્ષત્ર એટલે આકાશના ૩૬૦ ડિગ્રી રાશિચક્રના ૨૭ સમાન ભાગ (દરેક ૧૩ ડિગ્રી ૨૦ મિનિટ).\n"
            "• ચંદ્ર દરરોજ લગભગ એક નક્ષત્રમાં ભ્રમણ કરે છે.\n"
            "• બાળકના જન્મ સમયનું નક્ષત્ર તેની રાશિ, નામકરણ અક્ષર અને જીવનની દશા નક્કી કરે છે.\n\n"
            "મુખ્ય ૨૭ નક્ષત્રોના નામ:\n"
            "અશ્વિની, ભરણી, કૃત્તિકા, રોહિણી, મૃગશીર્ષ, આર્દ્રા, પુનર્વસુ, પુષ્ય, આશ્લેષા, મઘા, પૂર્વા ફાલ્ગુની, ઉત્તરા ફાલ્ગુની, હસ્ત, ચિત્રા, સ્વાતિ, વિશાખા, અનુરાધા, જ્યેષ્ઠા, મૂળ, પૂર્વાષાઢા, ઉત્તરાષાઢા, શ્રવણ, ધનિષ્ઠા, શતભિષા, પૂર્વા ભાદ્રપદ, ઉત્તરા ભાદ્રપદ, અને રેવતી.\n\n"
            "• પુષ્ય નક્ષત્રને તમામ નક્ષત્રોનો રાજા ('નક્ષત્ર રાજ') ગણવામાં આવે છે, જે ખરીદી અને રોકાણ માટે અતિ ઉત્તમ છે."
        ),
        "content_english": (
            "Nakshatras are 27 lunar mansions of 13°20' each. The Moon transits through one Nakshatra daily. Pushya Nakshatra is considered the king of Nakshatras, ideal for auspicious purchases."
        )
    },
    {
        "id": "panchak_concept",
        "title": "પંચક એટલે શું અને તેમાં શું ન કરવું? (What is Panchak?)",
        "keywords": ["પંચક", "panchak", "પાંચ નક્ષત્ર", "પંચકના નિયમો"],
        "content_gujarati": (
            "જ્યારે ચંદ્ર કુંભ અને મીન રાશિમાં ભ્રમણ કરે છે ત્યારે ૫ નક્ષત્રોના સમયગાળાને 'પંચક' કહેવાય છે.\n"
            "આ પાંચ નક્ષત્રો છે: ધનિષ્ઠા (ઉત્તરાર્ધ), શતભિષા, પૂર્વા ભાદ્રપદ, ઉત્તરા ભાદ્રપદ અને રેવતી.\n\n"
            "પંચકમાં શાસ્ત્ર અનુસાર વર્જ્ય (ટાળવા જેવા) ૫ કાર્યો:\n"
            "૧. ઘરનું છાપરું કે ધાબું (છત) ભરવું.\n"
            "૨. ખાટલો કે પલંગ વણવો અથવા બનાવવો.\n"
            "૩. દક્ષિણ દિશા તરફ યાત્રા કરવી (દક્ષિણ યમની દિશા છે).\n"
            "૪. ઘાસ, લાકડું કે બળતણ એકઠું કરવું.\n"
            "૫. શબદાહ (અંતિમ સંસ્કાર) કરવો - જો પંચકમાં મૃત્યુ થાય તો લોટના ૫ પૂતળા બનાવી વિશેષ શાંતિ વિધિ કરાય છે."
        ),
        "content_english": (
            "Panchak refers to the period when the Moon traverses five constellations: Dhanishta, Shatabhisha, Purva Bhadrapada, Uttara Bhadrapada, and Revati. Building roofs, south travel, making beds, collecting firewood, and unstipulated cremation are traditionally avoided."
        )
    },
    {
        "id": "ekadashi_concept",
        "title": "એકાદશી વ્રતનું મહત્વ અને નિયમો (Importance of Ekadashi Vrat)",
        "keywords": ["એકાદશી", "ekadashi", "અગિયારસ", "વ્રતના નિયમો", "ફરાળ", "vrat"],
        "content_gujarati": (
            "એકાદશી (અગિયારસ) ભગવાન શ્રી હરિ વિષ્ણુને સમર્પિત સર્વશ્રેષ્ઠ વ્રત છે. મહિનામાં બે એકાદશી (સુદ અને વદ) આવે છે.\n"
            "• મહત્વ: એકાદશીનું વ્રત કરવાથી મન અને શરીર શુદ્ધ થાય છે, પાપોનો નાશ થાય છે અને મોક્ષની પ્રાપ્તિ થાય છે.\n\n"
            "એકાદશીના મુખ્ય નિયમો:\n"
            "૧. અનાજ વર્જ્ય: ઘઉં, ચોખા, બાજરી, કઠોળ કે કોઈપણ પ્રકારનું અનાજ ન ખાવું. ચોખા ખાસ કરીને વર્જ્ય છે.\n"
            "૨. ફરાળી આહાર: મોરૈયો, સાબુદાણા, રાજગરો, શિંગોડાનો લોટ, દૂધ, ફળો અને બટાકા ખાઈ શકાય.\n"
            "૩. નામસ્મરણ: આ દિવસે 'ૐ નમો ભગવતે વાસુદેવાય' મંત્રનો જાપ, ગીતા પાઠ કે વિષ્ણુ સહસ્રનામ કરવું.\n"
            "૪. પારણા: બીજા દિવસે (બારસના દિવસે) સૂર્યોદય પછી શુભ મુહૂર્તમાં વ્રતના પારણા કરવા."
        ),
        "content_english": (
            "Ekadashi occurs on the 11th lunar day twice monthly, dedicated to Lord Vishnu. Grains and rice are avoided; devotees consume Sattvic Farali foods (fruits, moraiyo, milk). Fasting breaks (Parana) on the 12th day (Dwadashi)."
        )
    },
    {
        "id": "vikram_samvat_concept",
        "title": "વિક્રમ સંવત અને ગુજરાતી કૅલેન્ડર (Vikram Samvat & Gujarati Calendar)",
        "keywords": ["વિક્રમ સંવત", "vikram samvat", "ગુજરાતી વર્ષ", "બેસતું વર્ષ", "કારતક", "આસો", "અધિક મહિનો"],
        "content_gujarati": (
            "વિક્રમ સંવત એ ભારતીય પંચાંગની પ્રાચીન સૂર્ય-ચંદ્ર ગણતરી પદ્ધતિ છે, જે ઈ.સ. પૂર્વે ૫૭માં ઉજ્જૈનના રાજા વિક્રમાદિત્ય દ્વારા શરૂ કરાઈ હતી.\n"
            "• ગ્રેગોરિયન (અંગ્રેજી) વર્ષમાં ૫૭ ઉમેરવાથી વિક્રમ સંવત વર્ષ મળે છે (જેમ કે ૨૦૨૬ + ૫૭ = વિક્રમ સંવત ૨૦૮૨/૨૦૮૩).\n"
            "• ગુજરાતી કૅલેન્ડરનું નવું વર્ષ 'કારતક સુદ એકમ' (બેસતું વર્ષ - દિવાળીના બીજા દિવસે) થી શરૂ થાય છે.\n\n"
            "ગુજરાતી ૧૨ મહિનાઓનો ક્રમ:\n"
            "૧. કારતક  ૨. માગશર  ૩. પોષ  ૪. મહા  ૫. ફાગણ  ૬. ચૈત્ર\n"
            "૭. વૈશાખ  ૮. જેઠ     ૯. અષાઢ  ૧૦. શ્રાવણ  ૧૧. ભાદરવો  ૧૨. આસો\n\n"
            "• અધિક મહિનો (પુરુષોત્તમ માસ): ચંદ્ર અને સૌર વર્ષના દિવસોના તફાવતને સંતુલિત કરવા દર ૩ વર્ષે એક વધારાનો મહિનો ઉમેરવામાં આવે છે."
        ),
        "content_english": (
            "Vikram Samvat began in 57 BCE by King Vikramaditya. The Gujarati calendar year begins on Kartak Sud 1 (Bestu Varas, day after Diwali). An Adhik Maas (intercalary month) is added every ~3 years."
        )
    },
    {
        "id": "abhijit_muhurat_concept",
        "title": "અભિજિત મુહૂર્ત એટલે શું? (What is Abhijit Muhurat?)",
        "keywords": ["અભિજિત", "abhijit", "અભિજિત મુહૂર્ત", "શ્રેષ્ઠ મુહૂર્ત", "બપોરનું મુહૂર્ત"],
        "content_gujarati": (
            "અભિજિત મુહૂર્ત એ દિવસનો આઠમો મુહૂર્ત છે જે બપોરના મધ્યભાગમાં (સ્થાનિક સૂર્યોદય અને સૂર્યાસ્તના બરાબર વચ્ચે) આવે છે.\n"
            "• સમયગાળો: આશરે ૨૪ મિનિટ પહેલાંથી ૨૪ મિનિટ પછી (કુલ ૪૮ મિનિટ).\n"
            "• સામાન્ય રીતે બપોરે ૧૧:૪૫ થી ૧૨:૩૫ ની વચ્ચે આવે છે.\n"
            "• મહત્વ: શાસ્ત્રો અનુસાર અભિજિત મુહૂર્ત ભગવાન વિષ્ણુના સુદર્શન ચક્ર જેવું છે, જે અનેક પ્રકારના દોષોને દૂર કરે છે. કોઈપણ પંચાંગ શુદ્ધિ વગર તાત્કાલિક શુભ કાર્ય માટે આ મુહૂર્ત અત્યંત શ્રેષ્ઠ માનવામાં આવે છે.\n"
            "• અપવાદ: બુધવારે અભિજિત મુહૂર્ત શુભ ગણાતું નથી."
        ),
        "content_english": (
            "Abhijit Muhurat is an auspicious 48-minute midday window centered around local solar noon. It is believed to dispel planetary defects and is ideal for spontaneous new initiatives, except on Wednesdays."
        )
    },
    {
        "id": "yoga_karana_concept",
        "title": "યોગ અને કરણ એટલે શું? (What are Yoga & Karana?)",
        "keywords": ["યોગ", "yoga", "કરણ", "karana", "વિષ્ટિ", "ભદ્રા", "પંચાંગ અંગ"],
        "content_gujarati": (
            "પંચાંગના પાંચ અંગો (તિથિ, વાર, નક્ષત્ર, યોગ, કરણ) માંથી યોગ અને કરણ મહત્વના અંગ છે:\n\n"
            "૧. યોગ (Yoga): સૂર્ય અને ચંદ્રના ભ્રમણના સંયોગથી ૨૭ યોગ બને છે (જેમ કે વિષ્કંભ, પ્રીતિ, આયુષ્માન, સૌભાગ્ય, શોભન, વ્યાઘાત, સિદ્ધિ વગેરે). તેમાંથી શોભન, સિદ્ધિ, અમૃત વગેરે શુભ છે જ્યારે વિષ્કંભ કે વ્યતિપાત સામાન્ય રીતે અશુભ ગણાય છે.\n\n"
            "૨. કરણ (Karana): તિથિના અડધા ભાગને કરણ કહેવાય છે. એક તિથિમાં ૨ કરણ હોય છે, આથી મહિનામાં કુલ ૬૦ કરણ થાય છે. કરણ ૧૧ પ્રકારના હોય છે (૭ ચર કરણ અને ૪ સ્થિર કરણ).\n"
            "• 'વિષ્ટિ કરણ' ને લોકબોલીમાં 'ભદ્રા' (Bhadra) કહેવાય છે. ભદ્રા દરમિયાન શુભ કાર્યો, યાત્રા કે વિવાહ વર્જ્ય માનવામાં આવે છે."
        ),
        "content_english": (
            "Yoga (27 astronomical combinations of Sun and Moon) and Karana (half of a Tithi, 60 per month across 11 archetypes) are core limbs of Panchang. Vishti Karana (Bhadra) is traditionally considered inauspicious."
        )
    }
]
