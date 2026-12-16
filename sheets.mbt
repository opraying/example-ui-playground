///|
/// Sheet demo — side sheet, modal, and alert.

///|
pub fn sheet_demo_page(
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
    "Sheet",
    "Side sheets, modal dialogs, and alerts",
    [
      gallery_card(
        "Sheet",
        "Left, right, or bottom sheet",
        [embed("sheet-panel")],
        id="sheet-card",
        wide=true,
      ),
      gallery_card(
        "Modal",
        "Centered modal dialog",
        [embed("modal")],
        id="modal-card",
        hug=true,
      ),
      gallery_card(
        "Alert",
        "Destructive confirmation",
        [embed("alert-dialog")],
        id="alert-card",
        hug=true,
      ),
    ],
    id="sheet-demo-page",
  )
}
