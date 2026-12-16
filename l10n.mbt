///|
/// Package-scoped localization catalogs for `example-ui-playground` (EN / 中文 / AR RTL).
/// Demonstrates immutable `L10nCatalog` snapshots + zero-restart `LocalePass`.

///|
fn playground_en_entries() -> Array[(String, String)] {
  [
    ("playground.title", "UI Playground"),
    ("playground.search_placeholder", "Search {count} kit specimens..."),
    ("playground.matches.zero", "0 matches"),
    ("playground.matches.one", "{count} match"),
    ("playground.matches.other", "{count} matches"),
    ("playground.theme.light", "Light"),
    ("playground.theme.dark", "Dark"),
    ("playground.empty", "No components match."),
    ("playground.ready_compact", "Ready · {count} specimens · native+js"),
    (
      "playground.ready_full", "Ready · 0 extern js · {count} Phase 8 Pro+Core specimens · native+js MoonBit",
    ),
    ("playground.locale_switched", "Locale: {locale} ({dir})"),
    ("playground.hud.on", "HUD On"),
    ("playground.hud.off", "HUD"),
    ("playground.settings", "Settings"),
  ]
}

///|
fn playground_zh_entries() -> Array[(String, String)] {
  [
    ("playground.title", "UI 演练场"),
    ("playground.search_placeholder", "搜索 {count} 个组件示例..."),
    ("playground.matches.zero", "0 个匹配"),
    ("playground.matches.other", "{count} 个匹配"),
    ("playground.theme.light", "浅色"),
    ("playground.theme.dark", "深色"),
    ("playground.empty", "没有匹配的组件。"),
    ("playground.ready_compact", "就绪 · {count} 个示例 · native+js"),
    (
      "playground.ready_full", "就绪 · 0 extern js · {count} 个 Phase 8 组件示例 · native+js MoonBit",
    ),
    ("playground.locale_switched", "语言: {locale} ({dir})"),
    ("playground.hud.on", "HUD 开"),
    ("playground.hud.off", "HUD"),
    ("playground.settings", "设置"),
  ]
}

///|
fn playground_ar_entries() -> Array[(String, String)] {
  [
    ("playground.title", "ساحة واجهة المستخدم"),
    ("playground.search_placeholder", "ابحث في {count} عنصرًا..."),
    ("playground.matches.zero", "لا توجد نتائج"),
    ("playground.matches.one", "نتيجة واحدة"),
    ("playground.matches.other", "{count} نتائج"),
    ("playground.theme.light", "فاتح"),
    ("playground.theme.dark", "داكن"),
    ("playground.empty", "لا توجد مكونات مطابقة."),
    (
      "playground.ready_compact", "جاهز · {count} عنصرًا · native+js",
    ),
    (
      "playground.ready_full", "جاهز · 0 extern js · {count} عنصرًا · native+js MoonBit",
    ),
    ("playground.locale_switched", "اللغة: {locale} ({dir})"),
    ("playground.hud.on", "HUD يعمل"),
    ("playground.hud.off", "HUD"),
    ("playground.settings", "الإعدادات"),
  ]
}

///|
pub fn playground_locale_catalog(code : String) -> L10nCatalog {
  let en = playground_en_entries()
  match code.trim().to_owned().to_lower() {
    "zh" | "zh-cn" =>
      L10nCatalog::new(
        "zh-CN",
        playground_zh_entries(),
        fallback_locale="en",
        english=en,
        direction=Some(Ltr),
      )
    "ar" | "ar-sa" =>
      L10nCatalog::new(
        "ar",
        playground_ar_entries(),
        fallback_locale="en",
        english=en,
        direction=Some(Rtl),
      )
    _ =>
      L10nCatalog::new(
        "en",
        en,
        fallback_locale="en",
        english=en,
        direction=Some(Ltr),
      )
  }
}

///|
/// Build a catalog for `code`, optionally forcing text direction (`ltr` / `rtl` / `auto`).
pub fn playground_locale_catalog_dir(
  code : String,
  dir : String,
) -> L10nCatalog {
  let forced : TextDirection? = match dir.trim().to_owned().to_lower() {
    "rtl" => Some(TextDirection::Rtl)
    "ltr" => Some(TextDirection::Ltr)
    _ => None
  }
  let en = playground_en_entries()
  match code.trim().to_owned().to_lower() {
    "zh" | "zh-cn" =>
      L10nCatalog::new(
        "zh-CN",
        playground_zh_entries(),
        fallback_locale="en",
        english=en,
        direction=match forced {
          Some(d) => Some(d)
          None => Some(TextDirection::Ltr)
        },
      )
    "ar" | "ar-sa" =>
      L10nCatalog::new(
        "ar",
        playground_ar_entries(),
        fallback_locale="en",
        english=en,
        direction=match forced {
          Some(d) => Some(d)
          None => Some(TextDirection::Rtl)
        },
      )
    _ =>
      L10nCatalog::new(
        "en",
        en,
        fallback_locale="en",
        english=en,
        direction=match forced {
          Some(d) => Some(d)
          None => Some(TextDirection::Ltr)
        },
      )
  }
}
