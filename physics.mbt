///|
/// Physics demo — one DemoHead, then arena cards (no title stack).

///|
pub fn physics_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = pal
  let arena = match find_deep_page("motion-presence") {
    Some(page) => deep_page_view(page, model, pal, dispatch)
    None =>
      @view.label("motion-presence arena missing", class="text-[12] text-muted")
  }
  gallery_demo_page(
    "Motion",
    "Physics",
    "Presence and FLIP layout motion",
    [
      gallery_body_block([arena], id="physics-demo-page-body"),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "Presence/FLIP arena only — no full physics playground chrome or freehand trajectory editor.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="physics-demo-page-gap-note",
        hug=true,
      ),
    ],
    id="physics-demo-page",
  )
}
