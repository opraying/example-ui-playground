///|
/// Package-scoped immutable internationalization (`L10nCatalog`) with 64-bit FNV-1a
/// key hashing, 3-level fallback chain (primary -> fallback -> built-in English ->
/// raw key), plural rules (`zero` / `one` / `other`), logical direction (`Ltr` / `Rtl`),
/// and zero-restart `LocalePass` ambient snapshot publishing.

///|
#derive(Eq, Debug)
pub(all) enum TextDirection {
  Ltr
  Rtl
}

///|
pub fn TextDirection::is_rtl(self : TextDirection) -> Bool {
  match self {
    Rtl => true
    Ltr => false
  }
}

///|
fn primary_lang_subtag(locale : String) -> String {
  let trimmed = locale.trim().to_owned().to_lower()
  let chars = trimmed.to_array()
  let mut cut = chars.length()
  for i in 0..<chars.length() {
    if chars[i] == '-' || chars[i] == '_' {
      cut = i
      break
    }
  }
  if cut < trimmed.length() {
    trimmed[:cut].to_owned()
  } else {
    trimmed
  }
}

///|
pub fn TextDirection::from_locale(locale : String) -> TextDirection {
  match primary_lang_subtag(locale) {
    "ar" | "he" | "iw" | "fa" | "ur" | "ps" | "yi" | "dv" => Rtl
    _ => Ltr
  }
}

///|
#derive(Eq, Debug)
pub(all) enum PluralCategory {
  Zero
  One
  Other
}

///|
pub fn PluralCategory::suffix(self : PluralCategory) -> String {
  match self {
    Zero => ".zero"
    One => ".one"
    Other => ".other"
  }
}

///|
fn is_invariant_plural_locale(locale : String) -> Bool {
  match primary_lang_subtag(locale) {
    "zh" | "ja" | "ko" | "vi" | "th" | "id" | "ms" => true
    _ => false
  }
}

///|
pub fn resolve_plural_category(
  locale : String,
  count : Int32,
) -> PluralCategory {
  if count == 0 {
    Zero
  } else if is_invariant_plural_locale(locale) {
    Other
  } else if count == 1 || count == -1 {
    One
  } else {
    Other
  }
}

///|
const FNV1A_64_OFFSET_BASIS : UInt64 = 0xcbf29ce484222325UL

///|
const FNV1A_64_PRIME : UInt64 = 0x100000001b3UL

///|
fn fnv1a_step(hash : UInt64, byte : UInt64) -> UInt64 {
  (hash ^ (byte & 0xffUL)) * FNV1A_64_PRIME
}

///|
/// Deterministic 64-bit FNV-1a hash of a localization key.
pub fn l10n_key_hash(key : String) -> UInt64 {
  let mut h = FNV1A_64_OFFSET_BASIS
  for ch in key {
    let cp = ch.to_int().to_uint64()
    if cp <= 0x7fUL {
      h = fnv1a_step(h, cp)
    } else if cp <= 0x7ffUL {
      h = fnv1a_step(h, 0xc0UL | (cp >> 6))
      h = fnv1a_step(h, 0x80UL | (cp & 0x3fUL))
    } else if cp <= 0xffffUL {
      h = fnv1a_step(h, 0xe0UL | (cp >> 12))
      h = fnv1a_step(h, 0x80UL | ((cp >> 6) & 0x3fUL))
      h = fnv1a_step(h, 0x80UL | (cp & 0x3fUL))
    } else {
      h = fnv1a_step(h, 0xf0UL | (cp >> 18))
      h = fnv1a_step(h, 0x80UL | ((cp >> 12) & 0x3fUL))
      h = fnv1a_step(h, 0x80UL | ((cp >> 6) & 0x3fUL))
      h = fnv1a_step(h, 0x80UL | (cp & 0x3fUL))
    }
  }
  h
}

///|
priv struct L10nEntry {
  key : String
  value : String
}

///|
priv struct L10nTable {
  buckets : Map[UInt64, Array[L10nEntry]]
  count : Int32
  fingerprint : UInt64
}

///|
fn L10nTable::empty() -> L10nTable {
  { buckets: Map([]), count: 0, fingerprint: FNV1A_64_OFFSET_BASIS, }
}

///|
fn L10nTable::from_entries(entries : Array[(String, String)]) -> L10nTable {
  let buckets : Map[UInt64, Array[L10nEntry]] = Map([])
  let mut count = 0
  let mut fp = FNV1A_64_OFFSET_BASIS
  for pair in entries {
    let key = pair.0
    let value = pair.1
    let kh = l10n_key_hash(key)
    let vh = l10n_key_hash(value)
    fp = (fp ^ kh ^ (vh * 0x9e3779b97f4a7c15UL)) * FNV1A_64_PRIME
    match buckets.get(kh) {
      Some(arr) => {
        let mut replaced = false
        for i in 0..<arr.length() {
          if arr[i].key == key {
            arr[i] = { key, value, }
            replaced = true
            break
          }
        }
        if !replaced {
          arr.push({ key, value, })
          count += 1
        }
      }
      None => {
        buckets.set(kh, [{ key, value, }])
        count += 1
      }
    }
  }
  { buckets, count, fingerprint: fp, }
}

