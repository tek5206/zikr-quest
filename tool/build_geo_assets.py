"""Builds assets/geo/cities.tsv and countries.tsv (offline city picker data).

Source data: GeoNames (CC BY 4.0) via the `geonamescache` PyPI package, and
country names from the `i18n-iso-countries` npm package (MIT).

    pip install geonamescache
    npm install i18n-iso-countries
    python tool/build_geo_assets.py <cities15000.json> <i18n-iso-countries dir>
"""
import json, re, sys, unicodedata

LANGS = ['en', 'tr', 'ar', 'es', 'bn', 'hi', 'de']
# Everyday names where the ISO list uses an administrative one.
OVERRIDES = {('PS', 'tr'): 'Filistin', ('US', 'hi'): 'संयुक्त राज्य अमेरिका', ('GB', 'bn'): 'যুক্তরাজ্য', ('PS', 'en'): 'Palestine', ('US', 'en'): 'United States', ('PS', 'de'): 'Palästina', ('PS', 'bn'): 'ফিলিস্তিন', ('PS', 'hi'): 'फ़िलिस्तीन'}
# Zones newer than the time zone database the app ships with, mapped to one
# with the same rules (Coyhaique split off in 2025 to UTC-3 all year).
ZONE_ALIASES = {'America/Coyhaique': 'America/Punta_Arenas'}
ARABIC = {'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ة': 'ه', 'ى': 'ي', 'ـ': ''}
LATIN = {'ı': 'i', 'ß': 'ss', 'ø': 'o', 'ł': 'l', 'đ': 'd', 'æ': 'ae', 'œ': 'oe', 'ð': 'd', 'þ': 'th', 'ə': 'a', 'ħ': 'h'}


def fold(s):
    """Must stay in step with foldForSearch in lib/data/city_directory.dart."""
    s = s.replace('İ', 'i').lower()
    s = ''.join(LATIN.get(c, ARABIC.get(c, c)) for c in s)
    s = unicodedata.normalize('NFD', s)
    # Strip Latin/Arabic combining marks only: Bengali and Devanagari vowel
    # signs are letters as far as searching is concerned.
    s = ''.join(c for c in s if not ('\u0300' <= c <= '\u036f' or '\u064b' <= c <= '\u065f'))
    s = unicodedata.normalize('NFC', s)
    return re.sub(r"[\s\-'’ʿʾ`.]+", ' ', s).strip()


def wanted(s):
    letters = [c for c in s if c.isalpha()]
    if len(letters) < 3:
        return False
    if all(c < '\u0250' for c in letters):
        return s[0].isupper() and not s.isupper()
    for lo, hi in (('\u0600', '\u06ff'), ('\u0980', '\u09ff'), ('\u0900', '\u097f')):
        if all(lo <= c <= hi for c in letters):
            return True
    return False


def main(cities_path, iso_dir):
    cities = list(json.load(open(cities_path)).values())
    cities.sort(key=lambda c: (-c['population'], c['name']))
    for c in cities:
        c['timezone'] = ZONE_ALIASES.get(c['timezone'], c['timezone'])
    zones = sorted({c['timezone'] for c in cities})
    zone_index = {z: i for i, z in enumerate(zones)}
    rows = []
    for c in cities:
        name = fold(c['name'])
        keys = []
        if c['population'] >= 200000:
            for a in c['alternatenames']:
                if wanted(a):
                    k = fold(a)
                    # An alternate that merely extends the name, or another
                    # key, adds nothing to a prefix search.
                    if k != name and k not in keys and not k.startswith(name):
                        keys.append(k)
        rows.append('\t'.join([
            c['name'], c['countrycode'],
            f"{c['latitude']:.3f}", f"{c['longitude']:.3f}",
            str(zone_index[c['timezone']]), '|'.join(keys)]))
    with open('assets/geo/cities.tsv', 'w', encoding='utf-8') as f:
        f.write('\t'.join(zones) + '\n' + '\n'.join(rows) + '\n')

    tables = {l: json.load(open(f'{iso_dir}/langs/{l}.json'))['countries'] for l in LANGS}
    with open('assets/geo/countries.tsv', 'w', encoding='utf-8') as f:
        f.write('\t'.join(['code'] + LANGS) + '\n')
        for code in sorted({c['countrycode'] for c in cities}):
            names = []
            for l in LANGS:
                n = OVERRIDES.get((code, l)) or tables[l].get(code) or tables['en'].get(code) or code
                names.append(n[0] if isinstance(n, list) else n)
            f.write('\t'.join([code] + names) + '\n')
    print(len(rows), 'cities', len(zones), 'zones')


main(sys.argv[1], sys.argv[2])
