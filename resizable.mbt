///|
/// Resizable gallery page — real `aspect_ratio_box` + drag-capable `split_view`.
/// Holt kit, not a full resize chrome.

///|
pub fn resizable_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = dispatch
  let ratios = @components.with_kit_ctx(content_key=playground_msg_key, fn(
    ctx,
  ) {
    @view.hstack(class="items-end gap-3 flex-wrap", [
      @components.aspect_ratio_box(
        ctx,
        aspect=@components.AspectRatio::Ratio16x9,
        width=200.0,
        children=[
          @view.label("16:9", class="text-[12] font-mono font-bold text-accent"),
        ],
        id="resizable-ar-16x9",
        content_key=playground_msg_key,
      ),
      @components.aspect_ratio_box(
        ctx,
        aspect=@components.AspectRatio::Ratio4x3,
        width=140.0,
        children=[
          @view.label("4:3", class="text-[12] font-mono font-bold text-label"),
        ],
        id="resizable-ar-4x3",
        content_key=playground_msg_key,
      ),
      @components.aspect_ratio_box(
        ctx,
        aspect=@components.AspectRatio::Ratio1x1,
        width=96.0,
        children=[
          @view.label("1:1", class="text-[12] font-mono font-bold text-muted"),
        ],
        id="resizable-ar-1x1",
        content_key=playground_msg_key,
      ),
    ])
  })
  let split = @components.split_view(
    fn() {
      @view.vstack(class="w-full h-full p-3 gap-1 justify-center", [
        @view.label("Primary", class="text-sm font-semibold text-label"),
        @view.dyn_label(fn() { "\{model.sig_split_px.get().to_int()} px" })
        |> @view.with_class("text-[12] font-mono text-muted"),
      ])
    },
    fn() {
      @view.vstack(class="w-full h-full p-3 gap-1 justify-center", [
        @view.label("Secondary", class="text-sm font-semibold text-label"),
        @view.label(
          "Drag the divider, or click it to nudge",
          class="text-[12] text-muted",
        ),
      ])
    },
    size_px=Some(model.sig_split_px),
    min_size=140.0,
    max_size=420.0,
    total_extent=560.0,
    palette=Some(pal),
    id="resizable-split",
  )
  gallery_demo_page(
    "Elements",
    "Resizable",
    "Aspect ratio and split resize",
    [
      gallery_card(
        "Aspect ratio",
        "Fixed width-to-height boxes from the kit",
        [ratios],
        id="resizable-card-aspect",
        hug=true,
      ),
      gallery_card(
        "Split resize",
        "Pointer-drag divider (`@components.split_view`)",
        [
          @view.vstack(
            height=220.0,
            class="w-full rounded-lg border border-line overflow-hidden",
            [split],
          ),
        ],
        id="resizable-card-split",
        wide=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "No freeform multi-handle resize chrome beyond kit `aspect_ratio_box` and `split_view`. Dock workspace is a separate slot.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="resizable-card-gap",
        hug=true,
      ),
    ],
    id="resizable-demo-page",
  )
}
