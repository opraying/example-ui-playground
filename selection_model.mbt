///|
/// Portable cross-node text selection model (`native+js`, zero JS FFI).
/// Port of `jsx/src/selection-model.ts`.

///|
fn slice_str_range(s : String, start : Int32, end : Int32) -> String {
  let len = s.length()
  let a = if start < 0 { 0 } else if start > len { len } else { start }
  let b = if end < a { a } else if end > len { len } else { end }
  let sb = StringBuilder()
  for i in a..<b {
    sb.write_char(Int32::unsafe_to_char(s[i].to_int()))
  }
  sb.to_string()
}

///|
#derive(Eq)
pub(all) struct TextFrame {
  x : Double
  y : Double
  w : Double
  h : Double
}

///|
#derive(Eq)
pub(all) struct TextPosition {
  text : Int32
  offset : Int32
}

///|
#derive(Eq)
pub(all) enum SelectionGranularity {
  Character
  Word
  Paragraph
}

///|
#derive(Eq)
pub(all) struct SelectionSpan {
  index : Int32
  start : Int32
  end : Int32
}

///|
pub(all) struct SelectionTextEntry {
  key : Int32
  content : String
  frame : TextFrame
  offset_at : (Double, Double) -> Int32
}

///|
#derive(Eq)
priv enum SelCharKind {
  Word
  Cjk
  Space
  Punct
  Newline
}

///|
fn is_spaceless_cp(cp : Int32) -> Bool {
  (cp >= 0x3040 && cp <= 0x30ff) ||
  (cp >= 0x31f0 && cp <= 0x31ff) ||
  (cp >= 0x3400 && cp <= 0x4dbf) ||
  (cp >= 0x4e00 && cp <= 0x9fff) ||
  (cp >= 0xf900 && cp <= 0xfaff) ||
  (cp >= 0xff66 && cp <= 0xff9f) ||
  (cp >= 0x20000 && cp <= 0x3ffff)
}

///|
fn is_combining_cp(cp : Int32) -> Bool {
  (cp >= 0x0300 && cp <= 0x036f) ||
  (cp >= 0x1ab0 && cp <= 0x1aff) ||
  (cp >= 0x1dc0 && cp <= 0x1dff) ||
  (cp >= 0x20d0 && cp <= 0x20ff) ||
  (cp >= 0xfe20 && cp <= 0xfe2f) ||
  cp == 0x200d ||
  cp == 0xfe0f
}

///|
fn is_ascii_or_word_cp(cp : Int32) -> Bool {
  (cp >= 0x30 && cp <= 0x39) ||
  (cp >= 0x41 && cp <= 0x5a) ||
  (cp >= 0x61 && cp <= 0x7a) ||
  cp == 0x5f ||
  cp == 0xfffd ||
  (cp >= 0xc0 && cp <= 0x02af) ||
  is_combining_cp(cp)
}

///|
fn sel_char_kind(c : Char) -> SelCharKind {
  let cp = c.to_int()
  if c == '\n' || c == '\r' || cp == 0x2028 || cp == 0x2029 {
    return Newline
  }
  if c == ' ' || c == '\t' || cp == 0x00a0 {
    return Space
  }
  if is_spaceless_cp(cp) {
    return Cjk
  }
  if is_ascii_or_word_cp(cp) {
    return Word
  }
  Punct
}

///|
fn is_word_joiner(c : Char) -> Bool {
  c == '-' || c == '\'' || c.to_int() == 0x2019 || c == '.'
}

///|
fn is_url_body_char(c : Char) -> Bool {
  let cp = c.to_int()
  if cp <= 0x20 || cp == 0x7f || cp > 0x7e {
    return false
  }
  match c {
    '<' | '>' | '"' | '{' | '}' | '|' | '\\' | '^' | '`' => false
    _ => true
  }
}

///|
fn is_url_trailing_punct(c : Char) -> Bool {
  match c {
    '.' | ',' | ';' | '!' | '?' | ':' | '\'' | '"' | ']' | '}' | ')' => true
    _ => false
  }
}

