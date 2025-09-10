-- we can clean the uni_, bi_ and trigram data tables using stopwords

-- remove all words that have from 1 fo 2 characters and numbers since we do not want to have have words
-- of this length in the collection of concepts. The number of characters in the stop-words can be adjusted.
-- find the most common 3,4,5,6 letter words and exclude all of them but those present in an allow list

--%%%%%%%%%%%%%%%%%%%%%% query to find the most common 1,2,3,4, etc. letter words
SELECT distinct ngram, sum(count) as sumcount
FROM `clarivate-datapipline-project.lg_jstor.unigrams_cleaned`
WHERE REGEXP_CONTAINS(ngram, r'\b\w{4}\b')
group by ngram
order by sumcount desc;
--%%%%%%%%%%%%%%%%%%%%%%%


CREATE OR REPLACE TABLE `clarivate-datapipline-project.lg_jstor.unigrams_cleaned` AS
SELECT
  -- keep all columns except old `ngram`
  * EXCEPT(ngram),
  -- store trimmed + lowercased as the final `ngram`
  TRIM(LOWER(ngram)) AS ngram
FROM `clarivate-datapipline-project.lg_jstor.unigrams_deduplicated`
WHERE
  -- 1) Not a short word (1 or 2 letters)
  LENGTH(TRIM(ngram)) NOT BETWEEN 1 AND 2

  -- 2) If it’s 3 letters, it must be in the allowlist (like "the","and","for")
  AND NOT (
    LENGTH(TRIM(ngram)) = 3
    AND LOWER(TRIM(ngram)) NOT IN ("law", "job", "age", "tax", "war", "usa")
  )

  AND NOT (
    LENGTH(TRIM(ngram)) = 4
    AND LOWER(TRIM(ngram)) NOT IN ("work", "city")
  )

  AND NOT (
    LENGTH(TRIM(ngram)) = 5
    AND LOWER(TRIM(ngram)) NOT IN ("urban", "state", "grant", "japan", "spain", "trump", "egypt", "islam", "kenya", "local")
  )

  AND NOT (
    LENGTH(TRIM(ngram)) = 6
    AND LOWER(TRIM(ngram)) NOT IN ("policy", "public", "region", "budget", "county", "zoning")
  )

  AND NOT (
    LENGTH(TRIM(ngram)) = 7
    AND LOWER(TRIM(ngram)) NOT IN ("citizen", "service", "council", "finance", "charter")
  )

  AND NOT (
    LENGTH(TRIM(ngram)) = 8
    AND LOWER(TRIM(ngram)) NOT IN ("election", "planning", "governor")
  )

  AND NOT (
    LENGTH(TRIM(ngram)) = 9
    AND LOWER(TRIM(ngram)) NOT IN ("community", "democracy", "authority", "territory", "ordinance")
  )

  AND NOT (
    LENGTH(TRIM(ngram)) = 10
    AND LOWER(TRIM(ngram)) NOT IN ("leadership", "compliance", "federalism")
  )

  AND NOT (
    LENGTH(TRIM(ngram)) = 11
    AND LOWER(TRIM(ngram)) NOT IN ("bureaucracy")
  )

  AND NOT (
    LENGTH(TRIM(ngram)) = 12
    AND LOWER(TRIM(ngram)) NOT IN ("coordination", "constitution", "metropolitan", "unemployment", "bureaucratic")
  )

  -- 3) Exclude numeric, special chars, underscore, multi-token strings with a single regex
  AND NOT REGEXP_CONTAINS(
    TRIM(LOWER(ngram)),
    r'[^\w\s]|\d|^(?:_.*)|(?:_.*)$|\s'
  )

  -- 4) Exclude empty after trimming
  AND TRIM(LOWER(ngram)) <> ''

  -- 5) Exclude all words longer than 12 letters
  AND LENGTH(TRIM(ngram)) <= 12;

