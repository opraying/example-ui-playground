///|
/// Toggle demo — formatting toggles, segmented switcher, sizes.

///|
pub fn toggle_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
    let formatting = gallery_card(
      "Text formatting",
      "Marks any number at once; the alignment exactly one",
      [
        match find_entry("toggle-group") {
          Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
          None =>
            @view.label("toggle-group missing", class="text-[12] text-muted")
        },
      ],
      id="toggle-card-formatting",
      hug=true,
    )
    let views = gallery_card(
      "View switcher",
      "The thumb springs to the one shown",
      [
        match find_entry("segmented") {
          Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
          None =>
            @components.segmented_control(
              ctx,
              [("day", "Day"), ("week", "Week"), ("month", "Month")],
              model.sig_segmented,
              on_change=fn(v) { dispatch(LogEvent("Toggle segmented: " + v)) },
              id="toggle-demo-segmented",
            )
        },
      ],
      id="toggle-card-views",
      hug=true,
    )
    let sizes = gallery_card(
      "Sizes and looks",
      "Bare until pressed, or on a field's edge",
      [
        @view.hstack(class="flex-wrap items-center gap-2", [
          @components.button(
            ctx,
            "Sm",
            variant="outline",
            size="sm",
            on_press=fn(_) { dispatch(LogEvent("Toggle size Sm")) },
            testid="toggle-size-sm",
          ),
          @components.button(
            ctx,
            "Md",
            variant="outline",
            size="md",
            on_press=fn(_) { dispatch(LogEvent("Toggle size Md")) },
            testid="toggle-size-md",
          ),
          @components.button(
            ctx,
            "Lg",
            variant="outline",
            size="lg",
            on_press=fn(_) { dispatch(LogEvent("Toggle size Lg")) },
            testid="toggle-size-lg",
          ),
        ]),
      ],
      id="toggle-card-sizes",
      hug=true,
    )
    let companion = gallery_card(
      "Switch companion",
      "Boolean switch lives under Inputs · Switch",
      [
        @components.button(
          ctx,
          "Open Switch page",
          variant="secondary",
          size="sm",
          on_press=fn(_) { dispatch(SelectDemo("switch")) },
          testid="toggle-open-switch",
        ),
      ],
      id="toggle-card-switch",
      hug=true,
    )
    gallery_demo_page(
      "Elements",
      "Toggle",
      "Toolbar toggles and segmented control",
      [formatting, views, sizes, companion],
      id="toggle-demo-page",
    )
  })
}
