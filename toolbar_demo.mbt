///|
/// Toolbar demo.

///|
pub fn toolbar_demo_page(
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
    "Toolbar",
    "Kit toolbar, title bar and toolbar header",
    [
      gallery_card(
        "Kit Toolbar",
        "Leading / title / trailing slots; bottom placement as a status bar",
        [embed("kit-toolbar")],
        id="toolbar-card-kit",
        wide=true,
      ),
      gallery_card(
        "Toolbar header",
        "Action strip",
        [embed("toolbar")],
        id="toolbar-card-bar",
        hug=true,
      ),
      gallery_card(
        "Title bar",
        "Window title chrome",
        [embed("title-bar")],
        id="toolbar-card-title",
        wide=true,
      ),
    ],
    id="toolbar-demo-page",
  )
}
