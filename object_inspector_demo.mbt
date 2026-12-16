///|
/// Object inspector kit demo.

///|
pub fn object_inspector_demo_page(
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
    "ObjectInspector",
    "Expandable JSON / object tree",
    [
      gallery_card(
        "Object inspector",
        "Path copy and expand/collapse",
        [embed("object-inspector")],
        id="object-inspector-card",
        wide=true,
      ),
    ],
    id="object-inspector-demo-page",
  )
}
