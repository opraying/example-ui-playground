///|
/// Gestures demo — one DemoHead, then arena cards (no title stack).

///|
pub fn gestures_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = pal
  let arena = match find_deep_page("motion-gestures") {
    Some(page) => deep_page_view(page, model, pal, dispatch)
    None =>
      @view.label("motion-gestures arena missing", class="text-[12] text-muted")
  }
  gallery_demo_page(
    "Motion",
    "Gestures",
    "Drag, press, spring rebound",
    [
      gallery_body_block([arena], id="gestures-demo-page-body"),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "Pan/pinch/rotation recognizers stay host-side; this page shows our native gesture physics arena.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="gestures-demo-page-gap-note",
        hug=true,
      ),
    ],
    id="gestures-demo-page",
  )
}
