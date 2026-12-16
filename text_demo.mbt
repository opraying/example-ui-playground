///|
/// Text demo — card grid of live text specimens.

///|
pub fn text_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let fonts = gallery_card(
    "Fonts and weights",
    "Platform text engine — regular, medium, bold, mono",
    [
      @view.vstack(class="gap-2", [
        @view.label(
          "The quick brown fox jumps over the lazy dog.",
          class="text-base text-label",
        ),
        @view.label(
          "Medium weight for section titles",
          class="text-base font-medium text-label",
        ),
        @view.label(
          "Bold for emphasis and headings",
          class="text-base font-bold text-label",
        ),
        @view.label(
          "Monospace for code-like fragments",
          class="text-sm font-mono text-muted",
        ),
      ]),
    ],
    id="text-card-fonts",
    hug=true,
  )
  let trunc = gallery_card(
    "Truncation",
    "Single-line ellipsis in a fixed width",
    [
      @view.label(
        "Native text, typeset once on the engine thread with the platform's text engine and drawn without layout work on every frame.",
        class="text-sm text-label truncate w-[260]",
      ),
    ],
    id="text-card-truncate",
    hug=true,
  )
  let tones = gallery_card(
    "Semantic tones",
    "Label, muted, danger callouts",
    [
      @view.vstack(class="gap-1.5", [
        @view.label("Primary label", class="text-sm font-bold text-label"),
        @view.label(
          "Muted supporting copy for captions and hints.",
          class="text-sm text-muted",
        ),
        @view.label(
          "Danger callout for irreversible actions.",
          class="text-sm text-danger",
        ),
      ]),
    ],
    id="text-card-tones",
    hug=true,
  )
  let kbd = gallery_card(
    "Keyboard caps",
    "Shortcut glyphs beside prose",
    [
      @view.hstack(class="items-center gap-2", [
        @view.label("Save", class="text-sm text-label"),
        @view.hstack(
          class="min-w-[28] h-[28] px-1.5 items-center justify-center rounded-(--radius-control) bg-elevated border border-line",
          [@view.label("⌘", class="text-[12] font-mono text-label")],
        ),
        @view.hstack(
          class="min-w-[28] h-[28] px-1.5 items-center justify-center rounded-(--radius-control) bg-elevated border border-line",
          [
            @view.label(
              "S",
              class="text-[12] font-mono font-semibold text-label",
            ),
          ],
        ),
      ]),
    ],
    id="text-card-kbd",
    hug=true,
  )
  let langs = gallery_card(
    "Languages",
    "CJK and RTL samples share the same text stack",
    [
      @view.vstack(class="gap-2 overflow-hidden", [
        // One script per row so layout/shaping cannot share a single mixed run.
        @view.hstack(class="overflow-hidden", [
          @view.label("中文排版与字距", class="text-base text-label"),
        ]),
        @view.hstack(class="overflow-hidden", [
          @view.label(
            "日本語の書体サンプル",
            class="text-base text-label",
          ),
        ]),
        @view.hstack(class="overflow-hidden", [
          @view.label("مرحبا بالعالم", class="text-base text-label"),
        ]),
        @view.hstack(class="overflow-hidden", [
          @view.label(
            "Éléments typographiques français",
            class="text-base text-label",
          ),
        ]),
      ]),
    ],
    id="text-card-langs",
    hug=true,
  )
  let badges = gallery_card(
    "Badges",
    "Tone chips for status and meta",
    [
      match find_entry("badge") {
        Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
        None => @view.label("badge missing", class="text-[12] text-muted")
      },
    ],
    id="text-card-badge",
    hug=true,
  )
  let kit = gallery_card(
    "Label specimen",
    "Existing kit label row",
    [
      match find_entry("label") {
        Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
        None =>
          @view.label("label specimen missing", class="text-[12] text-muted")
      },
    ],
    id="text-card-kit-label",
    hug=true,
  )
  gallery_demo_page(
    "Elements",
    "Text",
    "Fonts, spans, inline views and images, decorations, truncation, languages",
    [fonts, trunc, tones, badges, kbd, kit, langs],
    id="text-demo-page",
  )
}
