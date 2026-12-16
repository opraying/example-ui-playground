///|
/// Dock gallery page — real `@components.dock_area` over `@state.DockAreaState`.
/// Holt kit, not workspace chrome.

///|
fn dock_leaf_card(
  title : String,
  body : String,
  pal : @theme.SemanticPalette,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @view.vstack(
    class="w-full h-full p-3 gap-1 bg-[\{@components.hex6(pal.surface)}]",
    [
      @view.label(title, class="text-sm font-semibold text-label"),
      @view.label(body, class="text-[12] text-muted leading-snug"),
    ],
  )
}

///|
pub fn dock_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
    let _ = dispatch
    let toggles = @view.hstack(class="flex-wrap items-center gap-2", [
      @components.button(
        ctx,
        "Toggle left",
        size="sm",
        variant="secondary",
        on_press=fn(_) {
          ignore(
            model.sig_dock.update(fn(st) {
              st.toggle_dock(@state.DockPlacement::parse("left"))
            }),
          )
        },
        testid="dock-toggle-left",
      ),
      @components.button(
        ctx,
        "Toggle right",
        size="sm",
        variant="secondary",
        on_press=fn(_) {
          ignore(
            model.sig_dock.update(fn(st) {
              st.toggle_dock(@state.DockPlacement::parse("right"))
            }),
          )
        },
        testid="dock-toggle-right",
      ),
      @components.button(
        ctx,
        "Toggle bottom",
        size="sm",
        variant="secondary",
        on_press=fn(_) {
          ignore(
            model.sig_dock.update(fn(st) {
              st.toggle_dock(@state.DockPlacement::parse("bottom"))
            }),
          )
        },
        testid="dock-toggle-bottom",
      ),
    ])
    let area = @components.dock_area(
      model.sig_dock,
      render_panel=fn(id) {
        match id {
          "Files" => dock_leaf_card("Files", "Project tree leaf", pal)
          "Inspector" => dock_leaf_card("Inspector", "Properties panel", pal)
          "Console" => dock_leaf_card("Console", "Build / log output", pal)
          "Outline" => dock_leaf_card("Outline", "Secondary edge leaf", pal)
          "Terminal" => dock_leaf_card("Terminal", "Bottom dock leaf", pal)
          _ => dock_leaf_card(id, "Dock panel", pal)
        }
      },
      palette=Some(pal),
      id="dock-area",
    )
    gallery_demo_page(
      "Elements",
      "Dock",
      "Multi-region dock workspace",
      [
        gallery_card(
          "Dock area",
          "Center tabs + edge docks from `@state.DockAreaState`",
          [
            toggles,
            @view.vstack(
              height=320.0,
              class="w-full rounded-lg border border-line overflow-hidden",
              [area],
            ),
          ],
          id="dock-card-area",
          wide=true,
        ),
        gallery_card(
          "Honest gap",
          "What we are not faking",
          [
            @view.paragraph(
              "Kit `dock_area` layout only — no floating tear-off windows, drag-to-dock gestures, or workspace persistence chrome.",
              class="text-[12] text-muted leading-snug max-w-[28rem]",
            ),
          ],
          id="dock-card-gap",
          hug=true,
        ),
      ],
      id="dock-demo-page",
    )
  })
}