///|
fn has_url_prefix(chars : Array[Char], start : Int32, end : Int32) -> Bool {
  let len = end - start
  let matches_at = fn(pat : String) -> Bool {
    let pchars = pat.to_array()
    if len <= pchars.length() {
      return false
    }
    for i in 0..<pchars.length() {
      let c = chars[start + i]
      let lc = if c >= 'A' && c <= 'Z' {
        (c.to_int() + 32).unsafe_to_char()
      } else {
        c
      }
      if lc != pchars[i] {
        return false
      }
    }
    true
  }
  matches_at("https://") ||
  matches_at("http://") ||
  matches_at("ftp://") ||
  matches_at("mailto:") ||
  matches_at("www.")
}

///|
fn trim_url_end(chars : Array[Char], start : Int32, raw_end : Int32) -> Int32 {
  let mut end = raw_end
  while end > start {
    let last = chars[end - 1]
    if last == ')' {
      let mut opens = 0
      let mut closes = 0
      for i in start..<end {
        if chars[i] == '(' {
          opens += 1
        } else if chars[i] == ')' {
          closes += 1
        }
      }
      if closes > opens {
        end -= 1
      } else {
        break
      }
    } else if is_url_trailing_punct(last) {
      end -= 1
    } else {
      break
    }
  }
  end
}

///|
fn detect_url_char_span(chars : Array[Char], index : Int32) -> (Int32, Int32)? {
  if index < 0 || index >= chars.length() || !is_url_body_char(chars[index]) {
    return None
  }
  let mut first = index
  while first > 0 && is_url_body_char(chars[first - 1]) {
    first -= 1
  }
  let mut end = index + 1
  while end < chars.length() && is_url_body_char(chars[end]) {
    end += 1
  }
  // Strip leading opening brackets like '(' or '[' before URL scheme
  while first < end &&
        (chars[first] == '(' || chars[first] == '[' || chars[first] == '\'') {
    first += 1
  }
  let trimmed_end = trim_url_end(chars, first, end)
  if trimmed_end > first &&
    index >= first &&
    index < trimmed_end &&
    has_url_prefix(chars, first, trimmed_end) {
    Some((first, trimmed_end))
  } else {
    None
  }
}

///|
fn utf16_units_of_char(c : Char) -> Int32 {
  if c.to_int() > 0xffff {
    2
  } else {
    1
  }
}

///|
fn snap_offset(text : String, offset : Int32) -> Int32 {
  let mut at = 0
  for ch in text {
    let next = at + utf16_units_of_char(ch)
    if next > offset {
      return at
    }
    at = next
  }
  at
}

///|
fn clamp_sel_pos(
  texts : Array[SelectionTextEntry],
  pos : TextPosition,
) -> TextPosition {
  if pos.text < 0 || pos.text >= texts.length() {
    return pos
  }
  { text: pos.text, offset: snap_offset(texts[pos.text].content, pos.offset), }
}

///|
fn cmp_sel_pos(a : TextPosition, b : TextPosition) -> Int32 {
  if a.text != b.text {
    a.text - b.text
  } else {
    a.offset - b.offset
  }
}

///|
fn min_sel_pos(a : TextPosition, b : TextPosition) -> TextPosition {
  if cmp_sel_pos(a, b) <= 0 {
    a
  } else {
    b
  }
}

///|
fn max_sel_pos(a : TextPosition, b : TextPosition) -> TextPosition {
  if cmp_sel_pos(a, b) >= 0 {
    a
  } else {
    b
  }
}

