///|
/// TextView demo — code + markdown + TeX math (kit richtext).

///|
pub fn text_view_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = dispatch
  fn embed(id : String) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
    match find_entry(id) {
      Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
      None => @view.label(id + " missing", class="text-[12] text-muted")
    }
  }
  // Kit has a real TeX → DrawingStub → HDB1 DrawText pipeline (`math_formula_view`).
  fn math_row(
    tex : String,
    id_sfx : String,
  ) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
    @view.vstack(class="w-full gap-1.5 overflow-hidden", [
      @view.label(tex, class="text-[12] font-mono text-label"),
      @editor.math_formula_view(
        tex,
        font_size=22.0,
        display=true,
        palette=Some(pal),
        id="text-view-math-" + id_sfx,
      ),
    ])
  }
  gallery_demo_page(
    "Elements",
    "TextView",
    "Code, markdown, math views",
    [
      gallery_card(
        "Code view",
        "Monospace source",
        [
          @view.vstack(
            class="w-[400] max-w-full rounded-lg border border-line overflow-hidden",
            [embed("code-view")],
          ),
        ],
        id="text-view-card-code",
        wide=true,
      ),
      gallery_card(
        "Markdown",
        "Native markdown document",
        [embed("markdown-view")],
        id="text-view-card-md",
        wide=true,
      ),
      gallery_card(
        "Math",
        "TeX via @richtext math layout (not KaTeX/Web)",
        [
          math_row("\\frac{a}{b}", "frac"),
          math_row("E = mc^2", "emc"),
          math_row("\\sum_{i=0}^{n} x_i", "sum"),
          math_row("\\sqrt{x + 1}", "sqrt"),
        ],
        id="text-view-card-math",
        wide=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "No browser KaTeX/MathJax. Layout is native `@richtext.parse_tex_math` → HDB1 `DrawText`/`FillRect`/`DrawLine` replayed via CoreText on macOS. TeX coverage is the native `@richtext` subset (fractions, scripts, big operators, radicals, matrices).",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="text-view-card-gap",
        hug=true,
      ),
    ],
    id="text-view-demo-page",
  )
}
