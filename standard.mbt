///|
/// Standard APIs demo — host capability probes (honest partial).

///|
pub fn standard_demo_page(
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
    "Platform",
    "Standard APIs",
    "Files, process, buffers, crypto",
    [
      gallery_card(
        "Capabilities probe",
        "KV / Secret / Clipboard / FileSandbox via lab probe",
        [embed("lab-caps-probe")],
        id="standard-card-caps",
        full_width=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "Process/spawn, crypto suite, and buffer APIs are only shown where the lab caps probe already exercises host bridges — nothing invented.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="standard-card-gap",
        hug=true,
      ),
    ],
    id="standard-demo-page",
  )
}
