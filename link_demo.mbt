///|
/// Link demo — inline, route, external link specimens.

///|
pub fn link_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
    let paragraph = gallery_card(
      "In a paragraph",
      "Each link an inline box of the text, on its baseline",
      [
        @view.hstack(class="flex-wrap items-center gap-0", [
          @view.label("Read the", class="text-sm text-label"),
          @components.link_view(
            ctx,
            "Inline Guide",
            href="#guide",
            kind="inline",
            class="px-0.5 ml-1",
            on_press=fn() { dispatch(LogEvent("Link: Inline Guide")) },
            testid="link-demo-inline",
          ),
          @view.label(", then open", class="text-sm text-label"),
          @components.link_view(
            ctx,
            "Settings",
            href="/settings",
            kind="route",
            class="px-0.5 ml-1",
            on_press=fn() { dispatch(LogEvent("Link: Settings")) },
            testid="link-demo-settings-inline",
          ),
          @view.label(".", class="text-sm text-label"),
        ]),
      ],
      id="link-card-paragraph",
      hug=true,
    )
    let navigation = gallery_card(
      "Navigation",
      "openWith=app: the app routes; current marks the page shown",
      [
        @view.vstack(class="gap-2 items-start", [
          @components.link_view(
            ctx,
            "Settings Route",
            href="/settings",
            kind="route",
            on_press=fn() { dispatch(LogEvent("Link: Settings Route")) },
            testid="link-demo-route",
          ),
          @components.link_view(
            ctx,
            "Text demo",
            href="#text",
            kind="route",
            on_press=fn() { dispatch(SelectDemo("text")) },
            testid="link-demo-goto-text",
          ),
        ]),
      ],
      id="link-card-nav",
      hug=true,
    )
    let external = gallery_card(
      "Outside the app",
      "openWith=system: the embedding app, then the browser",
      [
        @components.link_view(
          ctx,
          "holt.dev",
          href="https://holt.dev",
          kind="external",
          on_press=fn() { dispatch(LogEvent("Link: external holt.dev")) },
          testid="link-demo-external",
        ),
      ],
      id="link-card-external",
      hug=true,
    )
    let kit = gallery_card(
      "Kit specimen",
      "Existing link-view specimen",
      [
        match find_entry("link-view") {
          Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
          None => @view.label("link-view missing", class="text-[12] text-muted")
        },
      ],
      id="link-card-kit",
      hug=true,
    )
    gallery_demo_page(
      "Elements",
      "Link",
      "Inline, route, external links",
      [paragraph, navigation, external, kit],
      id="link-demo-page",
    )
  })
}
