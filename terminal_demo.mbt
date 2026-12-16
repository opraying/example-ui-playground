///|
/// Terminal demo — terminal_view specimen.

///|
pub fn gallery_slot_Terminal_note() -> String {
  "Documents — terminal_view"
}

///|
pub fn terminal_demo_page(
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
    "Terminal",
    "Terminal view",
    [
      gallery_card(
        "Terminal",
        "Scrollable PTY-style transcript",
        [embed("terminal-view")],
        id="terminal-card",
        wide=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "Gallery specimen only — no live shell session, resize chrome, or host PTY wiring on this page.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="terminal-card-gap",
        hug=true,
      ),
    ],
    id="terminal-demo-page",
  )
}
