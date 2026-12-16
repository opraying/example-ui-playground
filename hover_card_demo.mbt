///|
/// HoverCard demo.

///|
pub fn hover_card_demo_page(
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
    "HoverCard",
    "Hover preview card",
    [
      gallery_card(
        "Hover card",
        "Preview on hover",
        [embed("hover-card")],
        id="hover-card-card",
        hug=true,
      ),
    ],
    id="hover-card-demo-page",
  )
}