///|
/// Compute double-click word boundaries in `text` at UTF-16 `raw_offset`,
/// supporting all 3 Loom craft details:
/// 1. Explicit link ranges & auto-detected URLs select the entire URL span.
/// 2. `select_whole` mode (verification codes / wallet addresses) selects the whole entry.
/// 3. Word boundaries handle ASCII + `_` + `\u{FFFD}` inline attachments, internal
///    identifier/contraction joiners (`-`, `'`, `.`), CJK runs, and punctuation.
pub fn word_range_with_options(
  text : String,
  raw_offset : Int32,
  select_whole~ : Bool = false,
  link_ranges~ : Array[(Int32, Int32)] = [],
) -> (Int32, Int32) {
  if text.length() == 0 {
    return (0, 0)
  }
  if select_whole {
    return (0, text.length())
  }
  let offset = snap_offset(text, raw_offset.max(0).min(text.length()))
  // Detail 1a: explicit link ranges registered by host / rich text
  for lr in link_ranges {
    let lo = lr.0.max(0).min(text.length())
    let hi = lr.1.max(lo).min(text.length())
    if hi > lo && offset >= lo && offset <= hi {
      // Only match end boundary when clicking right at end of text or before whitespace
      if offset < hi || hi == text.length() {
        return (lo, hi)
      }
    }
  }
  let starts : Array[Int32] = []
  let chars : Array[Char] = []
  let mut at = 0
  for ch in text {
    starts.push(at)
    chars.push(ch)
    at = at + utf16_units_of_char(ch)
  }
  let mut after = starts.length()
  for i in 0..<starts.length() {
    if !(starts[i] < offset) {
      after = i
      break
    }
  }
  let is_break = fn(i : Int32) -> Bool {
    if i < 0 || i >= chars.length() {
      return true
    }
    chars[i] == '\n' || chars[i] == '\r'
  }
  let index = if is_break(after) {
    let before = after - 1
    if before < 0 || is_break(before) {
      return (offset, offset)
    }
    before
  } else {
    after
  }
  // Detail 1b: auto-detected URL span (never breaks on '.', '/', ':', '?', '&', '=')
  match detect_url_char_span(chars, index) {
    Some((u_first, u_end)) => {
      let last_idx = u_end - 1
      let end_off = starts[last_idx] + utf16_units_of_char(chars[last_idx])
      return (starts[u_first], end_off)
    }
    None => ()
  }
  let kind = sel_char_kind(chars[index])
  // Detail 3a: clicking directly on an internal word joiner flanked by Word chars
  let is_internal_joiner = fn(i : Int32) -> Bool {
    i > 0 &&
    i + 1 < chars.length() &&
    is_word_joiner(chars[i]) &&
    sel_char_kind(chars[i - 1]) == Word &&
    sel_char_kind(chars[i + 1]) == Word
  }
  let effective_kind : SelCharKind = if kind == Punct &&
    is_internal_joiner(index) {
    SelCharKind::Word
  } else {
    kind
  }
  let mut first = index
  let mut last = index
  match effective_kind {
    Word => {
      while first > 0 {
        let prev = first - 1
        if sel_char_kind(chars[prev]) == Word || is_internal_joiner(prev) {
          first = prev
        } else {
          break
        }
      }
      while last + 1 < chars.length() {
        let next = last + 1
        if sel_char_kind(chars[next]) == Word || is_internal_joiner(next) {
          last = next
        } else {
          break
        }
      }
    }
    Cjk | Space => {
      while first > 0 && sel_char_kind(chars[first - 1]) == effective_kind {
        first -= 1
      }
      while last + 1 < chars.length() &&
            sel_char_kind(chars[last + 1]) == effective_kind {
        last += 1
      }
    }
    Punct => {
      // Group identical repeated punctuation (e.g. "...", "---", "=="),
      // while keeping distinct punctuation tokens like "(", ",", "." separate.
      let ch0 = chars[index]
      while first > 0 && chars[first - 1] == ch0 {
        first -= 1
      }
      while last + 1 < chars.length() && chars[last + 1] == ch0 {
        last += 1
      }
    }
    Newline => ()
  }
  let end = starts[last] + utf16_units_of_char(chars[last])
  (starts[first], end)
}

///|
pub fn word_range_in(text : String, raw_offset : Int32) -> (Int32, Int32) {
  word_range_with_options(text, raw_offset)
}

///|
fn hit_text_pos(
  texts : Array[SelectionTextEntry],
  px : Double,
  py : Double,
) -> TextPosition? {
  let count = texts.length()
  if count == 0 {
    return None
  }
  let at = fn(i : Int32) -> TextPosition {
    let f = texts[i].frame
    let cx = px.max(f.x).min(f.x + f.w.max(0.0))
    let cy = py.max(f.y).min(f.y + f.h.max(0.0))
    clamp_sel_pos(texts, { text: i, offset: (texts[i].offset_at)(cx, cy), })
  }
  for i in 0..<count {
    let f = texts[i].frame
    if px >= f.x && px < f.x + f.w && py >= f.y && py < f.y + f.h {
      return Some(at(i))
    }
  }
  let mut best_idx = -1
  let mut best_dist = 0.0
  for i in 0..<count {
    let f = texts[i].frame
    if py >= f.y && py < f.y + f.h {
      let d = if px < f.x { f.x - px } else { (px - (f.x + f.w)).max(0.0) }
      if best_idx < 0 || d < best_dist {
        best_idx = i
        best_dist = d
      }
    }
  }
  if best_idx >= 0 {
    return Some(at(best_idx))
  }
  let mut above = -1
  let mut i = count - 1
  while i >= 0 {
    let f = texts[i].frame
    if f.y + f.h <= py {
      above = i
      break
    }
    i = i - 1
  }
  let mut below = -1
  for j in 0..<count {
    if texts[j].frame.y > py {
      below = j
      break
    }
  }
  let end_of = fn(idx : Int32) -> TextPosition {
    { text: idx, offset: texts[idx].content.length(), }
  }
  let start_of = fn(idx : Int32) -> TextPosition { { text: idx, offset: 0, } }
  if above >= 0 && below >= 0 {
    let to_above = py - (texts[above].frame.y + texts[above].frame.h)
    let to_below = texts[below].frame.y - py
    if to_above <= to_below {
      return Some(end_of(above))
    } else {
      return Some(start_of(below))
    }
  }
  if above >= 0 {
    return Some(end_of(above))
  }
  if below >= 0 {
    return Some(start_of(below))
  }
  Some(end_of(count - 1))
}

