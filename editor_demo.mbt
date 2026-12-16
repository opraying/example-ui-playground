///|
/// Editor demo — rich text specimen (viewport chrome still partial).

///|
pub fn gallery_slot_Editor_note() -> String {
  "Documents — rich text / rich editor"
}

///|
pub fn editor_demo_page(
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
    "Editor",
    "Rich text view + editor",
    [
      gallery_card(
        "Rich text",
        "View and edit the same attributed string",
        [embed("rich-text")],
        id="editor-card-rich-text",
        wide=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "No full document chrome, collaboration, or a full editor shell — kit rich_text_view / rich_editor_view only.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="editor-card-gap",
        hug=true,
      ),
    ],
    id="editor-demo-page",
  )
}
