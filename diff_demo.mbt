///|
/// DiffView demo.

///|
pub fn diff_view_demo_page(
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
    "DiffView",
    "Unified diff view",
    [
      gallery_card(
        "Unified diff",
        "Added / removed lines",
        [embed("diff-view")],
        id="diff-view-card",
        wide=true,
      ),
    ],
    id="diff-view-demo-page",
  )
}
