///|
/// Command demo.

///|
pub fn command_demo_page(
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
    "Command",
    "Command palette",
    [
      gallery_card(
        "Command palette",
        "Searchable actions",
        [embed("command-palette")],
        id="command-card-palette",
        wide=true,
      ),
    ],
    id="command-demo-page",
  )
}
