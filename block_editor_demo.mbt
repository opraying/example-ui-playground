///|
/// Block editor gallery — minimal honest blocks via rich_editor + markdown.
/// Not a slash-menu editor chrome.

///|
fn block_editor_seed() -> String {
  "# Brief\n\nA **block** document as markdown headings, paragraphs, and lists.\n\n## Notes\n\n- Stocks uses kit charts\n- Slash menu stays Gap\n\n```mbt\nfn hello() -> String { \"holt\" }\n```\n"
}

///|
pub fn block_editor_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
    let seed = block_editor_seed()
    // Prefer the shared rich_editor controller when present; also offer a
    // markdown reader outline so "blocks" are visible without inventing handles.
    let editor = @components.rich_editor_viewport(
      model.rich_editor_ctrl,
      viewport_width=420.0,
      viewport_height=200.0,
      on_change=Some(fn(md) {
        dispatch(LogEvent("BlockEditor len: \{md.length()}"))
      }),
      palette=Some(pal),
      id="block-editor-viewport",
    )

    let outline = @view.vstack(class="w-full gap-2", [
      @view.label(
        "Reader outline (markdown_document)",
        class="text-[12] font-semibold text-muted",
      ),
      @components.markdown_document(
        seed,
        id="block-editor-outline",
        class="text-[12]",
      ),
    ])

    let shapes = @components.key_value_table(
      ctx,
      rows=[
        ("Heading", "# / ## → markdown blocks"),
        ("Paragraph", "Attributed runs via rich_editor"),
        ("List", "- items in reader outline"),
        ("Code", "fenced block in outline"),
      ],
      testid="block-editor-shapes",
    )

    gallery_demo_page(
      "Apps",
      "Block editor",
      "rich_editor + markdown blocks (not a slash menu)",
      [
        gallery_card(
          "Edit surface",
          "rich_editor_viewport · kit B/I marks (not block handles)",
          [editor],
          id="block-editor-edit-card",
          wide=true,
        ),
        gallery_card(
          "Block shapes",
          "Document shapes we can render honestly",
          [shapes, outline],
          id="block-editor-shapes-card",
          wide=true,
        ),
        gallery_card(
          "Honest gap",
          "What we are not faking",
          [
            @view.label(
              "No slash menu, drag handles, selection toolbar, or block-editor chrome — kit rich_editor_viewport + markdown_document only.",
              class="text-[12] text-muted leading-snug max-w-[28rem]",
            ),
          ],
          id="block-editor-gap-note",
          hug=true,
        ),
      ],
      id="block-editor-demo-page",
    )
  })
}
