///|
/// Collapsing header gallery — scroll-linked shrink via kit `collapsing_header`.
/// Holt kit, not large-title chrome.

///|
pub fn collapsing_header_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = (model, pal)
  @components.reactive_scoped(
    fn() {
      let scroll_y = @components.owned_signal(0.0)
      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        let header = @components.collapsing_header(
          ctx,
          "Analytical Engine",
          scroll_y,
          subtitle="Scroll the list — header height tracks scroll offset",
          expanded_height=100.0,
          collapsed_height=48.0,
          collapse_range=96.0,
          trailing=[
            @components.button(
              ctx,
              "Action",
              size="sm",
              variant="ghost",
              on_press=fn(_) { dispatch(LogEvent("CollapsingHeader: action")) },
              testid="collapsing-header-action",
            ),
          ],
          id="collapsing-header-demo",
          content_key=playground_msg_key,
        )
        let rows : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
        for i in 0..<14 {
          let n = i + 1
          rows.push(
            @view.vstack(
              class="w-full p-3 rounded-lg border border-line bg-surface gap-0.5",
              [
                @view.label(
                  "Note \{n}",
                  class="text-sm font-semibold text-label",
                ),
                @view.label(
                  "Scroll content row — drives the header above.",
                  class="text-[12] text-muted",
                ),
              ],
            ),
          )
        }
        let scroller = ui_builder(
            @view.NativeKind::Scroll.tag(),
            "collapsing-header-scroll",
            "w-full rounded-b-lg bg-canvas",
          )
          .prop_num("height", 280.0)
          .on_ex("scroll", fn(ev) {
            let parts = ev.value().split(",").collect()
            if parts.length() == 2 {
              if @view.parse_double_wire(parts[1]) is Some(y) {
                ignore(scroll_y.set(y.max(0.0)))
              }
            }
            None
          })
          .children([@view.vstack(class="w-full p-3 gap-2", rows)])

        gallery_demo_page(
          "Motion",
          "Collapsing header",
          "Scroll-linked shrink header",
          [
            gallery_card(
              "Scroll-linked shrink",
              "Kit `collapsing_header` + `@view.scroll` `on_scroll` → height",
              [
                @view.vstack(
                  class="w-full rounded-lg border border-line overflow-hidden",
                  [header, scroller],
                ),
              ],
              id="collapsing-header-card",
              wide=true,
            ),
            gallery_card(
              "Honest gap",
              "What we are not faking",
              [
                @view.paragraph(
                  "Height interpolates from real scroll offset (`on_scroll`). Not a sticky-only `above_natives` bar, and not large-title chrome with blur/mask.",
                  class="text-[12] text-muted leading-snug max-w-[28rem]",
                ),
              ],
              id="collapsing-header-gap",
              hug=true,
            ),
          ],
          id="collapsing-header-demo-page",
        )
      })
    },
    key="collapsing-header-demo",
  )
}
