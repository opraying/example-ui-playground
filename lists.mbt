///|
/// List demo — virtual lists, grid, reorder; folds Lists & Scale extra.

///|
pub fn list_demo_page(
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
  // Direct engine arena (no deep_page chrome); full-width card so the 1k list is not crushed.
  let scale_body = verify_lists_scale_view(dispatch, projected_only=true)
  let grid_reorder = @view.vstack(class="w-full min-w-0 gap-4", [
    gallery_card(
      "Lazy grid",
      "Responsive lazy grid columns",
      [embed("lazy-grid")],
      id="list-card-grid",
      full_width=true,
    ),
    gallery_card(
      "Reorder",
      "Reorderable list rows",
      [
        @view.vstack(
          class="w-auto max-w-[36rem] min-w-0 overflow-visible self-start",
          [embed("reorder")],
        ),
      ],
      id="list-card-reorder",
      wide=true,
    ),
  ])
  let scale = gallery_card(
    "Lists & Scale",
    "Our extra: 1,000-row ProjectedList + selection proof",
    [@view.vstack(class="w-full overflow-hidden", [scale_body])],
    id="list-card-scale",
    full_width=true,
  )
  // Custom page: Scale above the fold; DemoHead matches gallery_demo_page rhythm.
  @view.scroll(testid="list-demo-page", class="w-full h-full px-8 pt-7 pb-14", [
    @view.vstack(class="w-full gap-7", [
      @view.vstack(class="w-full gap-1.5", [
        @view.label(
          "Elements  /  List",
          class="text-[11] font-medium text-muted tracking-wide uppercase",
          testid="demo-breadcrumb",
        ),
        @view.label(
          "List",
          class="text-2xl font-semibold tracking-tight text-label",
          testid="demo-title",
        ),
        @view.label(
          "Columns, sticky sections, a chat, horizontal lists",
          class="text-[13] text-muted leading-snug max-w-[42rem]",
          testid="demo-detail",
        ),
      ]),
      // Scale first so the ProjectedList fits in the window (not below the fold).
      @view.vstack(class="w-full min-w-0 gap-6", [grid_reorder, scale]),
    ]),
  ])
}