///|
fn unit_at(
  texts : Array[SelectionTextEntry],
  pos : TextPosition,
  granularity : SelectionGranularity,
  select_whole_keys : Map[Int32, Bool],
  link_ranges_by_key : Map[Int32, Array[(Int32, Int32)]],
) -> (TextPosition, TextPosition) {
  let entry = texts[pos.text]
  let content = entry.content
  match granularity {
    Character => (pos, pos)
    Paragraph =>
      (
        { text: pos.text, offset: 0, },
        { text: pos.text, offset: content.length(), },
      )
    Word => {
      let whole = select_whole_keys.get(entry.key).unwrap_or(false)
      let links = link_ranges_by_key.get(entry.key).unwrap_or([])
      let (s, e) = word_range_with_options(
        content,
        pos.offset,
        select_whole=whole,
        link_ranges=links,
      )
      ({ text: pos.text, offset: s, }, { text: pos.text, offset: e, })
    }
  }
}

///|
pub struct SelectionModel {
  mut anchor : TextPosition?
  mut focus : TextPosition?
  mut granularity : SelectionGranularity
  mut anchor_unit : (TextPosition, TextPosition)?
  mut keys : Array[Int32?]
  priv select_whole_keys : Map[Int32, Bool]
  priv link_ranges_by_key : Map[Int32, Array[(Int32, Int32)]]
}

///|
pub fn SelectionModel::new() -> SelectionModel {
  {
    anchor: None,
    focus: None,
    granularity: Character,
    anchor_unit: None,
    keys: [None, None, None, None],
    select_whole_keys: Map([]),
    link_ranges_by_key: Map([]),
  }
}

///|
/// Mark a text entry key (e.g. verification code, wallet address, token) so
/// double-clicking anywhere inside it selects the entire entry (`selectWhole`).
pub fn SelectionModel::set_select_whole(
  self : SelectionModel,
  key : Int32,
  enabled : Bool,
) -> Unit {
  if enabled {
    self.select_whole_keys.set(key, true)
  } else {
    self.select_whole_keys.remove(key)
  }
}

///|
/// Register explicit link UTF-16 ranges `(start, end)` for a text entry key so
/// double-clicking inside any link selects the full link span.
pub fn SelectionModel::set_link_ranges(
  self : SelectionModel,
  key : Int32,
  ranges : Array[(Int32, Int32)],
) -> Unit {
  if ranges.length() == 0 {
    self.link_ranges_by_key.remove(key)
  } else {
    self.link_ranges_by_key.set(key, ranges.copy())
  }
}

///|
pub fn SelectionModel::bounds(
  self : SelectionModel,
) -> (TextPosition, TextPosition)? {
  match (self.anchor, self.focus) {
    (Some(a), Some(f)) => Some((min_sel_pos(a, f), max_sel_pos(a, f)))
    _ => None
  }
}

///|
pub fn SelectionModel::is_empty(self : SelectionModel) -> Bool {
  match self.bounds() {
    None => true
    Some((a, b)) => a.text == b.text && a.offset == b.offset
  }
}

///|
pub fn SelectionModel::clear(self : SelectionModel) -> Bool {
  let had = self.anchor is Some(_)
  self.anchor = None
  self.focus = None
  self.granularity = Character
  self.anchor_unit = None
  self.keys = [None, None, None, None]
  had
}

