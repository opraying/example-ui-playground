///|
/// NavStack gallery — push/pop via kit `nav_stack` + `@router.Router`.
/// Holt chrome, not UINavigationController.

///|
pub fn nav_stack_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = model
  let shell = @components.reactive_scoped(
    fn() {
      let router = @router.Router::new(
        @router.RouteEntry::new(
          "home",
          "home",
          chrome=@router.PageChrome::new(
            "Library",
            subtitle="Root of the stack",
          ),
        ),
      )
      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        @components.nav_stack(
          router,
          render_page=fn(entry) {
            match entry.route {
              "detail" =>
                @view.vstack(class="w-full gap-2", [
                  @view.label(
                    "Detail page",
                    class="text-sm font-semibold text-label",
                  ),
                  @view.label(
                    "Pushed route — Back pops to Library.",
                    class="text-[12] text-muted leading-snug",
                  ),
                  @components.button(
                    ctx,
                    "Push note",
                    size="sm",
                    variant="primary",
                    on_press=fn(_) {
                      router.push(
                        @router.RouteEntry::new(
                          "note",
                          "note",
                          chrome=@router.PageChrome::new(
                            "Note",
                            subtitle="Top of stack",
                          ),
                        ),
                      )
                      dispatch(LogEvent("NavStack: push note"))
                    },
                    testid="nav-stack-push-note",
                  ),
                ])
              "note" =>
                @view.vstack(class="w-full gap-2", [
                  @view.label(
                    "Note page",
                    class="text-sm font-semibold text-label",
                  ),
                  @view.label(
                    "Third frame — pop twice to return home.",
                    class="text-[12] text-muted leading-snug",
                  ),
                  @components.button(
                    ctx,
                    "Pop to root",
                    size="sm",
                    variant="secondary",
                    on_press=fn(_) {
                      router.pop_to_root()
                      dispatch(LogEvent("NavStack: pop_to_root"))
                    },
                    testid="nav-stack-pop-root",
                  ),
                ])
              _ =>
                @view.vstack(class="w-full gap-2", [
                  @view.label(
                    "Library",
                    class="text-sm font-semibold text-label",
                  ),
                  @view.label(
                    "Root route — Push opens a detail on the stack.",
                    class="text-[12] text-muted leading-snug",
                  ),
                  @components.button(
                    ctx,
                    "Push detail",
                    size="sm",
                    variant="primary",
                    on_press=fn(_) {
                      router.push(
                        @router.RouteEntry::new(
                          "detail",
                          "detail",
                          chrome=@router.PageChrome::new(
                            "Detail",
                            subtitle="Pushed page",
                          ),
                        ),
                      )
                      dispatch(LogEvent("NavStack: push detail"))
                    },
                    testid="nav-stack-push-detail",
                  ),
                ])
            }
          },
          palette=Some(pal),
          id="nav-stack-demo",
        )
      })
    },
    key="nav-stack-demo",
  )

  gallery_demo_page(
    "Elements",
    "NavStack",
    "Push/pop stack (kit; not UINavigationController)",
    [
      gallery_card(
        "Stack navigator",
        "nav_stack + @router.Router push / pop / pop_to_root",
        [@view.vstack(height=320.0, [shell])],
        id="nav-stack-card",
        wide=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "No iOS UINavigationController large-title chrome or swipe-back host — Holt header + `@router.Router`. `interactive_pop_progress` drives translate/opacity (same channel as stack_view); gallery does not demo a gesture.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="nav-stack-gap-note",
        hug=true,
      ),
    ],
    id="nav-stack-demo-page",
  )
}
