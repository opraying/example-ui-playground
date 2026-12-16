///|
/// Avatar demo.

///|
pub fn avatar_demo_page(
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
    "Avatar",
    "Avatar and avatar group",
    [
      gallery_card(
        "Avatar",
        "Single portrait",
        [embed("avatar")],
        id="avatar-card-single",
        hug=true,
      ),
      gallery_card(
        "Avatar group",
        "Stacked faces",
        [embed("avatar-group")],
        id="avatar-card-group",
        hug=true,
      ),
    ],
    id="avatar-demo-page",
  )
}
