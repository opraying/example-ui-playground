///|
/// Navigation demos — Tabs and SplitView kit embeds.

///|
pub fn tabs_demo_page(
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
    "Tabs",
    "Section switcher tabs",
    [
      gallery_card(
        "Tabs",
        "Section switcher",
        [embed("tabs")],
        id="tabs-card",
        hug=true,
      ),
    ],
    id="tabs-demo-page",
  )
}

///|
pub fn split_view_demo_page(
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
    "SplitView",
    "Split view and sidebar shell",
    [
      gallery_card(
        "Split view",
        "Resizable panes",
        [embed("split-view")],
        id="split-card-split",
        wide=true,
      ),
      gallery_card(
        "Sidebar shell",
        "Nav rail shell",
        [embed("sidebar-shell")],
        id="split-card-sidebar",
        wide=true,
      ),
    ],
    id="split-demo-page",
  )
}
