///|
/// Scroll demo — native Scroll only (no simulated overscroll / rubber-band).

///|
fn scroll_tone_block(
  label : String,
  tone_cls : String,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @view.vstack(
    class="w-full h-[72] rounded-xl border border-line px-4 justify-center " +
      tone_cls,
    [@view.label(label, class="text-sm font-semibold text-label")],
  )
}

///|
pub fn scroll_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = model
  let _ = pal
  let _ = dispatch
  let vertical = gallery_card(
    "Vertical scroll",
    "Native Scroll viewport — finger/trackpad only",
    [
      @view.scroll(
        testid="scroll-demo-vertical",
        class="w-full h-[220] rounded-xl border border-line bg-canvas",
        [
          @view.vstack(class="w-full p-3 gap-2", [
            scroll_tone_block("accent", "bg-elevated"),
            scroll_tone_block("info", "bg-surface"),
            scroll_tone_block("warn", "bg-elevated"),
            scroll_tone_block("up", "bg-surface"),
            scroll_tone_block("danger", "bg-elevated"),
            scroll_tone_block("muted", "bg-surface"),
            scroll_tone_block("end", "bg-elevated"),
          ]),
        ],
      ),
    ],
    id="scroll-card-vertical",
    wide=true,
  )
  let horizontal = gallery_card(
    "Horizontal scroll",
    "Native horizontal Scroll — no fake paging/snap yet",
    [
      @view.scroll(
        testid="scroll-demo-horizontal",
        class="w-full h-[120] rounded-xl border border-line bg-canvas",
        horizontal=true,
        [
          @view.hstack(class="h-full p-3 gap-3 items-stretch", [
            @view.vstack(
              class="w-[160] h-full rounded-lg border border-line bg-elevated p-3 justify-center shrink-0",
              [@view.label("Card 1", class="text-sm font-semibold text-label")],
            ),
            @view.vstack(
              class="w-[160] h-full rounded-lg border border-line bg-elevated p-3 justify-center shrink-0",
              [@view.label("Card 2", class="text-sm font-semibold text-label")],
            ),
            @view.vstack(
              class="w-[160] h-full rounded-lg border border-line bg-elevated p-3 justify-center shrink-0",
              [@view.label("Card 3", class="text-sm font-semibold text-label")],
            ),
            @view.vstack(
              class="w-[160] h-full rounded-lg border border-line bg-elevated p-3 justify-center shrink-0",
              [@view.label("Card 4", class="text-sm font-semibold text-label")],
            ),
            @view.vstack(
              class="w-[160] h-full rounded-lg border border-line bg-elevated p-3 justify-center shrink-0",
              [@view.label("Card 5", class="text-sm font-semibold text-label")],
            ),
          ]),
        ],
      ),
    ],
    id="scroll-card-horizontal",
    wide=true,
  )
  let honesty = gallery_card(
    "Events and behavior",
    "What we will not fake",
    [
      @view.vstack(class="gap-1.5 max-w-[36rem]", [
        @view.paragraph(
          "Paging, snap, pinch-zoom, and prepend-preserve are host Scroll features.",
          class="text-[12] text-muted leading-snug",
        ),
        @view.paragraph(
          "This page only mounts real native Scroll. No rubber-band / overscroll simulation.",
          class="text-[12] text-muted leading-snug",
        ),
      ]),
    ],
    id="scroll-card-honesty",
    hug=true,
  )
  gallery_demo_page(
    "Elements",
    "Scroll",
    "Native scrolling only — no simulated overscroll",
    [vertical, horizontal, honesty],
    id="scroll-demo-page",
  )
}
