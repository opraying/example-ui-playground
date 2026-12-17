///|
/// Accordion demo.

///|
pub fn accordion_demo_page(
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
  @components.reactive_scoped(
    fn() {
      let sec_one = @components.owned_signal(true)
      let sec_two = @components.owned_signal(false)
      gallery_demo_page(
        "Elements",
        "Accordion",
        "One-open and multi-open sections",
        [
          gallery_card(
            "Accordion",
            "Expandable sections",
            [
              @view.vstack(class="w-full gap-2", [
                @components.accordion_item(
                  "Reactive Graph Architecture",
                  sec_one,
                  fn() {
                    @view.paragraph(
                      "Signals track fine-grained readers and flush only affected layout/style slots.",
                      class="text-[12] text-muted leading-snug",
                    )
                  },
                  id="accordion-sec-1",
                ),
                embed("accordion"),
                @components.accordion_item(
                  "Multi-Target Host Bridge",
                  sec_two,
                  fn() {
                    @view.paragraph(
                      "Identical declarative DSL compiles natively to AppKit, UIKit, Android, GTK, WinUI3, and DOM.",
                      class="text-[12] text-muted leading-snug",
                    )
                  },
                  id="accordion-sec-3",
                ),
              ]),
            ],
            id="accordion-card",
            wide=true,
          ),
        ],
        id="accordion-demo-page",
      )
    },
    key="accordion-demo-scoped",
  )
}
