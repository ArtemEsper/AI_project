-- Consolidated Clean-Up Query for trigram Table in BigQuery

-- Stage 1 Create a copy of a table for cleaning
CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.trigrams_cleaned` AS
SELECT * FROM `clarivate-datapipline-project.lg_jstor.trigrams_deduplicated`;

-- Stage 2 Delete the rare trigrams
DELETE FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE LOWER(ngram) IN (
    SELECT ngram
    FROM (
        SELECT LOWER(ngram) AS ngram,
               SUM(count) AS sumcount
        FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
        GROUP BY ngram
        HAVING SUM(count) < 20
    )
);


--1. Removes the entries with punctuation or special characters between words
DELETE FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE REGEXP_CONTAINS(
  ngram,
  r'(?i)(\b[[:alnum:]]+[[:space:]]*[.,;():?!\[\]–\-«»][[:space:]]+[[:alnum:]]+[[:space:]]+[[:alnum:]]+\b|\b[[:alnum:]]+[[:space:]]+[[:alnum:]]+[[:space:]]*[.,;():?!\[\]–\-«»][[:space:]]+[[:alnum:]]+\b)'
);

--2. Change the remaining punctuation or special characters with empty string
UPDATE `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
SET ngram = TRIM(
  REGEXP_REPLACE(
    ngram,
    r'^[.,;():?!\[\]–\-«»‘’\'"“”`´\s]+|[.,;():?!\[\]–\-«»‘’\'"“”`´\s]+$',
    ''
  )
)
WHERE REGEXP_CONTAINS(
    ngram,
    r'^[.,;():?!\[\]–\-«»‘’\'"“”`´\s]'
  )
  OR REGEXP_CONTAINS(
    ngram,
    r'[.,;():?!\[\]–\-«»‘’\'"“”`´\s]$'
);

-- 3. Multiple Periods or Spaces Around Periods
DELETE FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE
  REGEXP_CONTAINS(
    ngram,
    r'\b[[:alnum:]]+[[:space:]]\.\.[[:space:]]*|'
    r'\b[[:alnum:]]+[[:space:]]*\.[[:space:]]*\.+'
  );