-- use stopwords cleaning (optionaly)
DELETE FROM `clarivate-datapipline-project.lg_jstor.unigrams_cleaned`
WHERE  REGEXP_CONTAINS(
  ngram,
  r'(?i)\b(the|staff|members|raises|questions|particularly|relevant|basic needs|much|greater|particularly|useful|chapter|concluding chapter|preferences|policy preferences|confidence|confidence intervals|world quarterly|behavior|political behavior|traced back|central argument|liberal democratic|deeply|divided|diff erent|different|diff|erent|one|two|three|four|five|six|seven|especially|since|past|decade|provide|provide evidence|four chapters|chapters|measured|using|consent|became|increasingly|rates|rate|urgent|need|coping strategies|social structure|varying|degrees|percentage|points|qualitative|methods|common|method|much|larger|involved|deeper|challenges faced|faced|material culture|matherial|only|through|examine|whether|mobile phone|phone|factors affecting|affecting|contextual|contextual factors|empirical|material|dependent variables|variables|variable|gross domestic|university medical|relatively|appendix|discriminant validity|border wall|wall|presented|here|significantly|lower|conference|abstracts|during world|during|lessons learned|national political|indirect effects|indirect|original|work|presidential poster|root|causes|turning point|turning|newly|arrived|civic|engagement|transnational social|positive|effects|nation states|challenges facing|should consider|intergroup contact|factors influencing|international social|welcome addition|negative consequences|social context|achieved through|central african|give rise|author|argues|peace process|european political|action plan|social status|foreign relations|state department|university hospital|destination countries|customer|satisfaction|levels|further reading|population growth|conflicting interests|evidence suggests|competitive advantage|analytical framework|foreign minister|worth noting|high degree|asia pacific|anonymous reviewers|contemporary political|congenital heart|program arranged|international humanitarian|short|public support|notices|critical discourse|high degree|york city|every|international legal|through social|social democratic|domestic political|european social|independent variables|determine|whether|control variables|international monetary|power|york times|english language|congress|increasingly|american sociological|copyright|abstracts|accuracy|including|online|look|forward|notable|within|offspring|outside|negative emotions|proposed|model|emotions|structured|around|year|good|taking|care|brand|shift|water|towards|example|direct|because|important|global|service delivery|delivery|significant|interests include|include|contribution|another|daily|life|positively|associated|bring|together|exchange|rate|family life|party system|important|fixed|practices|almost|best|exclusively|global social|camp|significant|effect|long|annual|meeting|well|term|known|police|aasld|denotes|general|assembly|officers|long|history|often|ocean|being|part|despite|river|lake|used|last|part|aspects|large|small|risk|various|particular|across|possible|first|made|least|squares|task|draws|attention|draw|level|lived|when|authors|argue|issues|anyone|final|food|once|or|if|next|near|far|close|impact|highly|small|natural|again|related|based|accordingly|dagestantsev|absolute|kodak|EASL|former|late|little|big|early|where|associate|news|some|cases|professor|errors|focus|cannot|them|are|wfx|Seven|vote|toiletries|acquire|Correspondence|challengers|hepatitis|them|help|afp|goes|brings|til|beyond|themselves|reflect|sample|role|mass|media|place|people|upon|find|emerald|such|takes|such|edited|light|book|offers|shed|insight|third|free|purpose|second|vast|literature|order|reprints|trade|published|comparative|analysis|full|everyday|corresponding|higher|under|distributed|deal|level|better|take|host|three|recent|these|what|extent|studies|other|forms|previous|after|years|theoretical|results|likely|types|different|findings|these|less|would|other|like|many|text|among|over|wide|other|local|each|toward|attitudes|wiley|toward|other|between|against|although|while|could|as|those|press|first|time|both|sense|make|able|early|visit|please|information|apart|think|very|number|about|abstract|issue|about|research|this|were|also|note|even|publishing|sons|data|from|away|from|there|which|most|review|reviews|paper|more|study|journal|article|with|been|than|rather|have|will|left|briefly|true|their|fried|must|folk|took|pencil|might|windows|into|that|they|came|and|is|of|in|to|for|with|on|by|at|an|a|thus|open|down|today|fail|inner|outer|before|after|help|helps|digit|held|older|century|quarterly|sage|oaks|open access|logistic regression|substance abuse|market share|mentioned above|minimum wage|rights reserved|signifi cant|statistical significance|international human|high quality|discussed above|control group|described above|potential conflicts|noted above|chronic disease|economic conditions|dynamic capabilities|international financial|likert scale|vice versa|same period|physical health|regression models|adverse events|current account|management science|offi cials|health needs|listed companies|services provided|strongly disagree|affirmative action|infl uence|value added|technical assistance|economic theory|heart failure|blood pressure|broad range|human beings|agency theory|success factors|personal communication|business models|heart disease|emphasis added|total quality|health conditions|international political|development process|family member|leadership style|york university|ownership structure|following section|case management|prescription drug|several times|planning process|supply chains|behavioral health|infectious diseases|continuous improvement|cultural heritage|grounded theory|american indian|negative relationship|clinical trial|business process|controlled trial|inter alia|government should|laid down|gender differences|political weekly|population health|cash flow|young women|standard deviations|bottom line|campaign finance|government printing|relative importance|publicly available|null hypothesis|great depression|developing world|political elites|turnover intention|advanced nursing|financial times|dispute settlement|accessed july| limited resources|electronic health|rapid growth|robust standard|health nurses|allied health|york state|social identity|european public|middle managers|selection process|political influence|state institutions|doing business|accessed march|basic books|current state|diffi cult|project team|civil wars|real world|social relationships|several reasons|helpful comments|leadership development|printing office|accessed june|training program|school board|international economic|months later|real interest|international criminal|british medical|discussed below|oecd countries|joint venture|london school|select committee|older workers|board size|strategic change|accessed january|drug abuse|nursing management|accessed april|social marketing|middle ages|noted earlier|political systems|equation modeling|chronic diseases|infection control|university college|educational attainment|standard error|odds ratio|medical records|mentioned earlier|come back|private health|accessed february|knowledge base|knowledge base|sixteenth century|readily available|resources available|stakeholder groups|randomized controlled|clearly defined|clearly|value chain|steady state|accessed august|multinational corporations|social inclusion|environmental health|without having|without|having|monetary union|offi cial|high performance|shareholder value|cancer patients|leadership styles|properly cited|medical record|digital technologies|health serv|accessed october|capital stock|until recently|continuing education|internal consistency|outcome measures|decision support|health plans|quality control|englewood cliffs|accessed november|accessed|external stakeholders|external|business case|adverse drug|driving force|puerto rican|executive officer|randomly selected|young children|medical treatment|several factors|political leadership|australian national|participants reported|agenda setting|individual rights|several decades|summary statistics|private equity|external factors|impor tant|social interactions|successful implementation|family caregivers|health management|structural change|regression analyses|interaction terms|improve patient|pain management|strong support|health|then|output|table|traveling|person|proving|should|kickstarter|clinical|force|physical|applied|psychology|product|users|disease|edward|patient|poster|pharmaceutical|nurses|nursing|nurse|tobacco|occupational|therapy|firm|firms|skills|psychology|organizational|disabilities|knowledge|form)\b'
)
OR   REGEXP_CONTAINS(ngram, r'(?i)\b(the|than|our|ties|contain|for|from|a|and|is|to|of|if|in|it|on|as|at|by|an|be|or|one|two|three|more|most|several|each|either|neither|his|her|their|this|which|has|have|do|does|did|publication|research|survey|study|data|analysis|results|findings|figure|table|chart|statistics|percent|years|months|days|hours|times|rate|increase|decrease|variable|sample|mean|average|summary|conclusion|system|goal|objective|criteria|parameter|procedure|formula|concept|model|framework|evaluation|testing|validation|example|illustration|case|factor|context|background|approach|strategy|project|initiative|organization|institution|entity|company|firm|business|enterprise|agency|office|department|division|team|task|role|position|occupation|field|category|classification|type|class|kind|sort|group|subset|section|part|unit|element|connection|association|relationship|bond|tie|partnership|collaboration|cooperation|interaction|communication|dialogue|exchange|discussion|agreement|alliance|support|benefit|asset|resource|opportunity|potential|possibility|value|importance|significance|worth|meaning|purpose|insight|understanding|awareness|knowledge|perception|recognition|sensitivity|about|over|between|through|during|after|before|since|until|now|then|when|always|never|today|tomorrow|yesterday|hour|minute|second|day|week|month|year|while|where|whose|can|cannot|will|would|should|could|may|might|must|shall|just|all|very|such|much|so|only|even|same|other|another|further|least|less|few|but|nor|yet|though|although|despite|however|moreover|therefore|thus|meanwhile|consequently|otherwise|because|due|no|john wiley|online|books|that|there|are|they|were|not|yes|x|we|find|that|had|who|many|po|liti|cal|been|review|sons|ltd|a|b|c|d|e|f|g|h|i|j|k|l|m|n|o|p|q|r|s|t|u|v|w|x|y|z|en|ti|journal|compilation|taking|into|account|full|text|archive|with|positively|associated|was|od|el|factors|©|et al. /|attribution|new|gdp|per|open|access|article|lth|ca|re|ea|lth|ca|publishing|blackwell|ef|fe|ct|quarterly|va|ri|ab|le|ar|ia|bl|equation|modeling|its|supply|total|nber|late|information|supporting|additional|history|see|supra|note|robert|wood|johnson|high|low|better|understand|how|you|know|what|also|out|pointed|nhs|trust|body|mass|older|among|imf|working|paper|good|shed|some|light|united nations general|use|disorders|disoders|bay|drug|forum|disorder|web|world|sloan|under|take|place|within|non|sine|qua|took|make|help|explain|why|quid|pro|quo|ann|intern|med|sigma|theta|tau|built|vol|rapid|prod|growth|innov|manag|index|along|these|lines|pay|close|attention|interviews|informant|key|morb|mortal|wkly|zero|lower|bound|medicine|gen|intern|she|said|she|higher|percentage|points|top|audit|mmwr|planning|these|answer|questions|staff|page|any|given|time|closed|doors|behind|chi|minh|suggest|studies|quality|any|form|without|maximum|likelihood|estimation|patients|patient|ill|terminally|aung|san|suu|volume|occup|environ|upper|theory|ratio|test|assoc|raises|important|questions|meeting|first|step|important|long|range|planning|get|things|done|excel|organizat|ional|russell|sage|almost|exclusively|version|using|spss|generally|accepted|accounting|applied|behavioral|birth|traditional|pain|symptom|well|goes|beyond|five|personality|infant|mortality|normed|fit|done|work|being|air|ibm|often|found|themselves|internet|imposed|upon|them|nursing|ols|exp|alcohol|clin|pushed|back|against|every|random|sampling|technique|estados|unidos|los|newly|pty|qsr|line|item|veto|order|entry|aan|den|alphen|esg|zur|beitrag|pdf|proof|sunday|once|again|become|rapidly|changing|turning|point|down|york university law|across|herald|ownership|stock|provide|strong|evidence|processing|language|natural|toxic|substances|exclusive|brain|injury|traumatic|control|those|bulla|cum|filo|des|gestion|soins|cognitive|denominator|lowest|hosp|viet|nam|ese|meetings|spinal|cord|ter|est|ing|burnout|inventory|maslach|therapy|papers|copy|editor|west south central|psy|chol|ogy|told|inside|epa|alien|tort|claims|auf|dem|weg|stem|cell|proton|pump|inhibitors|made|promoting|oil|living|making|needs|need|training|informed|give|consent|hospital|admission|rates|equal|opportunities|outer|shelf|view|commonly|held|allows|newborn|suggests|wisdom|common|police|offi|cers|postal|obtain|aus|politik|und|con|sul|tants|ruth|bader|ginsburg|alone|deep|vein|thrombosis|final|passage|themes|based|versus|informal|formal|provides|rank|sum|branch|ever|closer|nurse|types|phys|nutr|usa|like|change|paid|lip|signed|your|own|personal|manage|ment|white house central|main|themes|emerged|flood|sstt|ttuu|uudd|ttuu|uudd|ddii|perhaps|best|known|tin|maung|ccp|short|message|jun|jul|aug|sep|oct|nov|dec|jan|feb|mar|apr|may|used|lay|off|neonatal|iii|intensive|united states adopted|adopted|output|estimates|whether|draft|aff|airs|inpatient|mental|assets|old|used|widely|method|lives|matter|movement|black|maternal|vital|signs|overall|question|asked|whether|quick|tips|services|producer|niger|delta|york attorney general|used|qualitative|methods|fast|moving|consumer|fuzzy|set|qualitative|age|assistance|gain|deeper|insights|guiding|badan|pusat|cyan|magenta|yellow|dev|min|max|seems|worked|closely|together|nine|ngok|dinka|former|deputy|minister|waiting|homes|issues|amendment|rural urban rural|makes|intuitive|sense|accounts|sick|building|syndrome|video|game|later|meters|cubic|contra costa county|strategic international human|spent|sporting|lot|size|sci soc sci|proficient|limited|english|systemic|lupus|erythematosus|york economic policy|both|chama|cha|mapinduzi|classifying|improving|chronic|illness|pers|soc|psychol|railroad|urban rural urban|focus|groups|highly|competitive|global|mem|ber|women|attending|antenatal|fastest|growing|segment|human performance technology|international development community|hotel|join|uncertainty|holding|everything|else|illustrates|used|focus|groups|front|end|mixed|uses|outside|georg|thieme|verlag|uni|versity|having|mission|tool|obstet|gynecol|neonatal|positive|negative|ished|onl|ine|column|france|germany|italy|mode|symp|cloud|computing|adoption|stimulus|package|henk|schulte|nordholt|surrogate|sentencing|central bank digital|ieee computer society|include|individual|neck|surgery|sport|balance|amendments|herzegovina icg balkans|balkans|sentinel|event|phi|beta|kappa|draw|conclusions|syntax|aalto university school|internal combustion engine|islamic finance industry|islamic|myopic|loss|aversion|identified|assessing generalized anxiety|united methodist church|national equality bodies|die geschichte der|emission allowance trading|finland|home owners loan|jim crow era|dimensions|organisational citizenship behaviours|small bus econ|econ|saw|adam clayton|powell|alternative energy sources|donatella della porta|emergency operations center|international policy coordination|international trade administration|service operations management|transitional justice process)\b')
OR REGEXP_CONTAINS(ngram, r'\b\w*(aaa|bbb|ccc|ddd|eee|fff|ggg|hhh|iii|jjj|kkk|lll|mmm|nnn|ooo|ppp|qqq|rrr|sss|ttt|uuu|vvv|www|xxx|yyy|zzz)\w*\b');


