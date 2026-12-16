///|
/// Input demo.
/// Live validation, passwords, search, and related field specimens.

///|
pub fn input_demo_page(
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
    "Input",
    "Live validation, passwords, search, input groups, the keyboard over the content",
    [
      gallery_card(
        "Field",
        "Validated form text input",
        [embed("field")],
        id="input-card-field",
        hug=true,
      ),
      gallery_card(
        "Text area",
        "Multi-line notes with max length",
        [embed("text-area")],
        id="input-card-textarea",
        hug=true,
      ),
      gallery_card(
        "Search",
        "Instant search field",
        [embed("search")],
        id="input-card-search",
        hug=true,
      ),
      gallery_card(
        "Secure field",
        "Password with show/hide",
        [embed("secure-field")],
        id="input-card-secure",
        hug=true,
      ),
      gallery_card(
        "Number input",
        "Stepped number with clamp",
        [embed("number-input")],
        id="input-card-number",
        hug=true,
      ),
      gallery_card(
        "OTP",
        "Digit verification code",
        [embed("otp-input")],
        id="input-card-otp",
        hug=true,
      ),
    ],
    id="input-demo-page",
  )
}