-- 4. Replace digits with empty strings
UPDATE `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
SET ngram = REGEXP_REPLACE(ngram, r'\d', '')
WHERE REGEXP_CONTAINS(ngram, r'\d');


DELETE FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE

  -- 4. Brackets and Symbols in Percentages (e.g., "(%)" in a trigram)
  REGEXP_CONTAINS(
    ngram,
    r'\b[[:alnum:]]+[[:space:]]+\([[:alnum:]%]+\)'
  )

  OR

  -- 5. Ampersand (&) and Other Symbols (&, +, •) Around or Between Words
  REGEXP_CONTAINS(
    ngram,
    r'\b[[:alnum:]]+[[:space:]]*&[[:space:]]*[[:alnum:]]+\b'
    r'|\b[[:alnum:]]+[[:space:]]*[&+•][[:space:]]*[[:alnum:]]+\b'
  )

  OR

  -- 6. Accented Characters in Different Positions in Trigrams
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b([[:alnum:]]+[[:space:]]+[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]+[[:space:]]+[[:alnum:]]+'
    r'|[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]+[[:space:]]+[[:alnum:]]+[[:space:]]+[[:alnum:]]+'
    r'|[[:alnum:]]+[[:space:]]+[[:alnum:]]+[[:space:]]+[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý])\b'
  )

  OR

  -- 7. Stand-Alone Symbols (Dashes, Parentheses) in Trigram Positions
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b[[:alnum:]]+\s+[[:alnum:]]+\s*[\)\(\%\]]+\s*[\%\)]?\b'
  )

  OR

  -- 8. Non-English Characters or Mixed Special Characters in Words
  REGEXP_CONTAINS(
    ngram,
    r'\b(?:[^\w\s]*[^\w\d\s]+[^\w\s]*)+\b'
  )

  OR

  -- 9. Entries with Parentheses and Special Characters like "%"
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b[[:alnum:]]+\s*\([[:alnum:]]*\)%?\b'
  )

  OR

  -- 10. Patterns with Certain Symbols at End of Phrases
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b\w+(\s+\w+)*\s+—\s*\b(\w+)?\s*$'
  )

  OR

  -- 11. Invalid Trigram Format: Retain Only Valid Three-Word Format
  NOT REGEXP_CONTAINS(
    ngram,
    r'(?i)\b[[:alnum:]]+\s*[[:alnum:]]+\s*[[:alnum:]]+\b'
  )
;

-- using stop words to clean the trigram table
DELETE FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE
  REGEXP_CONTAINS(ngram, r'(?i)\b(?:the|than|our|ties|contain|for|from|a|and|is|to|of|if|in|it|on|as|at|by|an|be|or|one|two|three|more|most|several|each|either|neither|his|her|their|this|which|has|have|do|does|did|publication|research|survey|study|data|analysis|results|findings|figure|table|chart|statistics|percent|years|months|days|hours|times|rate|increase|decrease|variable|sample|mean|average|summary|conclusion|system|goal|objective|criteria|parameter|procedure|formula|concept|model|framework|evaluation|testing|validation|example|illustration|case|factor|context|background|approach|strategy|project|initiative|organization|institution|entity|company|firm|business|enterprise|agency|office|department|division|team|task|role|position|occupation|field|category|classification|type|class|kind|sort|group|subset|section|part|unit|element|connection|association|relationship|bond|tie|partnership|collaboration|cooperation|interaction|communication|dialogue|exchange|discussion|agreement|alliance|support|benefit|asset|resource|opportunity|potential|possibility|value|importance|significance|worth|meaning|purpose|insight|understanding|awareness|knowledge|perception|recognition|sensitivity|about|over|between|through|during|after|before|since|until|now|then|when|always|never|today|tomorrow|yesterday|hour|minute|second|day|week|month|year|while|where|whose|can|cannot|will|would|should|could|may|might|must|shall|just|all|very|such|much|so|only|even|same|other|another|further|least|less|few|but|nor|yet|though|although|despite|however|moreover|therefore|thus|meanwhile|consequently|otherwise|because|due|no|john wiley|online|books|that|there|are|they|were|not|yes|x|we|find|that|had|who|many|po|liti|cal|been|review|sons|ltd|a|b|c|d|e|f|g|h|i|j|k|l|m|n|o|p|q|r|s|t|u|v|w|x|y|z|en|ti|journal|compilation|taking|into|account|full|text|archive|with|positively|associated|was|od|el|factors|©|et al.|attribution|new|gdp|per|open|access|article|lth|ca|re|ea|lth|ca|publishing|blackwell|ef|fe|ct|quarterly|va|ri|ab|le|ar|ia|bl|equation|modeling|its|supply|total|nber|late|information|supporting|additional|history|see|supra|note|robert|wood|johnson|high|low|better|understand|how|you|know|what|also|out|pointed|nhs|trust|body|mass|older|among|imf|working|paper|good|shed|some|light|united nations general|use|disorders|disoders|bay|drug|forum|disorder|web|world|sloan|under|take|place|within|non|sine|qua|took|make|help|explain|why|quid|pro|quo|ann|intern|med|sigma|theta|tau|built|vol|rapid|prod|growth|innov|manag|index|along|these|lines|pay|close|attention|interviews|informant|key|morb|mortal|wkly|zero|lower|bound|medicine|gen|intern|she|said|she|higher|percentage|points|top|audit|mmwr|planning|these|answer|questions|staff|page|any|given|time|closed|doors|behind|chi|minh|suggest|studies|quality|any|form|without|maximum|likelihood|estimation|patients|patient|ill|terminally|aung|san|suu|volume|occup|environ|upper|theory|ratio|test|assoc|raises|important|questions|meeting|first|step|important|long|range|planning|get|things|done|excel|organizat|ional|russell|sage|almost|exclusively|version|using|spss|generally|accepted|accounting|applied|behavioral|birth|traditional|pain|symptom|well|goes|beyond|five|personality|infant|mortality|normed|fit|done|work|being|air|ibm|often|found|themselves|internet|imposed|upon|them|nursing|ols|exp|alcohol|clin|pushed|back|against|every|random|sampling|technique|estados|unidos|los|newly|pty|qsr|line|item|veto|order|entry|aan|den|alphen|esg|zur|beitrag|pdf|proof|sunday|once|again|become|rapidly|changing|turning|point|down|york university law|across|herald|ownership|stock|provide|strong|evidence|processing|language|natural|toxic|substances|exclusive|brain|injury|traumatic|control|those|bulla|cum|filo|des|gestion|soins|cognitive|denominator|lowest|hosp|viet|nam|ese|meetings|spinal|cord|ter|est|ing|burnout|inventory|maslach|therapy|papers|copy|editor|west south central|psy|chol|ogy|told|inside|epa|alien|tort|claims|auf|dem|weg|stem|cell|proton|pump|inhibitors|made|promoting|oil|living|making|needs|need|training|informed|give|consent|hospital|admission|rates|equal|opportunities|outer|shelf|view|commonly|held|allows|newborn|suggests|wisdom|common|police|offi|cers|postal|obtain|aus|politik|und|con|sul|tants|ruth|bader|ginsburg|alone|deep|vein|thrombosis|final|passage|themes|based|versus|informal|formal|provides|rank|sum|branch|ever|closer|nurse|types|phys|nutr|usa|like|change|paid|lip|signed|your|own|personal|manage|ment|white house central|main|themes|emerged|flood|sstt|ttuu|uudd|ttuu|uudd|ddii|perhaps|best|known|tin|maung|ccp|short|message|jun|jul|aug|sep|oct|nov|dec|jan|feb|mar|apr|may|used|lay|off|neonatal|iii|intensive|united states adopted|adopted|output|estimates|whether|draft|aff|airs|inpatient|mental|assets|old|used|widely|method|lives|matter|movement|black|maternal|vital|signs|overall|question|asked|whether|quick|tips|services|producer|niger|delta|york attorney general|used|qualitative|methods|fast|moving|consumer|fuzzy|set|qualitative|age|assistance|gain|deeper|insights|guiding|badan|pusat|cyan|magenta|yellow|dev|min|max|seems|worked|closely|together|nine|ngok|dinka|former|deputy|minister|waiting|homes|issues|amendment|rural urban rural|makes|intuitive|sense|accounts|sick|building|syndrome|video|game|later|meters|cubic|contra costa county|strategic international human|spent|sporting|lot|size|sci soc sci|proficient|limited|english|systemic|lupus|erythematosus|york economic policy|both|chama|cha|mapinduzi|classifying|improving|chronic|illness|pers|soc|psychol|railroad|urban rural urban|focus|groups|highly|competitive|global|mem|ber|women|attending|antenatal|fastest|growing|segment|human performance technology|international development community|hotel|join|uncertainty|holding|everything|else|illustrates|used|focus|groups|front|end|mixed|uses|outside|georg|thieme|verlag|uni|versity|having|mission|tool|obstet|gynecol|neonatal|positive|negative|ished|onl|ine|column|france|germany|italy|mode|symp|cloud|computing|adoption|stimulus|package|henk|schulte|nordholt|surrogate|sentencing|central bank digital|ieee computer society|include|individual|neck|surgery|sport|balance|amendments|herzegovina icg balkans|balkans|sentinel|event|phi|beta|kappa|draw|conclusions|syntax|aalto university school|internal combustion engine|islamic finance industry|islamic|myopic|loss|aversion|identified|assessing generalized anxiety|united methodist church|national equality bodies|die geschichte der|emission allowance trading|finland|home owners loan|jim crow era|dimensions|organisational citizenship behaviours|small bus econ|econ|saw|adam clayton|powell|alternative energy sources|donatella della porta|emergency operations center|international policy coordination|international trade administration|service operations management|transitional justice process|et|al.|press|care|doi.|university|van|ven|de|member|number|issn|january|february|march|april|may|june|july|august|september|october|november|december|science|chapter|book|ibid|pages|page|issue|male|female|rights|century|robust|errors|error|standard|res|serv|torres|strait|randomized|controled|trial|islander|crisis|bmc|health|law|abuse|treatment|early|late|poster|presentation|clustered|centuries|left|logistic|regression|models|tree|disease|heart|market|investment|foreign|chief|trade|reserve|gross|corporate|countries|emirates|international|resources|behavior|product|record|medical|court|courts|statistically|significant|differences|hospitality|clinical|guidelines|processes|supreme|nations|sites|personnel|median|income|emissions|gas|lake|salt|kaiser|family|wiley|periodicals|llc|royal|intimate|partner|lawrence|erlbaum|resolution|report|human|asia|south|east|mechanisms|systems|king|markets|assembly|overseas|north|free|media|bank|goals|politics|motivation|united states|environmental|geographical|continuing|roll|call|vice|cancer|monetary|collective|cost|economics|clean|disaster|risk|reduction|canadian|revenue|users|experimental|campaign|finance|cochrane|syst|european economic|tijdschrift|prince|edward|post|bias|act|federal election|respiratory|knag|myocardial|infarction|propensity|score|matching|publishers|kluwer|initial|offerings|breach|bibliographical|references|debate|via|great|purchasing|likert|scale|ranging|supplemental|material)\b')
OR REGEXP_CONTAINS(ngram, r'\b\w*(aaa|bbb|ccc|ddd|eee|fff|ggg|hhh|iii|jjj|kkk|lll|mmm|nnn|ooo|ppp|qqq|rrr|sss|ttt|uuu|vvv|www|xxx|yyy|zzz)\w*\b');

DELETE FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE
  REGEXP_CONTAINS(ngram, r'(?i)\b(?:included|geriatric|geriatrics|hong|kong|communist|firms|firm|servants|servant|republic|african|perspectives|iron|cage|revisited|dif|fer|ent|impulse|responce|water|dissertation|holy|roman|empire|diseases|transmitted|wto|rating|nurses|practice|psychology|bulletin|effects|trials|wealth|funds|net|safety|barak|obama|president|developers|effects|fixed|phd|thesis|leader|toward|litigation|commitment|domestic|feeding|milk|fetal|technology|publications|power|plants|marketing|management|voting|rowntree|communications|legislative|park|industry|socialist|homelessness|disclosed|receipt|action|plan|married|behaviour|warrant|consistency|level|medicare|advisory|yearbook|indian|china|census|prices|past|four|decades|ref|housing|childhood|banks|intangible|infection|room|visits|thinking|skills|radio|judicial|credit|card|qual|saf|justice|hierarch|ical|mechanism|industrial|pharmaceutical|scheme|single|rules|german|wage|property|protection|journalj|mill|scottish|contributions|managers|sector|projects|items|attorney|general|insurance|adams|works|too|far|reporting|medicaid|programs|relatively|stable|remained|welfare|tract|infections|urinary|comparative|adjustment|quotation|marks|omitted|springer|choice|amicus|curiae|briefs|morning|news|santa|clara|county|economic|insurance|transaction|written|permission|peace|prize|tobacco|involvemen|board certified|lactation|disability|dublin|colonial|rule|asian|chinese|shocks|brace|jovanovich|historical|career|capabilities|memorial|charterdate|date|last|accessed|era|crime|bus|highway|learning|eastern|sharp|mary|birch|attorneys|budget|appropriations|loan|psychological|woods|hopkins|bloomberg|sector|onset|strategies|artery|bypass|taft|zone|indicators|reviewed|peer|equilibrium|wall|street|corp|hall|contract|violation|estate|agents|accountants|maynard|keynes|authors|gratefully|acknowledge|melinda|gates|transformational|hierarchy|process|charitable|trusts|judiciary|latin|janata|hispanic|money|imperial|authors|contributed|equally|philosophical|bundesrepublik|disclaimer|usual|applies|customer|announcements|resonance|imaging|affairs|york|new|library|transactions|authorization|defence|valley|segregation|flows|abnormal|impact|hazards|cox|debit|aviation|organisms|ulcer|toronto|awhonn|immune|arch|dis|child|tax|life|events|serotonin|reuptake|immigration|auto|listed|members|member|towards|attitudes|pearson|correlation|coefficients|joint|problem|solving|joanna|briggs|financial|statement|fraud|adm|pharm|dent|oral|disclosure|computer|supported|cooperative|systolic|blood|pressure|linking|stata|software|lagged|variables|physical|levels|right|hand|side|atomic|energy|cold war|baby|designation|safe|medication|practices|koninklijk|aardrijkskundig|strongly|agree|nuclear|oliver wendell|holmes|jim crow|mine|blood|pressure|measurement|potentially|inappropriate|medications|voluntary|assisted|dying|dispute|broadcasting|thai|rak|competent|bar|sovereign|immunity|pulse|oximetry|screening|armed|confl|ict|conflict|alec|stone|sweet|persian gulf|dow jones|entrepreneurial|orientation|construct|views|expressed|here|physician|fee|schedule|white|house|generalized|estimating|equations|none|declared|tribes|seema|verma|moral hazard|kay|lehman|schlozman|play|different|roles|fondazione|giacomo|brodolini|panchayati|raj|northern|mariana|primus|inter|pares|arch|pediatr|adolesc|baby|boom|generation|immune|defic|syndr|malcolm|baldrige|acquir|creative|commons|license|license|million|articles|downloaded|cms|administrator|seema|armed|soon|became|apparent|dually|eligible|beneficiaries|hundred|thousand|dollars|comment|charles|evans|hughes|cash|vertical|fiscal|trading|pacta|sunt|servanda|spanish|small|greatest|extent|possible|eco|nom|ically|currency|argument|put|forward|create|japanese|superior|strongly|disagree|turnover|none|different|share|matthew|soberg|shugart|hhs|secretary|alex|northern|ireland|executive|british|film|azar|tunku|abdul|rahman|agree|edinburgh|postnatal|depression|sovereign|australia|australian|lee|kuan|yew|lok|sabha|frankfurter|allgemeine|zeitung|league|baseball|opinion|blue|causality|tests|annu|rev|autoregressive|distributed|lag|universiti|sains|malaysia|osama|bin|laden|traded|adjusted|odds|ratios|africa|acta|psychiatrica|scandinavica|reference|london|aged|hedge|activism|cluster|randomised|controlled|aggregate|production|function|canada|corresponding|author|therapeutic|dormant|commerce|clause|please|address|correspondence|osf|saint|francis|demo|cratic|behaviors|australasian|american|commerce|influence|transnational|healthcare|products|midwest|networking|site|conditional|literature|multifactor|questionnaire|extractive|industries|transparency|user|monte|carlo|simulation|palestinian|detail|below|harvard|kennedy|wholly|tenure|defense|venture|conditional|forest|stewardship|malay|militarized|united kingdom|validity|appalachian|approval ethical approval|register notice|notice|ethics committee approval|treasury board |shared savings program|smu dedman|scott|gottlieb|binding instrument|dred|scott|democratic presidential candidate|psychiatry|psychiatr|epidemiol|kristian|skrede|gleditsch|orang|suku|laut|bridge|beth|israel|deaconess|ethical considerations ethical|ghana|virginia|polytechnic|liverpool|john|moores|approval|state statistical bureau|shanghai|jiao|tong|vrije|universiteit|amsterdam|akhil|reed|amar|cent|intervals|presidential|becoming|increasingly|difficult|island|public relations efforts|unionist|utilities|franklin|delano|roosevelt|opioid|overdose|deaths|ethical approval ethical|climate|postpartum|hemorrhage|response|keynesian|phillips|curve|showed|little|interest|evaluating complex|interventions|ethos|bowling|sri lankan|ben|allen|friedrich|ebert|stiftung|vio|lence|search|premier|irish|army|amazon|mechanical|turk|road|apnea|obstructive|sleep|susilo|bambang|yudhoyono|attributionnoncommercial|infl|uence|asa|visit|ben|franklin|metal|fabricated|crescent|nihon|keizai|shimbun|copyright|clearance|vehicle|miles|traveled|corriere|della|sera|inc|sas|arab|gulf|refers|syrian|wissenschaften|prestige|sally|engle|merry|pope|john|paul|centrally planned economies|diabetes|fernando|henrique|cardoso|corpus|christi|period|immediately|following|smoking|cessation|interventions|interval|cent|jon|redmayne|swedish|yusof|ishak|arts|john|hart|ely|translational|sciences|food stamp|heavily indebted poor|birmingham|chittagong|hill|tracts|philippine|daily|inquirer|plain|dealer|direct|reprint|requests|petroleum|baltic sea|economically active population|responsible party government|political economy perspective|centrally planned economy|republican national convention|relational social capital|achieve sustainable development|social network perspective|lords select committee|current population reports|opposition political parties|ethnic minority|political party affiliation|parliamentary select committee|seymour|martin|lipset|dans|les|pays|rotated|component|matrix|kansas|star|national collaborating centre|private employment agencies|parallel trends|assumption|nina|glick|schiller|persistent|organic|pollutants|genetically|modified|food|geriatr|gerontol|int|nature remains neutral|osce participating states|mississippi|occupational outlook|handbook|william|henry|harrison|zhonghua|renmin|gongheguo|universitat|pompeu|fabra|sadc gender protocol|perinatal core measures|mexican|semistructured interview|guide|puerto|rican|ser|vices|palm|beach|placed greater|emphasis|inflation targeting|regime|achieve|desired|outcomes|expanded academic|asap|chancellor|angela|merkel|armin|von|bogdandy|erp|environment|eur|signifi|cance|prudential regulation authority|sex workers|protracted|william|jennings|bryan|congressional oversight|overlooked|foods|injuries|von|der|leyen|tokyo|sociale geografie|published|neue juristische|wochenschrift|mekong|rocke|fel|ler|duration|coefficient|began|scores|indicating|greater|core jewish|municipal solid waste|acute coronary|syndromes|iris marion|young|houghton mifflin|harcourt|select|lifts|medicines|list|prisma|diagram|affect job satisfaction|temperance|obstetric telephone|triage|ebsco|masterfile|chain|face|similar|challenges|william|julius|wilson|printing|proportional representation electoral|millennium|defi|ned|clearly|larry|oakes|coalition provisional authority|primary outcome|measure|daniel|patrick|moynihan|continuous glucose|monitoring|politburo standing committee|mona|lena|krook|southern christian|stanford|electoral commission|green innovation|market|party|organizations|private|environmental|specific|current|still|according|major|experience|foreign|cultural|school|institutional|south|provided|workers|strategic|regional|decision|area|participants|companies|increased|activities|systems|means|program|result|board)\b');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

DELETE FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE
  -- Entries with punctuation or special characters between or around words in trigrams
REGEXP_CONTAINS(
    ngram,
    r'(?i)(\b[[:alnum:]]+[.,;():?!\[\]–\-«»][[:space:]]*[[:alnum:]]+[[:space:]]*[[:alnum:]]+\b|\b[[:alnum:]]+[[:space:]]*[[:alnum:]]+[[:space:]]*[.,;():?!\[\]–\-«»]\b|[.,;():?!\[\]–\-«»][[:space:]]*[[:alnum:]]+[[:space:]]*[[:alnum:]]+\b|\b[[:alnum:]]+[[:space:]]*[[:alnum:]]+[[:space:]]*[.,;():?!\[\]–\-«»]$|\b[[:alnum:]]+[[:space:]]*[‘’\'"«»][[:space:]]*[[:alnum:]]+\b|\b[[:alnum:]]+,[[:space:]]*[‘’\'"«»][[:space:]]*[[:alnum:]]+\b)'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)(\b[[:alnum:]]+[.,;():?!\[\]–\-«»][[:space:]]*[[:alnum:]]+[[:space:]]*[[:alnum:]]+\b|\b[[:alnum:]]+[[:space:]]*[[:alnum:]]+[[:space:]]*[.,;():?!\[\]–\-«»]\b|[.,;():?!\[\]–\-«»][[:space:]]*[[:alnum:]]+[[:space:]]*[[:alnum:]]+\b|\b[[:alnum:]]+[[:space:]]*[[:alnum:]]+[[:space:]]*[.,;():?!\[\]–\-«»]$|\b[[:alnum:]]+[[:space:]]*[‘’\'"«»][[:space:]]*[[:alnum:]]+\b|\b[[:alnum:]]+,[[:space:]]*[‘’\'"«»][[:space:]]*[[:alnum:]]+\b)'
)
  OR
  REGEXP_CONTAINS(ngram, r'\d')
  OR
  REGEXP_CONTAINS(
    ngram,
    r'\b[[:alnum:]]+[[:space:]]\.\.[[:space:]]*'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'\b[[:alnum:]]+[[:space:]]*\.[[:space:]]*\.+'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'\b[[:alnum:]]+[[:space:]]+\([[:alnum:]%]+\)'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'\b[[:alnum:]]+[[:space:]]*&[[:space:]]*[[:alnum:]]+\b'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'\b[[:alnum:]]+[[:space:]]*/[[:space:]]*[[:alnum:]]+\b'
    r'|\b[[:alnum:]]+[[:space:]]+[[:alnum:]]+[[:space:]]*/\b'
    r'|\b[[:alnum:]]+/[[:space:]]+[[:alnum:]]+[[:space:]]+[[:alnum:]]+\b'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b[[:alnum:]]+[[:space:]]*[:‘’"“”`´]+[[:space:]]*[[:alnum:]]+[[:space:]]*[[:alnum:]]+\b'
    r'|\b[[:alnum:]]+[[:space:]]+[[:alnum:]]+[[:space:]]*[:‘’"“”`´]+\b'
    r'|\b[[:alnum:]]+[:‘’"“”`´][[:space:]]*[[:alnum:]]+[[:space:]]+[[:alnum:]]+\b'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b[[:alnum:]]+[[:space:]]+[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]+[[:space:]]+[[:alnum:]]+\b'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)^\b[[:alnum:]]+[[:space:]]+[[:alnum:]]+[[:space:]]*[‘’\'"–-]+\b|\b[[:alnum:]]+[[:space:]]*[‘’\'"–-]\b'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b([a-zA-Z0-9]+[[:space:]]+[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]+[[:space:]]+[a-zA-Z0-9]+|'  -- Accented characters in the second word
    r'[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]+[[:space:]]+[a-zA-Z0-9]+[[:space:]]+[a-zA-Z0-9]+|'  -- Accented characters in the first word
    r'[a-zA-Z0-9]+[[:space:]]+[a-zA-Z0-9]+[[:space:]]+[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]+)\b'  -- Accented characters in the third word
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b\w+[.,:;?!]\s*—\s*\w+\b'
)
  OR
  -- Entries with digits in trigrams
  REGEXP_CONTAINS(ngram, r'\d')
  OR
  -- Single-letter, two-letter, or three-letter words within trigrams
  REGEXP_CONTAINS(ngram,r'(?i)\b[a-z]{1,2}\b')
  OR
  REGEXP_CONTAINS(ngram,r'(?i)\b[^a-z\s]{1,3}\b')
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b\w+(\s+\w+)*[.,:;?!]\s*—\s*$'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b\w+(\s+\w+)*\s+—\s*\b(\w+)?\s*$'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b\w+(\s+\w+)*\s+—\s*$'
)
  OR
  -- Non-English characters or words with mixed special characters
  REGEXP_CONTAINS(
    ngram,
    r'\b(?:[^\w\s]*[^\w\d\s]+[^\w\s]*)+\b'
  )
  OR
  -- Standalone dashes or entries with a dash followed by a word
  REGEXP_CONTAINS(
    ngram,
    r'\b—\b|\b—\s+\w+|\w+\s+—\b'
  )
  OR
  -- Empty or whitespace-only segment within the ngram between words
  REGEXP_CONTAINS(
    ngram,
    r'(^| )\s+($| )'
  )
  OR
  -- Entries with square brackets, hyphens, or multiple periods
  REGEXP_CONTAINS(
    ngram,
    r'\[.*\]|-|\.\s*\.\b'
  )
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)\b(?:[[:alnum:]]+[[:space:]]+[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]\b|[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]\b[[:space:]]+[[:alnum:]]+[[:space:]]+[[:alnum:]]+\b|[[:alnum:]]+[[:space:]]+[[:alnum:]]+[[:space:]]+[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]\b)'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)(\b[[:alnum:]]+\s+[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]\s+[[:alnum:]]+\b|\b[[:alnum:]]+\s+[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]\b|\b[àáâäæãåāçéèêëēėęîïíīįìôöòóœøōõüùúūñßÿý]\s+[[:alnum:]]+\b)'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)(^à\s+[[:alnum:]]+\s+[[:alnum:]]+$|^[[:alnum:]]+\s+à\s+[[:alnum:]]+$|^[[:alnum:]]+\s+[[:alnum:]]+\s+à$)'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)(\b[[:alnum:]]+\s+[[:alnum:]]+[[:space:]]*[&+•]\b|\b[[:alnum:]]+[[:space:]]*[&+•]\s+[[:alnum:]]+\b|\b[&+•]\s+[[:alnum:]]+\s+[[:alnum:]]+\b)'
)
  OR
  REGEXP_CONTAINS(
    ngram,
    r'(?i)(^[[:alnum:]]+\s+[[:alnum:]]+\s+[&+•]$|^[[:alnum:]]+\s+[&+•]\s+[[:alnum:]]+$|^[&+•]\s+[[:alnum:]]+\s+[[:alnum:]]+$)'
)
 OR
 REGEXP_CONTAINS(
    ngram,
    r'(?i)\b[[:alnum:]]+\s+[[:alnum:]]+\s*[\)\(\%\]]+\s*[\%\)]?\b'
)
  OR
 REGEXP_CONTAINS(
    ngram,
    r'(?i)\b[[:alnum:]]+\s*\([[:alnum:]]*\)%?\b|\b[[:alnum:]]+\s*[[:alnum:]]+\s*[\(\)\%]+\b|\b[[:alnum:]]+\s*\([\)\%]+\b'
)
 OR
 REGEXP_CONTAINS(
    ngram,
    r'(?i)\b[[:alnum:]]+\b\s*[[:alnum:]]*\s*\(\s*%\s*\)'
)
  OR
  NOT REGEXP_CONTAINS(
    ngram,
    r'(?i)\b[[:alnum:]]+\s*\(?\)?\s*[[:alnum:]]+\s*\(?\)?\s*[[:alnum:]]+\s*\(?\)?\b'
)
  OR
  NOT REGEXP_CONTAINS(
    ngram,
    r'(?i)^\(?[[:alnum:]]+\)?\s+[[:alnum:]]+\s+\(?[[:alnum:]]+\)?$|^[[:alnum:]]+\s+\(?[[:alnum:]]+\)?\s+[[:alnum:]]+$|^[[:alnum:]]+\s+[[:alnum:]]+\s+\(?[[:alnum:]]+\)?$'
);

