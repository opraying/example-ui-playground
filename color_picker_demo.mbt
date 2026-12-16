///|
/// ColorPicker demo.

///|
pub fn color_picker_demo_page(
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
    "ColorPicker",
    "Swatches and OKLCH/HSV",
    [
      gallery_card(
        "Color picker",
        "Swatches and the live value from the kit widget",
        [embed("color-picker")],
        id="color-picker-card",
        hug=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "Full OKLCH/HSV wheels and eyedropper are only as deep as the kit color_picker widget — no invented host color APIs.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="color-picker-card-gap",
        hug=true,
      ),
    ],
    id="color-picker-demo-page",
  )
}
