///|
/// DemoPage wrappers around existing verify arenas + kit specimens (gallery chrome).

///|
fn wrap_deep_arena(
  group : String,
  title : String,
  detail : String,
  deep_id : String,
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
  page_id~ : String,
  note~ : String = "",
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let arena = match find_deep_page(deep_id) {
    Some(page) => deep_page_view(page, model, pal, dispatch)
    None =>
      @view.label(deep_id + " arena missing", class="text-[12] text-muted")
  }
  // One DemoHead only — arena sections carry their own card titles.
  let cards : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = [
    gallery_body_block([arena], id=page_id + "-body"),
  ]
  if note != "" {
    cards.push(
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            note,
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id=page_id + "-gap-note",
        hug=true,
      ),
    )
  }
  gallery_demo_page(group, title, detail, cards, id=page_id)
}

///|
pub fn system_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  wrap_deep_arena(
    "Platform",
    "System",
    "Caps, clipboard, sandbox, media",
    "platform-caps",
    model,
    pal,
    dispatch,
    page_id="system-demo-page",
  )
}

///|
pub fn animations_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  wrap_deep_arena(
    "Motion",
    "Animations",
    "Springs, presets, reduce-motion",
    "motion-springs",
    model,
    pal,
    dispatch,
    page_id="animations-demo-page",
  )
}

///|
pub fn keyboard_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  wrap_deep_arena(
    "Platform",
    "Keyboard",
    "Shortcuts, focus, input ownership",
    "keyboard-focus",
    model,
    pal,
    dispatch,
    page_id="keyboard-demo-page",
  )
}

///|
/// Session-only note pad — honest until durable KV host APIs are wired for gallery.
pub fn storage_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = pal
  @components.reactive_scoped(
    fn() {
      let sig_note = @components.owned_signal(model.draft_note)
      let sig_launches = @components.owned_signal(1)
      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        gallery_demo_page(
          "Platform",
          "Storage",
          "KV / notes persistence",
          [
            gallery_card(
              "Launches",
              "Counted for this session only",
              [
                @view.hstack(class="items-center gap-2", [
                  @view.dyn_label(fn() {
                    "Opened \{sig_launches.get()} time(s) this session"
                  })
                  |> @view.with_class("text-sm text-label"),
                  @components.button(
                    ctx,
                    "Bump",
                    size="sm",
                    variant="secondary",
                    on_press=fn(_) {
                      ignore(sig_launches.update(fn(n) { n + 1 }))
                      dispatch(LogEvent("Storage: launch bump"))
                    },
                    testid="storage-launch-bump",
                  ),
                ]),
              ],
              id="storage-card-launches",
            ),
            gallery_card(
              "Note",
              "Saved in the playground model while the app runs",
              [
                ui_input(
                  value=sig_note.peek(),
                  placeholder="Type a note…",
                  class="w-full h-8 px-3 rounded-(--radius-control) bg-field border border-input text-label text-[13]",
                  on_input=Some(fn(v) {
                    ignore(sig_note.set(v))
                    dispatch(SetDraftNote(v))
                  }),
                  id="storage-note-input",
                ),
                @view.label(
                  "Durable KV host APIs are not wired for this gallery yet — no fake disk.",
                  class="text-[12] text-muted",
                ),
              ],
              id="storage-card-note",
            ),
          ],
          id="storage-demo-page",
        )
      })
    },
    key="storage-demo",
  )
}

///|
fn kit_cards_page(
  group : String,
  title : String,
  detail : String,
  cards_spec : Array[(String, String, String, String)],
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
  page_id~ : String,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  fn embed(id : String) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
    match find_entry(id) {
      Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
      None => @view.label(id + " missing", class="text-[12] text-muted")
    }
  }
  let cards : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
  for spec in cards_spec {
    let (cid, ctitle, csub, eid) = spec
    cards.push(gallery_card(ctitle, csub, [embed(eid)], id=cid, hug=true))
  }
  gallery_demo_page(group, title, detail, cards, id=page_id)
}

///|
pub fn progress_demo_page(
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
  // Ring/spinner/status are honest but sparse alone — one indicators card
  // keeps them from sitting in separate oversized hug wells.
  let bar = gallery_card(
    "Progress",
    "Linear bar",
    [embed("progress")],
    id="progress-card-bar",
    hug=true,
  )
  let indicators = gallery_card(
    "Indicators",
    "Ring, spinner, and status together",
    [
      @view.vstack(class="gap-2.5 items-start self-start", [
        @view.hstack(class="items-center gap-5 flex-wrap", [
          embed("progress-ring"),
          embed("spinner"),
        ]),
        embed("status"),
      ]),
    ],
    id="progress-card-indicators",
    hug=true,
  )
  gallery_demo_page(
    "Elements",
    "Progress",
    "Bars, rings, spinners, status",
    [bar, indicators],
    id="progress-demo-page",
  )
}

///|
pub fn slider_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  kit_cards_page(
    "Elements",
    "Slider",
    "Stepped scalar slider",
    [("slider-card", "Slider", "Stepped scalar", "slider")],
    model,
    pal,
    dispatch,
    page_id="slider-demo-page",
  )
}

///|
pub fn select_demo_page(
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
  gallery_demo_page(
    "Elements",
    "Select",
    "Grouped select and combobox",
    [
      gallery_card(
        "Select",
        "Grouped dropdown",
        [embed("select")],
        id="select-card",
        hug=true,
      ),
      gallery_card(
        "Combobox",
        "Filterable dropdown",
        [embed("combobox")],
        id="combobox-card",
        hug=true,
      ),
      gallery_card(
        "Token field",
        "Multi-select tag chips",
        [
          @components.token_field(
            model.token_state,
            placeholder="Add tags...",
            palette=Some(pal),
            id="demo-token-field",
          ),
        ],
        id="token-field-card",
        hug=true,
      ),
    ],
    id="select-demo-page",
  )
}

///|
pub fn collapsible_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  kit_cards_page(
    "Elements",
    "Collapsible",
    "Summary disclosure",
    [("collapsible-card", "Collapsible", "Disclosure", "collapsible")],
    model,
    pal,
    dispatch,
    page_id="collapsible-demo-page",
  )
}

///|
pub fn tree_demo_page(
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
  gallery_demo_page(
    "Elements",
    "Tree",
    "Tree view",
    [
      gallery_card(
        "Tree",
        "Hierarchy",
        [embed("tree-view")],
        id="tree-card",
        wide=true,
      ),
    ],
    id="tree-demo-page",
  )
}

///|
pub fn data_table_demo_page(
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
  // Table needs more than hug's 28rem; wide keeps it content-capped.
  gallery_demo_page(
    "Elements",
    "DataTable",
    "Sortable data table",
    [
      gallery_card(
        "Data table",
        "Sortable rows",
        [embed("data-table")],
        id="data-table-card",
        wide=true,
      ),
    ],
    id="data-table-demo-page",
  )
}

///|