DELETE FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE
 REGEXP_CONTAINS(ngram, r'(?i)\b(?:alexander|chair|lamar|employed|awas|tingni|lisa|dionne|lento|professor|jmir|mhealth|uhealth|contraceptive|pills|passed|available|solve|state council issued|federal capital territory|thought|capital|speaker|pelosi|managerial|public policy objectives|relative absorptive capacity|pharmacy|setting|principal axis factoring|clinic|proceedings|waste|disposal|receiver|operating|characteristic|national popular vote|iop conference series|various|actors|involved|state security forces|resident|assessment|instrument|organizational|citizenship|behaviours|candidate|selection|procedures|optimal|capital|existing social networks|national prescribing centre|increasing job satisfaction|medically underserved areas|amyotrophic|lateral|sclerosis|publicly available documents|cheng|kung|cpc|healthy workplace intervention|stickiness|alimentarius|efficacy|interpretive structural modelling|third leading cause|perceived insider status|pure technical efficiency|frail elderly people|dynamic capability perspective|percutaneous|coronary|intervention|reviews contemporary sociology|penn state milton|catholic|reported outcome measures|acute|psychiatric|wards|natl|acad|sci|directly|anthony|kerr|proc|inform|decis|mak|code|pink|algorithm|shoulder|dystocia|checklist|defined|contribution|plans|community development corporation|providing timely reports|ensure sustainable sourcing|declining social capital|various political parties|socially responsible ways|mutually beneficial relationships|workplace employee relations|kingdom central council|addressing social determinants|local authority social|western cape province|various government agencies|simple majority vote|ongoing professional development|capital structure decisions|continuous professional development|ceo ethical leadership|western pacific region|mostly harmless econometrics|nile|virus|politically connected directors|federal securities laws|empowered participatory governance|imprisonment war veteran|ganpatrao|kadam|marg|interview|lasted|approximately|minnesota|effect indirect effect|remains|largely|unexplored|malays|ethnic civil war|visually impaired people|secondhand|smoke|exposure|hospitals|prescribing|core labor|latest breaking stories|diminishing marginal returns|angeles|pharmacists|aarp|dewan|perwakilan|rakyat|large multinational corporations|federal government employees|achieving gender equality|diff|erent|ways|complex social problems|flexible|staffing|arrangements|densely populated urban|comparison jewish communities|shape public policy|brand|name|drugs|logistics|banking|employment status employed|state council issued|public employee unions|kim|dae|jung|margaret|hamburg|partial|mediating|effect|television|shared governance council|home|parenteral|nutrition|compulsory military service|bone|marrow|transplant|pacific region|collegiate|athletic|uti|possidetis|juris|kenya|japan|enrollees|jus|cogens|norms|efta|surveillance|ceo|multiple large shareholders|federal district judge|mostly harmless econometrics|price|waterhouse|coopers|significantly|negatively|correlated|temporary protected status|subsidiary absorptive capacity|pollutant|discharge|core state powers|third|largest city|job pursuit intention|accid|anal|prev|advanced manufacturing technologies|dutch reformed church|historia|del|derecho|federal employee|viewpoint|concerning friendly relations|composite reliability values|appendix|follows|overleaf|vector|autoregression|mapping policy preferences|indus waters treaty|alpha composite reliability|pollutant|discharge|elimination|planned parenthood|specialist community public|resale price maintenance|political weekly special|influencing public policy|ethics committee approved|lisbon european council|squares|structural|equationmodeling|npc|standing committee|chemical weapons convention|western sydney local|politically relevant ethnic|voter registration drives|application|programming|interface|oecd|development centre|latent dirichlet allocation|mobile phone|usage|addison|wesley|longman|designing social inquiry|allowing third parties|universal adult suffrage|revised|manuscript|received|posttraumatic|stress|symptoms|oecd|outlook|college student development|socially responsible manner|seoul|bmj|precarious legal status|nationally representative surveys|collateralized|debt|obligations|norwegian refugee council|actions speak louder|reasons|discussed|above|transit|oriented development|already|mentioned|above|harold|hongju|koh|crown|prosecution service|composite|reliability|ave|requires|careful|consideration|polish|constitutional|tribunal|lebanese|iab|church|check|enclosed|phone|way|people|think|universitas gadjah|mada|relevant|ceos|advertising|standards|authority|labour force surveys|hillary rodham clinton|european public prosecutor|senior leadership positions|domestically|produced|goods|partido|revolucionario|institucional|bipartisan|extremely|diffi|cult|wildlife|aid|taxes|relevant|lucian|arye|bebchuk|central government transfers|reduce labor costs|religious|freedom|restoration|interpersonal|nationally representative samples|advanced capitalist economies|alma ata declaration|professional sports teams|peripherally inserted central|obstetric emergency drills|occupational|pension|marion|kauffman|federal government established|lead independent director|job satisfaction job|centraal|bureau|voor|hold governments accountable|democrat ron wyden|blacks represent blacks|invalid vote campaigns|exports|plus|imports|overprint|preview|option|participatory rural appraisal|mentally|disordered|offenders|jones|lang|lasalle|particularly|hard|hit|authentic|leadership development|frontline service employees|calcium|channel|blockers|moderated|mediation|hypotheses|journalism|award|honorable|honorable|mention|spot|award|honorable|mention|ewing|marion|kauffman|ford|journalism|award|gets|measured|farm|suicide|unfunded mandates reform|nation outcome scales|augmented dickey|fuller|privately owned land|improve operational efficiency|legislature itself appoints|gandhi national rural|albert einstein college|zhongguo tongji chubanshe|valid votes cast|seemingly unrelated regressions|cape coast castle|boardroom gender diversity|chicago|transient|ischemic|attack|civil service laws|campbell systematic reviews|commonwealth grants commission|robin lynn driver|neural|tube|defects|civil war ended|brisbane|annual arcom conference|tmt gender diversity|promote healthy eating|corruption eradication commission|modern nation state|cross river state|raised concerns regarding|ongoing civil war|shriver national institute|lord privy seal|configurational performance predictions|rcpsych academic faculty|academic faculty rather|electoral|gender quotas|diabetic|foot|ulcers|socially constructed nature|bovine|spongiform|encephalopathy|hold public hearings|subjective performance measures|naval war college|city council voted|political economy society|social responsibility affect|iim kozhikode society|kozhikode|iso|doi|icj|reports|nurs|ethics|educ|couns|letter|dated|jemerald|emerald|emerging|url|clr|isbn|hbk|jewish|supplementary|file|political economy|add|mss|usd|unts|live|births|qtr|usc|pulmonary|arterial|hypertension|public relations practitioners|service recovery performance|european administrative space|atlas|narodov|mira|calouste|gulbenkian|notes|medium|overwritten|nonprofit|starvation|cycle|assertive|outreach|teams)\b');


