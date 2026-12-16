///|
/// Accordion demo.

///|
pub fn accordion_demo_page(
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
    "Accordion",
    "One-open and multi-open sections",
    [
      gallery_card(
        "Accordion",
        "Expandable sections",
        [embed("accordion")],
        id="accordion-card",
        hug=true,
      ),
    ],
    id="accordion-demo-page",
  )
}