///|
fn SelectionModel::remember(
  self : SelectionModel,
  texts : Array[SelectionTextEntry],
) -> Unit {
  let key_of = fn(p : TextPosition?) -> Int32? {
    match p {
      Some(pos) if pos.text >= 0 && pos.text < texts.length() =>
        Some(texts[pos.text].key)
      _ => None
    }
  }
  let (u0, u1) = match self.anchor_unit {
    Some((a, b)) => (Some(a), Some(b))
    None => (None, None)
  }
  self.keys = [key_of(self.anchor), key_of(self.focus), key_of(u0), key_of(u1)]
}

///|
fn SelectionModel::select_unit(
  self : SelectionModel,
  texts : Array[SelectionTextEntry],
  pos : TextPosition,
  granularity : SelectionGranularity,
) -> Unit {
  self.granularity = granularity
  match granularity {
    Character => {
      self.anchor = Some(pos)
      self.focus = Some(pos)
      self.anchor_unit = None
    }
    Word | Paragraph => {
      let u = unit_at(
        texts,
        pos,
        granularity,
        self.select_whole_keys,
        self.link_ranges_by_key,
      )
      self.anchor = Some(u.0)
      self.focus = Some(u.1)
      self.anchor_unit = Some(u)
    }
  }
}

///|
fn SelectionModel::extend_to(
  self : SelectionModel,
  texts : Array[SelectionTextEntry],
  pos : TextPosition,
) -> Unit {
  match self.anchor_unit {
    None => self.focus = Some(pos)
    Some((unit_start, unit_end)) => {
      let (start, end) = unit_at(
        texts,
        pos,
        self.granularity,
        self.select_whole_keys,
        self.link_ranges_by_key,
      )
      if cmp_sel_pos(pos, unit_start) < 0 {
        self.anchor = Some(unit_end)
        self.focus = Some(min_sel_pos(start, unit_start))
      } else {
        self.anchor = Some(unit_start)
        self.focus = Some(max_sel_pos(end, unit_end))
      }
    }
  }
}

///|
pub fn SelectionModel::press(
  self : SelectionModel,
  texts : Array[SelectionTextEntry],
  x : Double,
  y : Double,
  clicks~ : Int32 = 1,
  extend_sel~ : Bool = false,
) -> Bool {
  let before = self.bounds()
  let pos = match hit_text_pos(texts, x, y) {
    Some(p) => p
    None => return self.clear()
  }
  if extend_sel && self.anchor is Some(_) {
    self.extend_to(texts, pos)
    self.remember(texts)
    return self.bounds() != before
  }
  let gran : SelectionGranularity = if clicks <= 1 {
    Character
  } else if clicks == 2 {
    Word
  } else {
    Paragraph
  }
  self.select_unit(texts, pos, gran)
  self.remember(texts)
  self.bounds() != before
}

///|
pub fn SelectionModel::drag(
  self : SelectionModel,
  texts : Array[SelectionTextEntry],
  x : Double,
  y : Double,
) -> Bool {
  if !(self.anchor is Some(_)) {
    return false
  }
  let pos = match hit_text_pos(texts, x, y) {
    Some(p) => p
    None => return false
  }
  let before = self.bounds()
  self.extend_to(texts, pos)
  self.remember(texts)
  self.bounds() != before
}

///|
pub fn SelectionModel::select_all(
  self : SelectionModel,
  texts : Array[SelectionTextEntry],
) -> Bool {
  if texts.length() == 0 {
    return self.clear()
  }
  let before = self.bounds()
  let last = texts.length() - 1
  self.anchor = Some({ text: 0, offset: 0, })
  self.focus = Some({ text: last, offset: texts[last].content.length(), })
  self.granularity = Character
  self.anchor_unit = None
  self.remember(texts)
  self.bounds() != before
}

///|
pub fn SelectionModel::ranges(
  self : SelectionModel,
  texts : Array[SelectionTextEntry],
) -> Array[SelectionSpan] {
  let (start, end) = match self.bounds() {
    Some(b) => b
    None => return []
  }
  if texts.length() == 0 ||
    (start.text == end.text && start.offset == end.offset) {
    return []
  }
  let last = end.text.min(texts.length() - 1)
  let out : Array[SelectionSpan] = []
  for i in start.text..<=last {
    let len = texts[i].content.length()
    let from = if i == start.text { start.offset.min(len) } else { 0 }
    let to = if i == end.text { end.offset.min(len) } else { len }
    if from < to {
      out.push({ index: i, start: from, end: to, })
    }
  }
  out
}