DELETE FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE
  -- if *any* token in the trigram is JUST punctuation…
  REGEXP_CONTAINS(ngram,
  r'(?:^|[[:space:]])[^[:alnum:][:space:]]+(?:$|[[:space:]])');

-- delete any 2charchters token form a trigrams
DELETE FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE
  REGEXP_CONTAINS(
    ngram,
    r'\b[[:alnum:]]{2}\b'
  );

DELETE
-- any character that isn’t in the everyday printable range (space through tilde), including all control codes and most invisible Unicode
FROM
  `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE
  REGEXP_CONTAINS(  ngram, r'[^\x20-\x7E]');


DELETE FROM `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE EXISTS (
  SELECT 1
  FROM UNNEST(SPLIT(ngram, ' ')) AS tok WITH OFFSET AS pos
  WHERE
    -- punctuation _after_ the 1st or 2nd word:
    (pos IN (0,1) AND REGEXP_CONTAINS(tok, r'[[:punct:]]$'))
    OR
    -- punctuation _before_ the 2nd or 3rd word:
    (pos IN (1,2) AND REGEXP_CONTAINS(tok, r'^[[:punct:]]'))
);

DELETE FROM
           -- delete all entries which are not trigrams
  `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
WHERE
  ARRAY_LENGTH(REGEXP_EXTRACT_ALL(ngram, r'\S+')) != 3;
--%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
-- check for the uniq combination for ID and ngram
-- 1) List every (id, ngram) whose rows disagree on count
SELECT
  id,
  ngram,
  ARRAY_AGG(DISTINCT count ORDER BY count) AS distinct_counts,
  COUNT(*)                             AS total_rows,
  COUNT(DISTINCT count)               AS distinct_count_values
FROM
  `clarivate-datapipline-project.lg_jstor.trigrams_cleaned`
GROUP BY
  id, ngram
HAVING
  DISTINCT_COUNT_VALUES > 1;
--%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

CREATE OR REPLACE TABLE
  `clarivate-datapipline-project.lg_jstor.trigrams_cleaned_unique` AS

SELECT
  id,
  LOWER(ngram) AS ngram,
  SUM(count) AS count
FROM
  `clarivate-datapipline-project.lg_jstor.unigrams_cleaned`
GROUP BY
  id,
  ngram;