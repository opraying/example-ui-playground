///|
/// Canvas demo — drawing ops + RGBA media probe.

///|
pub fn canvas_demo_page(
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
    "Canvas",
    "2D paths and RGBA drawing",
    [
      gallery_card(
        "Drawing canvas",
        "Path, fill, stroke ops via HDB1 DrawBatchBuilder",
        [embed("drawing-canvas")],
        id="canvas-card-drawing",
        hug=true,
      ),
      gallery_card(
        "RGBA / SVG probe",
        "Raw pixel canvas and data-URI icon",
        [embed("lab-media-probe")],
        id="canvas-card-rgba",
        hug=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "Freehand ink, pressure, and multi-layer canvas tools are not wired — these are kit drawing + media probes only.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="canvas-card-gap",
        hug=true,
      ),
    ],
    id="canvas-demo-page",
  )
}