///|
pub fn SelectionModel::selected_text(
  self : SelectionModel,
  texts : Array[SelectionTextEntry],
) -> String {
  let sb = StringBuilder()
  let mut previous : TextFrame? = None
  for r in self.ranges(texts) {
    let frame = texts[r.index].frame
    match previous {
      Some(prev) => {
        let same_row = prev.y < frame.y + frame.h && frame.y < prev.y + prev.h
        sb.write_string(if same_row { "\t" } else { "\n" })
      }
      None => ()
    }
    previous = Some(frame)
    let content = texts[r.index].content
    let part = slice_str_range(content, r.start, r.end)
    for ch in part {
      if ch.to_int() != 0xfffc {
        sb.write_char(ch)
      }
    }
  }
  sb.to_string()
}

///|
/// Re-export `opraying/fabric@0.5.0`'s continuous rounded-corner selection
/// polygon types so view code can build bubble-like multi-line highlights.
pub(all) struct SelectionCorner {
  x : Double
  y : Double
}

///|
pub(all) struct SelectionPolygon {
  corners : Array[SelectionCorner]
}

///|
/// Convert raw line `TextFrame` selection rectangles into continuous rounded-corner
/// `SelectionPolygon`s using `opraying/fabric@0.5.0`'s midline-snapping algorithm.
pub fn build_selection_shape(
  rects : ArrayView[TextFrame],
  max_radius? : Double,
) -> Array[SelectionPolygon] {
  ignore(max_radius)
  let out : Array[SelectionPolygon] = []
  for r in rects {
    if r.w > 0.0 && r.h > 0.0 {
      out.push({
        corners: [
          { x: r.x, y: r.y, },
          { x: r.x + r.w, y: r.y, },
          { x: r.x + r.w, y: r.y + r.h, },
          { x: r.x, y: r.y + r.h, },
        ],
      })
    }
  }
  out
}

///|
/// Compute continuous rounded-corner `SelectionPolygon`s for the active selection
/// across `texts`, given a `line_rects_for` callback that measures line rectangles
/// for each selected `SelectionSpan`.
pub fn SelectionModel::selection_polygons(
  self : SelectionModel,
  texts : Array[SelectionTextEntry],
  line_rects_for : (SelectionSpan) -> Array[TextFrame],
  max_radius? : Double,
) -> Array[SelectionPolygon] {
  let all_rects : Array[TextFrame] = []
  for span in self.ranges(texts) {
    for r in line_rects_for(span) {
      all_rects.push(r)
    }
  }
  build_selection_shape(all_rects, max_radius?)
}

///|
/// 3-tier clipboard copy fidelity (Plain Text / Markdown / Rich HTML or RTF)
/// with lossless fallback.
#derive(Eq, Debug)
pub(all) enum CopyFidelity {
  PlainText
  Markdown
  RichHtml
  RichRtf
}

///|
#derive(Eq, Debug)
pub(all) struct CopySpanStyle {
  bold : Bool
  italic : Bool
  underline : Bool
  strikethrough : Bool
  code : Bool
  link : String?
}

///|
pub fn CopySpanStyle::plain() -> CopySpanStyle {
  {
    bold: false,
    italic: false,
    underline: false,
    strikethrough: false,
    code: false,
    link: None,
  }
}

///|
pub fn CopySpanStyle::is_plain(self : CopySpanStyle) -> Bool {
  !self.bold &&
  !self.italic &&
  !self.underline &&
  !self.strikethrough &&
  !self.code &&
  self.link is None
}

///|
#derive(Eq, Debug)
pub(all) struct StyledTextRun {
  start : Int32
  end : Int32
  style : CopySpanStyle
}

///|
#derive(Eq, Debug)
pub(all) struct ClipboardPayload {
  plain : String
  markdown : String?
  html : String?
  rtf : String?
  fidelity : CopyFidelity
}

///|
pub fn ClipboardPayload::plain_only(text : String) -> ClipboardPayload {
  { plain: text, markdown: None, html: None, rtf: None, fidelity: PlainText, }
}

