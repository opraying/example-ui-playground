///|
/// OtpInput demo.

///|
pub fn otp_input_demo_page(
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
    "OtpInput",
    "Digit code field",
    [
      gallery_card(
        "OTP input",
        "Digit cells with complete callback",
        [embed("otp-input")],
        id="otp-input-card",
        hug=true,
      ),
    ],
    id="otp-input-demo-page",
  )
}
