///|
/// RichEditor demo — viewport specimen (host chrome still partial).

///|
pub fn gallery_slot_RichEditor_note() -> String {
  "Documents — rich_editor_viewport"
}

///|
pub fn rich_editor_demo_page(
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
    "RichEditor",
    "Rich editor viewport",
    [
      gallery_card(
        "Viewport",
        "Fixed viewport rich editor",
        [embed("rich-editor-viewport")],
        id="rich-editor-card-viewport",
        wide=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "No window chrome, tabs, or full rich-editor workspace — kit rich_editor_viewport specimen only.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="rich-editor-card-gap",
        hug=true,
      ),
    ],
    id="rich-editor-demo-page",
  )
}
