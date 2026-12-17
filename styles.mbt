///|
/// Styles demo — DemoHead + primitives card + arena.

///|
pub fn styles_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = pal
  let arena = match find_deep_page("styles-craft") {
    Some(page) => deep_page_view(page, model, pal, dispatch)
    None =>
      @view.label("styles-craft arena missing", class="text-[12] text-muted")
  }
  let primitives = gallery_card(
    "Style primitives",
    "CSS gradient fill, numeric letter-spacing, and negative-offset outline over border",
    [
      @view.vstack(class="w-full gap-3", [
        // 1. Gradient / backgroundImage fill
        @view.hstack(class="w-full flex-wrap items-center gap-3", [
          @view.vstack(
            testid="style-spec-grad-css",
            class="px-3.5 py-2.5 rounded-lg border border-line bg-[linear-gradient(180deg,#ffffff_0%,#dfe5f2_100%)] dark:bg-[linear-gradient(180deg,#2d3340_0%,#1c2029_100%)]",
            [
              @view.label(
                "CSS linear-gradient(180deg, ...)",
                class="text-[12] font-semibold text-label",
              ),
              @view.label(
                "bg-[linear-gradient(...)]",
                class="text-[11px] font-mono text-muted",
              ),
            ],
          ),
          @view.vstack(
            testid="style-spec-grad-theme",
            class="px-3.5 py-2.5 rounded-lg border border-line bg-surface bg-linear-to-r from-surface via-accent/25 to-elevated",
            [
              @view.label(
                "Theme-aware gradient stops",
                class="text-[12] font-semibold text-label",
              ),
              @view.label(
                "bg-linear-to-r from-surface via-accent/20 to-elevated",
                class="text-[11px] font-mono text-muted",
              ),
            ],
          ),
        ]),
        // 2. Numeric letter-spacing
        @view.vstack(
          testid="style-spec-tracking",
          class="w-full gap-1.5 p-3.5 rounded-(--radius-control) bg-field border border-input",
          [
            @view.label(
              "tracking-[-0.2px] · Tight numeric letter-spacing (-0.2px)",
              class="text-sm text-label tracking-[-0.2px]",
            ),
            @view.label(
              "tracking-[0px] · Default baseline letter-spacing (0px)",
              class="text-sm text-label tracking-[0px]",
            ),
            @view.label(
              "tracking-[1.5px] · Wide numeric letter-spacing (+1.5px)",
              class="text-sm text-label tracking-[1.5px]",
            ),
            @view.label(
              "tracking-[-0.02em] · Relative em tracking (-0.02em)",
              class="text-sm text-label tracking-[-0.02em]",
            ),
          ],
        ),
        // 3. Field outline overlapping border (`outline-2 -outline-offset-1`)
        @view.hstack(class="w-full flex-wrap items-center gap-3", [
          @view.hstack(
            testid="style-spec-border-only",
            class="px-3 py-2 rounded-md bg-field border border-line items-center",
            [
              @view.label(
                "border border-line (idle)",
                class="text-[12] text-muted",
              ),
            ],
          ),
          @view.hstack(
            testid="style-spec-outline-over-border",
            class="px-3 py-2 rounded-md bg-field border border-line outline-2 -outline-offset-1 outline-accent items-center",
            [
              @view.label(
                "border + outline-2 -outline-offset-1 outline-accent",
                class="text-[12] font-medium text-label",
              ),
            ],
          ),
        ]),
        // 4. CSS typography inheritance & ownership (`text-lg` parent + classless child vs `text-sm` child)
        @view.vstack(
          testid="style-spec-inherit-container",
          class="w-full gap-1 p-3 rounded-lg bg-canvas border border-line text-lg text-label",
          [
            @view.label(
              "Inherited from text-lg text-label container (no class -> 18pt)",
            ),
            @view.label(
              "Explicit text-sm child under text-lg container (keeps 14pt, inherits label color)",
              class="text-sm",
            ),
            @view.hstack(class="w-full", [
              @view.label(
                "Inherited through layout wrapper (no text class -> 18pt)",
              ),
            ]),
          ],
        ),
      ]),
    ],
    id="styles-card-primitives",
    full_width=true,
  )
  gallery_demo_page(
    "Styling",
    "Styles",
    "Corners, borders, shadows, glass",
    [
      gallery_card(
        "Inheritance probe",
        "Parent column has text-base text-label; compare bare vs explicit child (sibling investigation owns inheritance)",
        [
          @view.vstack(
            testid="style-inherit-probe",
            class="w-full gap-2 text-base text-label",
            [
              @view.label(
                "Bare child — should match parent size/color if CSS inheritance works",
              ),
              @view.label(
                "Explicit child — text-base text-label repeated on the node",
                class="text-base text-label",
              ),
              @view.label(
                "Caption only — measurements on an earlier inheritance pass showed bare ≈ explicit; leave deeper inheritance checks to the sibling investigation.",
                class="text-[12] text-muted leading-snug",
              ),
            ],
          ),
        ],
        id="styles-card-inherit-probe",
        full_width=true,
      ),
      primitives,
      gallery_body_block([arena], id="styles-demo-page-body"),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.label(
            "Progressive blur / clipPath / maskImage need host filter APIs — not simulated here.",
            class="text-[12] text-muted",
          ),
        ],
        id="styles-demo-page-gap-note",
        hug=true,
      ),
    ],
    id="styles-demo-page",
  )
}