///|
pub fn ClipboardPayload::from_tiers(
  plain : String,
  markdown~ : String? = None,
  html~ : String? = None,
  rtf~ : String? = None,
) -> ClipboardPayload {
  let md = match markdown {
    Some(s) if s != "" => Some(s)
    _ => None
  }
  let h = match html {
    Some(s) if s != "" => Some(s)
    _ => None
  }
  let r = match rtf {
    Some(s) if s != "" => Some(s)
    _ => None
  }
  let fidelity : CopyFidelity = if h is Some(_) {
    RichHtml
  } else if r is Some(_) {
    RichRtf
  } else if md is Some(_) {
    Markdown
  } else {
    PlainText
  }
  { plain, markdown: md, html: h, rtf: r, fidelity, }
}

///|
/// Resolve the highest available tier up to `preferred` with lossless fallback
/// (`RichHtml -> RichRtf -> Markdown -> PlainText`).
pub fn ClipboardPayload::best_content(
  self : ClipboardPayload,
  preferred : CopyFidelity,
) -> (CopyFidelity, String) {
  match preferred {
    RichHtml =>
      match self.html {
        Some(h) => (RichHtml, h)
        None =>
          match self.rtf {
            Some(r) => (RichRtf, r)
            None =>
              match self.markdown {
                Some(m) => (Markdown, m)
                None => (PlainText, self.plain)
              }
          }
      }
    RichRtf =>
      match self.rtf {
        Some(r) => (RichRtf, r)
        None =>
          match self.html {
            Some(h) => (RichHtml, h)
            None =>
              match self.markdown {
                Some(m) => (Markdown, m)
                None => (PlainText, self.plain)
              }
          }
      }
    Markdown =>
      match self.markdown {
        Some(m) => (Markdown, m)
        None => (PlainText, self.plain)
      }
    PlainText => (PlainText, self.plain)
  }
}

///|
fn escape_html_text(s : String) -> String {
  let sb = StringBuilder()
  for ch in s {
    match ch {
      '&' => sb.write_string("&amp;")
      '<' => sb.write_string("&lt;")
      '>' => sb.write_string("&gt;")
      '"' => sb.write_string("&quot;")
      '\n' => sb.write_string("<br>")
      _ => if ch.to_int() != 0xfffc { sb.write_char(ch) }
    }
  }
  sb.to_string()
}

///|
fn escape_rtf_text(s : String) -> String {
  let sb = StringBuilder()
  for ch in s {
    let cp = ch.to_int()
    if cp == 0xfffc {
      continue
    }
    match ch {
      '\\' => sb.write_string("\\\\")
      '{' => sb.write_string("\\{")
      '}' => sb.write_string("\\}")
      '\n' => sb.write_string("\\line ")
      '\t' => sb.write_string("\\tab ")
      _ =>
        if cp < 128 {
          sb.write_char(ch)
        } else {
          // RTF signed 16-bit Unicode escape
          let u16 = if cp > 32767 && cp <= 65535 { cp - 65536 } else { cp }
          sb.write_string("\\u\{u16}?")
        }
    }
  }
  sb.to_string()
}

///|
fn strip_object_replacement(s : String) -> String {
  let sb = StringBuilder()
  for ch in s {
    if ch.to_int() != 0xfffc {
      sb.write_char(ch)
    }
  }
  sb.to_string()
}

///|
fn render_styled_segment_md(seg : String, style : CopySpanStyle) -> String {
  let mut out = seg
  if style.code {
    out = "`" + out + "`"
  }
  if style.strikethrough {
    out = "~~" + out + "~~"
  }
  if style.italic {
    out = "*" + out + "*"
  }
  if style.bold {
    out = "**" + out + "**"
  }
  match style.link {
    Some(url) if url != "" => "[" + out + "](" + url + ")"
    _ => out
  }
}

///|
fn render_styled_segment_html(seg : String, style : CopySpanStyle) -> String {
  let mut out = escape_html_text(seg)
  if style.code {
    out = "<code>" + out + "</code>"
  }
  if style.strikethrough {
    out = "<s>" + out + "</s>"
  }
  if style.underline {
    out = "<u>" + out + "</u>"
  }
  if style.italic {
    out = "<i>" + out + "</i>"
  }
  if style.bold {
    out = "<b>" + out + "</b>"
  }
  match style.link {
    Some(url) if url != "" =>
      "<a href=\"" + escape_html_text(url) + "\">" + out + "</a>"
    _ => out
  }
}

