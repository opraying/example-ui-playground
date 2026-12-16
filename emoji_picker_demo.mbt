///|
/// EmojiPicker demo.
/// Source slot: EmojiPickerDemo.tsx

///|
pub fn emoji_picker_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  fn embed(id : String) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
    match find_entry(id) {
      Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
      None => @view.label(id + " missing", class="text-[12] text-muted")
    }
  }
  gallery_demo_page(
    "Elements",
    "EmojiPicker",
    "Emoji search and groups",
    [
      gallery_card(
        "Emoji picker",
        "Searchable glyph grid",
        [embed("emoji-picker")],
        id="emoji-picker-card",
        wide=true,
      ),
    ],
    id="emoji-picker-demo-page",
  )
}
