///|
/// Plot demo — bar / line-area / pie kit charts.

///|
pub fn plot_demo_page(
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
    "Plot",
    "Bar, line, area, pie charts",
    [
      // Line/area first: fixed-size charts sit side-by-side in a wide card
      // (not a sparse full-bleed well). Bar stays full_width below — its
      // specimen uses w-full slots and actually fills the row.
      gallery_card(
        "Line / area",
        "Continuous series side by side",
        [embed("line-area")],
        id="plot-card-line",
        wide=true,
      ),
      gallery_card(
        "Pie",
        "Share of whole",
        [embed("pie-chart")],
        id="plot-card-pie",
        wide=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "Interactive brush/zoom and live streaming series are not wired — kit chart specimens only.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="plot-card-gap",
        hug=true,
      ),
      gallery_card(
        "Bar chart",
        "Discrete series bars",
        [embed("bars")],
        id="plot-card-bars",
        full_width=true,
      ),
    ],
    id="plot-demo-page",
  )
}