///|
fn L10nTable::lookup_hash(
  self : L10nTable,
  hash : UInt64,
  key : String,
) -> String? {
  match self.buckets.get(hash) {
    Some(arr) => {
      for e in arr {
        if e.key == key {
          return Some(e.value)
        }
      }
      None
    }
    None => None
  }
}

///|
fn L10nTable::lookup_hash_fast(self : L10nTable, hash : UInt64) -> String? {
  match self.buckets.get(hash) {
    Some(arr) if arr.length() == 1 => Some(arr[0].value)
    _ => None
  }
}

///|
/// Immutable localization snapshot for lock-free reads and zero-restart `LocalePass`.
///
/// Lookup chain:
/// 1. `primary` locale table
/// 2. `fallback` locale table
/// 3. built-in `english` table
/// 4. raw `key` string
pub struct L10nCatalog {
  locale : String
  fallback_locale : String
  direction : TextDirection
  priv primary : L10nTable
  priv fallback : L10nTable
  priv english : L10nTable
  priv id_hash : UInt64
}

///|
pub fn L10nCatalog::new(
  locale : String,
  primary : Array[(String, String)],
  fallback_locale~ : String = "en",
  fallback~ : Array[(String, String)] = [],
  english~ : Array[(String, String)] = [],
  direction~ : TextDirection? = None,
) -> L10nCatalog {
  let dir = match direction {
    Some(d) => d
    None => TextDirection::from_locale(locale)
  }
  let p_tab = L10nTable::from_entries(primary)
  let f_tab = L10nTable::from_entries(fallback)
  let e_tab = L10nTable::from_entries(english)
  let mut id_h = l10n_key_hash(locale)
  id_h = (id_h ^ l10n_key_hash(fallback_locale)) * FNV1A_64_PRIME
  id_h = (id_h ^ (if dir.is_rtl() { 1UL } else { 0UL })) * FNV1A_64_PRIME
  id_h = (id_h ^ p_tab.fingerprint) * FNV1A_64_PRIME
  id_h = (id_h ^ f_tab.fingerprint) * FNV1A_64_PRIME
  id_h = (id_h ^ e_tab.fingerprint) * FNV1A_64_PRIME
  {
    locale,
    fallback_locale,
    direction: dir,
    primary: p_tab,
    fallback: f_tab,
    english: e_tab,
    id_hash: id_h,
  }
}

///|
pub fn L10nCatalog::empty(locale~ : String = "en") -> L10nCatalog {
  let dir = TextDirection::from_locale(locale)
  {
    locale,
    fallback_locale: "en",
    direction: dir,
    primary: L10nTable::empty(),
    fallback: L10nTable::empty(),
    english: L10nTable::empty(),
    id_hash: l10n_key_hash(locale),
  }
}

///|
pub impl Eq for L10nCatalog with fn equal(self, other) {
  self.locale == other.locale &&
  self.fallback_locale == other.fallback_locale &&
  self.direction == other.direction &&
  self.id_hash == other.id_hash
}

///|
pub fn L10nCatalog::locale(self : L10nCatalog) -> String {
  self.locale
}

///|
pub fn L10nCatalog::fallback_locale(self : L10nCatalog) -> String {
  self.fallback_locale
}

///|
pub fn L10nCatalog::direction(self : L10nCatalog) -> TextDirection {
  self.direction
}

///|
pub fn L10nCatalog::is_rtl(self : L10nCatalog) -> Bool {
  self.direction.is_rtl()
}

///|
pub fn L10nCatalog::entry_count(self : L10nCatalog) -> Int32 {
  self.primary.count + self.fallback.count + self.english.count
}

///|
/// Lookup a key across the 3-level chain (`primary` -> `fallback` -> `english`),
/// returning `None` if absent from all three layers.
pub fn L10nCatalog::lookup_opt(self : L10nCatalog, key : String) -> String? {
  let h = l10n_key_hash(key)
  self.lookup_hash_opt(h, key)
}

///|
/// Lookup using a precomputed 64-bit key hash with collision-safe key verification.
pub fn L10nCatalog::lookup_hash_opt(
  self : L10nCatalog,
  hash : UInt64,
  key : String,
) -> String? {
  match self.primary.lookup_hash(hash, key) {
    Some(v) => Some(v)
    None =>
      match self.fallback.lookup_hash(hash, key) {
        Some(v) => Some(v)
        None => self.english.lookup_hash(hash, key)
      }
  }
}

///|
/// Lookup using only a precomputed 64-bit hash (for generated package accessors),
/// falling back to `fallback_key` if not found.
pub fn L10nCatalog::t_hash_only(
  self : L10nCatalog,
  hash : UInt64,
  fallback_key~ : String = "",
) -> String {
  match self.primary.lookup_hash_fast(hash) {
    Some(v) => v
    None =>
      match self.fallback.lookup_hash_fast(hash) {
        Some(v) => v
        None =>
          match self.english.lookup_hash_fast(hash) {
            Some(v) => v
            None => fallback_key
          }
      }
  }
}

