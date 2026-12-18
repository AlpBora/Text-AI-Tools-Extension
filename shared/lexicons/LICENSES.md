# Bundled Lexicon Sources & Licenses

All lexicons in `shared/lexicons/` are compiled by `scripts/build_lexicons.mjs` exclusively from permissive open-source datasets:

## 1. hermitdave/FrequencyWords (2018 OpenSubtitles)
- **Files used**: `en_50k.txt`, `tr_50k.txt`
- **Repository**: https://github.com/hermitdave/FrequencyWords
- **License**: MIT License (Copyright (c) 2016 Hermit Dave)
- **Usage**: Frequency weights (`Math.round(Math.log10(count + 1) * 100)`) for English and Turkish surface words.

## 2. wooorm/dictionaries (SCOWL en & Turkish Hunspell)
- **Files used**: `dictionaries/en/index.dic`, `dictionaries/en/index.aff`, `dictionaries/tr/index.dic`, `dictionaries/tr/index.aff`
- **Repository**: https://github.com/wooorm/dictionaries
- **Licenses**:
  - `dictionaries/en`: SCOWL / MIT-style permissive license (http://wordlist.sourceforge.net)
  - `dictionaries/tr`: MIT License (Copyright (c) 2014 Harun Reşit Zafer)
- **Usage**: Validation/filtering of OpenSubtitles corpus entries to eliminate subtitle typos and non-target-language artifacts.

## 3. ahmetaa/zemberek-nlp (Turkish Morphological Lexicon, Abbreviations, Places & Names)
- **Files used**: `morphology/src/main/resources/tr/master-dictionary.dict`, `proper.dict`, `abbreviations.dict`, `locations-tr.dict`, `person-names.dict`
- **Repository**: https://github.com/ahmetaa/zemberek-nlp
- **License**: Apache License 2.0 (Copyright 2018 Ahmet A. Akın, Mehmet D. Akın)
- **Usage**: Turkish root lemmas, POS tags, morphophonological irregularity flags, plus accepted Turkish abbreviations, place names, and person names.

## 4. streetsidesoftware/cspell-dicts (Software, Web Services, Companies & Gaming)
- **Files used**: `dictionaries/software-terms/dict/softwareTerms.txt`, `webServices.txt`, `dictionaries/companies/dict/companies.txt`, `dictionaries/gaming-terms/dict/gaming-terms.txt`
- **Repository**: https://github.com/streetsidesoftware/cspell-dicts
- **License**: MIT License (Copyright (c) Street Side Software)
- **Usage**: Accepted English/global software, web service, company, and gaming terminology without polluting prose edit-distance candidates.
