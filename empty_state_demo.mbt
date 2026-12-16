///|
/// Empty state kit demo.

///|
pub fn empty_state_demo_page(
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
    "EmptyState",
    "Placeholder when a collection is empty",
    [
      gallery_card(
        "Empty state",
        "Icon, copy, and primary action",
        [embed("empty-state")],
        id="empty-state-card",
        hug=true,
      ),
    ],
    id="empty-state-demo-page",
  )
}
