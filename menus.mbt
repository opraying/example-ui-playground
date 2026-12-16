///|
/// Menu demo — popup, context menu, and menubar cards.

///|
pub fn menu_demo_page(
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
    "Menu",
    "Popup menus, context menus, and a compact menubar",
    [
      gallery_card(
        "Menu",
        "Popup menu with shortcuts and submenu",
        [embed("menu")],
        id="menu-card",
        hug=true,
      ),
      gallery_card(
        "Context menu",
        "Target that opens a context menu",
        [embed("context-menu")],
        id="ctx-card",
        hug=true,
      ),
      gallery_card(
        "Menubar",
        "Top-level File · Edit · View strip",
        [embed("menubar")],
        id="menubar-card",
        hug=true,
      ),
    ],
    id="menu-demo-page",
  )
}
