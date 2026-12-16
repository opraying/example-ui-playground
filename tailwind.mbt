///|
/// Tailwind demo — one DemoHead, then arena cards (no title stack).

///|
pub fn tailwind_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = pal
  let arena = match find_deep_page("tailwind-theme") {
    Some(page) => deep_page_view(page, model, pal, dispatch)
    None =>
      @view.label("tailwind-theme arena missing", class="text-[12] text-muted")
  }
  gallery_demo_page(
    "Styling",
    "Tailwind",
    "class variants, theme, breakpoints",
    [
      gallery_body_block([arena], id="tailwind-demo-page-body"),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "Theme / breakpoint arena only — not a full Tailwind CDN runtime or JIT compiler in the gallery shell.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="tailwind-demo-page-gap-note",
        hug=true,
      ),
    ],
    id="tailwind-demo-page",
  )
}
