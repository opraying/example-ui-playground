///|
/// Pagination demo.

///|
pub fn pagination_demo_page(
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
    "Pagination",
    "Paged navigation",
    [
      gallery_card(
        "Pagination",
        "Page controls",
        [embed("pagination")],
        id="pagination-card",
        hug=true,
      ),
    ],
    id="pagination-demo-page",
  )
}