///|
/// Lookup a localized string across the 3-level fallback chain,
/// falling back to the raw `key` when absent from all tiers.
pub fn L10nCatalog::t(self : L10nCatalog, key : String) -> String {
  self.lookup_opt(key).unwrap_or(key)
}

///|
/// Lookup a localized string using a precomputed 64-bit key hash,
/// falling back to raw `key`.
pub fn L10nCatalog::t_hash(
  self : L10nCatalog,
  hash : UInt64,
  key : String,
) -> String {
  self.lookup_hash_opt(hash, key).unwrap_or(key)
}

///|
fn replace_placeholder(
  template : String,
  name : String,
  value : String,
) -> String {
  let needle = "{" + name + "}"
  if !template.contains(needle) {
    return template
  }
  let parts : Array[String] = []
  for seg in template.split(needle) {
    parts.push(seg.to_owned())
  }
  parts.join(value)
}

///|
/// Lookup and interpolate `{name}` placeholders.
pub fn L10nCatalog::t_fmt(
  self : L10nCatalog,
  key : String,
  args : Array[(String, String)],
) -> String {
  let mut out = self.t(key)
  for pair in args {
    out = replace_placeholder(out, pair.0, pair.1)
  }
  out
}

///|
/// Resolve a pluralized message (`key.zero` / `key.one` / `key.other`) across the
/// 3-level fallback chain, falling back to `.other` -> base `key` -> raw `key`,
/// and interpolating `{count}`.
pub fn L10nCatalog::t_plural(
  self : L10nCatalog,
  key : String,
  count : Int32,
) -> String {
  let cat = resolve_plural_category(self.locale, count)
  let raw = match self.lookup_opt(key + cat.suffix()) {
    Some(v) => v
    None =>
      if cat != Other {
        match self.lookup_opt(key + ".other") {
          Some(v) => v
          None => self.lookup_opt(key).unwrap_or(key)
        }
      } else {
        self.lookup_opt(key).unwrap_or(key)
      }
  }
  replace_placeholder(raw, "count", count.to_string())
}

///|
let app_locale_ref : Ref[L10nCatalog] = { val: L10nCatalog::empty(), }

///|
let app_locale_epoch_ref : Ref[Int32] = { val: 0, }

///|
let app_locale_listeners : Array[(L10nCatalog) -> Unit] = []

///|
let app_locale_sig_ref : Ref[@view.Signal[L10nCatalog]?] = { val: None, }

///|
fn ensure_locale_signal() -> @view.Signal[L10nCatalog] {
  match app_locale_sig_ref.val {
    Some(sig) => sig
    None => {
      let sig = @view.Signal::new(app_locale_ref.val)
      app_locale_sig_ref.val = Some(sig)
      sig
    }
  }
}

///|
pub fn reset_ambient_locale_state() -> Unit {
  app_locale_ref.val = L10nCatalog::empty()
  app_locale_epoch_ref.val = 0
  app_locale_listeners.clear()
  app_locale_sig_ref.val = None
}

///|
/// Return the currently published immutable `L10nCatalog`.
pub fn app_locale() -> L10nCatalog {
  app_locale_ref.val
}

///|
pub fn app_locale_code() -> String {
  app_locale_ref.val.locale
}

///|
pub fn app_locale_direction() -> TextDirection {
  app_locale_ref.val.direction
}

///|
pub fn app_locale_rtl() -> Bool {
  app_locale_ref.val.is_rtl()
}

///|
pub fn app_locale_epoch() -> Int32 {
  app_locale_epoch_ref.val
}

///|
/// Reactive signal tracking the active `L10nCatalog` for zero-restart in-place text updates.
pub fn app_locale_signal() -> @view.Signal[L10nCatalog] {
  ensure_locale_signal()
}

///|
/// Publish a new immutable `L10nCatalog` snapshot, bumping `app_locale_epoch()`
/// so `NativeSession` triggers `FabricHost::apply_locale_pass()` + RTL sync
/// without restarting or losing input focus/state.
pub fn set_app_locale(catalog : L10nCatalog) -> Unit {
  if app_locale_ref.val != catalog {
    app_locale_ref.val = catalog
    app_locale_epoch_ref.val += 1
    match app_locale_sig_ref.val {
      Some(sig) => ignore(sig.set(catalog))
      None => ()
    }
    for cb in app_locale_listeners {
      cb(catalog)
    }
  }
}

///|
pub fn on_app_locale_change(cb : (L10nCatalog) -> Unit) -> Unit {
  app_locale_listeners.push(cb)
}

///|
/// Reactive translation lookup bound to `app_locale_signal()`.
pub fn l10n_t(key : String) -> String {
  ensure_locale_signal().get().t(key)
}

///|
/// Reactive plural translation lookup bound to `app_locale_signal()`.
pub fn l10n_t_plural(key : String, count : Int32) -> String {
  ensure_locale_signal().get().t_plural(key, count)
}

///|
/// Reactive formatted translation lookup bound to `app_locale_signal()`.
pub fn l10n_t_fmt(key : String, args : Array[(String, String)]) -> String {
  ensure_locale_signal().get().t_fmt(key, args)
}
