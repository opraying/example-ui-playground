///|
/// Carousel demo.

///|
pub fn carousel_demo_page(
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
    "Carousel",
    "Paged cards and banners",
    [
      gallery_card(
        "Carousel",
        "Paged slides",
        [embed("carousel")],
        id="carousel-card",
        wide=true,
      ),
    ],
    id="carousel-demo-page",
  )
}
