///|
/// NumberInput demo — stepped clamp control.

///|
pub fn number_input_demo_page(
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
    "NumberInput",
    "Stepped number with clamp",
    [
      gallery_card(
        "Number input",
        "− / value / + with min/max clamp",
        [embed("number-input")],
        id="number-input-card",
        hug=true,
      ),
      gallery_card(
        "Stepper companion",
        "Kit stepper control",
        [embed("stepper")],
        id="number-input-stepper-card",
        hug=true,
      ),
    ],
    id="number-input-demo-page",
  )
}
