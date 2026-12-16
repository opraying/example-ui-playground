///|
/// Patterns gallery page — press feedback and layout recipes from real kit pieces.
/// Gallery slot: Patterns. Holt composition, not a full pattern-catalog chrome.

///|
pub fn patterns_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = model
  @components.reactive_scoped(
    fn() {
      let sig_pressed = @components.owned_signal(false)
      let press = ui_pressable(
          id="patterns-press-target",
          class="min-w-[220] h-[38] items-center justify-center rounded-(--radius-control) bg-surface border border-accent px-4 transition-transform ease-spring-snappy",
          on_click=Some(fn() {
            let next = !sig_pressed.peek()
            ignore(sig_pressed.set(next))
            dispatch(LogEvent("Patterns: press=\{next}"))
          }),
          children=[
            @view.dyn_label(fn() {
              if sig_pressed.get() {
                "Pressed (0.95x)"
              } else {
                "Idle (1.00x) · Press"
              }
            })
            |> @view.with_class("text-[12] font-bold text-label"),
          ],
        )
        |> @view.bind_class(fn() {
          if sig_pressed.get() {
            "min-w-[220] h-[38] items-center justify-center rounded-(--radius-control) bg-accent/15 border border-accent px-4 scale-95 transition-transform ease-spring-snappy"
          } else {
            "min-w-[220] h-[38] items-center justify-center rounded-(--radius-control) bg-surface border border-accent px-4 scale-100 transition-transform ease-spring-snappy"
          }
        })

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        let layout_recipe = @view.vstack(class="w-full gap-3", [
          @view.hstack(class="w-full items-center justify-between gap-2", [
            @view.vstack(class="gap-0.5 min-w-0", [
              @view.label(
                "Inbox recipe",
                class="text-sm font-semibold text-label",
              ),
              @view.label(
                "Title + muted detail + primary action",
                class="text-[12] text-muted",
              ),
            ]),
            @components.button(
              ctx,
              "Compose",
              size="sm",
              variant="primary",
              on_press=fn(_) { dispatch(LogEvent("Patterns: compose")) },
              testid="patterns-compose",
            ),
          ]),
          @view.hstack(class="w-full gap-2 flex-wrap", [
            @view.vstack(
              class="flex-1 min-w-[140] p-3 rounded-lg border border-line bg-elevated gap-1",
              [
                @view.label("Open", class="text-[12] text-muted"),
                @view.label("12", class="text-lg font-semibold text-label"),
              ],
            ),
            @view.vstack(
              class="flex-1 min-w-[140] p-3 rounded-lg border border-line bg-elevated gap-1",
              [
                @view.label("Done", class="text-[12] text-muted"),
                @view.label("4", class="text-lg font-semibold text-label"),
              ],
            ),
          ]),
          @components.empty_state(
            "Nothing selected",
            description="Pick a row or compose a note.",
            action_label="New note",
            on_action=Some(fn() { dispatch(LogEvent("Patterns: empty action")) }),
            palette=Some(pal),
            id="patterns-empty",
          ),
        ])

        gallery_demo_page(
          "Styling",
          "Patterns",
          "Press feedback and layout recipes",
          [
            gallery_card(
              "Press feedback",
              "Spring scale on press (`ease-spring-snappy`)",
              [press],
              id="patterns-card-press",
              hug=true,
            ),
            gallery_card(
              "Layout recipe",
              "Header + metrics + empty state from kit pieces",
              [layout_recipe],
              id="patterns-card-layout",
              wide=true,
            ),
            gallery_card(
              "Honest gap",
              "What we are not faking",
              [
                @view.paragraph(
                  "Composed from existing kit/motion primitives — not a full pattern catalog or design-token browser.",
                  class="text-[12] text-muted leading-snug max-w-[28rem]",
                ),
              ],
              id="patterns-card-gap",
              hug=true,
            ),
          ],
          id="patterns-demo-page",
        )
      })
    },
    key="patterns-demo",
  )
}