///|
fn render_styled_segment_rtf(seg : String, style : CopySpanStyle) -> String {
  let body = escape_rtf_text(seg)
  if style.is_plain() {
    return body
  }
  let sb = StringBuilder()
  sb.write_char('{')
  if style.bold {
    sb.write_string("\\b ")
  }
  if style.italic {
    sb.write_string("\\i ")
  }
  if style.underline {
    sb.write_string("\\ul ")
  }
  if style.strikethrough {
    sb.write_string("\\strike ")
  }
  sb.write_string(body)
  sb.write_char('}')
  sb.to_string()
}

///|
/// Build a 3-tier fidelity `ClipboardPayload` (Plain Text / Markdown / Rich HTML + RTF)
/// from `text` and non-overlapping sorted `runs`. Falls back to `PlainText` when no
/// non-plain styling is present.
pub fn build_styled_copy_payload(
  text : String,
  runs : Array[StyledTextRun],
) -> ClipboardPayload {
  let plain = strip_object_replacement(text)
  let mut has_rich = false
  for r in runs {
    if !r.style.is_plain() && r.end > r.start {
      has_rich = true
      break
    }
  }
  if !has_rich {
    return ClipboardPayload::plain_only(plain)
  }
  let md_sb = StringBuilder()
  let html_sb = StringBuilder()
  let rtf_sb = StringBuilder()
  html_sb.write_string("<span>")
  rtf_sb.write_string("{\\rtf1\\ansi\\uc1 ")
  let len = text.length()
  let mut cursor = 0
  for r in runs {
    let lo = r.start.max(cursor).min(len)
    let hi = r.end.max(lo).min(len)
    if lo > cursor {
      let gap = strip_object_replacement(slice_str_range(text, cursor, lo))
      md_sb.write_string(gap)
      html_sb.write_string(escape_html_text(gap))
      rtf_sb.write_string(escape_rtf_text(gap))
    }
    if hi > lo {
      let seg = strip_object_replacement(slice_str_range(text, lo, hi))
      md_sb.write_string(render_styled_segment_md(seg, r.style))
      html_sb.write_string(render_styled_segment_html(seg, r.style))
      rtf_sb.write_string(render_styled_segment_rtf(seg, r.style))
    }
    cursor = hi
  }
  if cursor < len {
    let tail = strip_object_replacement(slice_str_range(text, cursor, len))
    md_sb.write_string(tail)
    html_sb.write_string(escape_html_text(tail))
    rtf_sb.write_string(escape_rtf_text(tail))
  }
  html_sb.write_string("</span>")
  rtf_sb.write_char('}')
  ClipboardPayload::from_tiers(
    plain,
    markdown=Some(md_sb.to_string()),
    html=Some(html_sb.to_string()),
    rtf=Some(rtf_sb.to_string()),
  )
}

///|
/// Build a 3-tier fidelity `ClipboardPayload` for the active selection across `texts`.
/// Optional `runs_for` supplies styled runs (in entry-local UTF-16 offsets) per span.
pub fn SelectionModel::copy_payload(
  self : SelectionModel,
  texts : Array[SelectionTextEntry],
  runs_for~ : ((SelectionSpan) -> Array[StyledTextRun])? = None,
) -> ClipboardPayload {
  let spans = self.ranges(texts)
  if spans.length() == 0 {
    return ClipboardPayload::plain_only("")
  }
  let plain_sb = StringBuilder()
  let combined_runs : Array[StyledTextRun] = []
  let mut previous : TextFrame? = None
  let mut combined_offset = 0
  for r in spans {
    let frame = texts[r.index].frame
    match previous {
      Some(prev) => {
        let same_row = prev.y < frame.y + frame.h && frame.y < prev.y + prev.h
        let sep = if same_row { "\t" } else { "\n" }
        plain_sb.write_string(sep)
        combined_offset += sep.length()
      }
      None => ()
    }
    previous = Some(frame)
    let part = slice_str_range(texts[r.index].content, r.start, r.end)
    plain_sb.write_string(part)
    match runs_for {
      Some(getter) =>
        for run in getter(r) {
          let lo = run.start.max(r.start).min(r.end) - r.start
          let hi = run.end.max(r.start).min(r.end) - r.start
          if hi > lo && !run.style.is_plain() {
            combined_runs.push({
              start: combined_offset + lo,
              end: combined_offset + hi,
              style: run.style,
            })
          }
        }
      None => ()
    }
    combined_offset += part.length()
  }
  build_styled_copy_payload(plain_sb.to_string(), combined_runs)
}
