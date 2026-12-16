///|
/// Tooltip demo.

///|
pub fn tooltip_demo_page(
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
    "Tooltip",
    "Hover and focus tips",
    [
      gallery_card(
        "Tooltip",
        "Hover and focus tip",
        [embed("tooltip")],
        id="tooltip-card",
        hug=true,
      ),
    ],
    id="tooltip-demo-page",
  )
}
