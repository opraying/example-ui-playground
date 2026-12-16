///|
/// Toast demo.

///|
pub fn toast_demo_page(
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
    "Toast",
    "Toast banners",
    [
      gallery_card(
        "Toast",
        "Transient banner",
        [embed("toast")],
        id="toast-card",
        hug=true,
      ),
    ],
    id="toast-demo-page",
  )
}
