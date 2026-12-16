///|
/// Button demo — kinds/sizes as cards wrapping live kit buttons.

///|
pub fn button_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
    let kinds = gallery_card(
      "Kinds",
      "One main action; the others quieter",
      [
        @view.hstack(class="flex-wrap items-center gap-2", [
          @components.button(
            ctx,
            "Save",
            variant="primary",
            size="md",
            on_press=fn(_) { dispatch(LogEvent("Button: Save")) },
            testid="demo-btn-save",
          ),
          @components.button(
            ctx,
            "Continue",
            variant="secondary",
            size="md",
            on_press=fn(_) { dispatch(LogEvent("Button: Continue")) },
            testid="demo-btn-secondary",
          ),
          @components.button(
            ctx,
            "Outline",
            variant="outline",
            size="md",
            on_press=fn(_) { dispatch(LogEvent("Button: Outline")) },
            testid="demo-btn-outline",
          ),
          @components.button(
            ctx,
            "Ghost",
            variant="ghost",
            size="md",
            on_press=fn(_) { dispatch(LogEvent("Button: Ghost")) },
            testid="demo-btn-ghost",
          ),
          @components.button(
            ctx,
            "Delete",
            variant="destructive",
            size="md",
            on_press=fn(_) { dispatch(LogEvent("Button: Delete")) },
            testid="demo-btn-destructive",
          ),
        ]),
      ],
      id="button-card-kinds",
      wide=true,
    )
    let sizes = gallery_card(
      "Sizes",
      "Small, medium, and large",
      [
        @view.hstack(class="flex-wrap items-center gap-2", [
          @components.button(
            ctx,
            "Small",
            variant="primary",
            size="sm",
            testid="demo-btn-sm",
          ),
          @components.button(
            ctx,
            "Medium",
            variant="primary",
            size="md",
            testid="demo-btn-md",
          ),
          @components.button(
            ctx,
            "Large",
            variant="primary",
            size="lg",
            testid="demo-btn-lg",
          ),
        ]),
      ],
      id="button-card-sizes",
      hug=true,
    )
    let icons = gallery_card(
      "Icon buttons",
      "Compact icon triggers with accessible labels",
      [
        match find_entry("icon-button") {
          Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
          None =>
            @view.label("icon-button missing", class="text-[12] text-muted")
        },
      ],
      id="button-card-icons",
      hug=true,
    )
    let copy = gallery_card(
      "Copy",
      "Writes to the clipboard then updates status",
      [
        match find_entry("copy-button") {
          Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
          None =>
            @view.label("copy-button missing", class="text-[12] text-muted")
        },
      ],
      id="button-card-copy",
      hug=true,
    )
    let glass = gallery_card(
      "Liquid Glass",
      "Native NSGlassEffectView — role groups, honest empty on other hosts",
      [
        match find_entry("macos-glass") {
          Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
          None =>
            @view.label("macos-glass missing", class="text-[12] text-muted")
        },
      ],
      id="button-card-glass",
      wide=true,
    )
    let matrix = gallery_card(
      "Button Matrix",
      "Verification arena: six interaction states, native vs styled, reentrancy guard",
      [
        @view.vstack(class="w-full gap-3", [
          @view.label(
            "Open the arena to exercise Default / Hover / Active / Focus / Disabled / Loading and confirm disabled/loading never fire.",
            class="text-[12] text-muted leading-snug",
          ),
          @components.button(
            ctx,
            "Open Button Matrix",
            variant="secondary",
            size="md",
            on_press=fn(_) { dispatch(SelectDemo("button-matrix")) },
            testid="button-card-matrix-open",
            class="self-start",
          ),
        ]),
      ],
      id="button-card-matrix",
      hug=true,
    )
    gallery_demo_page(
      "Elements",
      "Button",
      "Kinds and sizes, icon and split buttons, progress, copying, hold to confirm",
      [kinds, sizes, glass, icons, copy, matrix],
      id="button-demo-page",
    )
  })
}