--%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% TESTS %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
-- each ngram table has to have a unique count number for each pair 'id'<->'ngram'. To test for this we use test query
WITH bad_pairs AS (
  SELECT
    id,
    ngram,
    ARRAY_AGG(DISTINCT count ORDER BY count) AS distinct_counts,
    COUNT(DISTINCT count)                   AS distinct_count_values
  FROM
    `clarivate-datapipline-project.lg_jstor.unigrams_cleaned`
  GROUP BY
    id, ngram
  HAVING
    distinct_count_values > 1
)
-- Summary of offending pairs + the list of counts they have
SELECT
  id,
  ngram,
  distinct_counts
FROM
  bad_pairs
ORDER BY
  id, ngram;

-- for the `clarivate-datapipline-project.lg_jstor.unigrams_cleaned` table we have many (339060 out of450000) 'bad pairs'.
-- We will take a sum of the 'count' frequency for each unique 'id'<->'ngram' pair in a new table 'unigrams_cleaned_unique'.
CREATE OR REPLACE TABLE
  `clarivate-datapipline-project.lg_jstor.unigrams_cleaned_unique` AS

SELECT
  id,
  LOWER(ngram) AS ngram,
  SUM(count) AS count
FROM
  `clarivate-datapipline-project.lg_jstor.unigrams_cleaned`
GROUP BY
  id,
  ngram;