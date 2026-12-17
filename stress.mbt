///|
/// Wave 6 High-Pressure 5,000+ Row Stress Scene (`--stress` / `HOLT_STRESS=1` / `?stress=1`).
///
/// Exercises:
/// - 5,200-row async image+text virtualized list (`@view.virtual_list` + `@view.image` -> `image_pipeline`)
/// - One-click palette-only theme switch (`ColorOnlyThemePass`, zero-layout path)
/// - One-click dark/light appearance switch
/// - One-click locale switch (`LocalePass`, font + copy update preserving state)
/// - Multi-layer modal + context-menu overlays (`OverlayStackController`)
/// - Rich text selection (`select-text` + `@components.rich_text_view` + `@components.rich_editor_viewport`)
/// - Live window resize responsiveness (`flex-1`, responsive viewport sizing)

///|
pub const STRESS_ROW_COUNT : Int32 = 5200

///|
pub fn is_stress_mode() -> Bool {
  for arg in @env.args() {
    if arg == "--stress" {
      return true
    }
  }
  match @caps.env_var("HOLT_STRESS") {
    Some(v) if v == "1" || v == "true" => return true
    _ => ()
  }
  match @caps.active_cap_bundle().app_links.app_url() {
    Some(url) if url.contains("stress=1") => return true
    _ => ()
  }
  false
}

///|
#derive(Eq)
priv struct StressRow {
  id : Int32
  author : String
  handle : String
  channel : String
  avatar_uri : String
  body_en : String
  body_zh : String
  body_ja : String
  timestamp : String
  unread : Int32
}

///|
fn stress_avatar_data_uri(idx : Int32) -> String {
  // Deterministic lightweight SVG data URI cycling 16 distinct palette variants
  // so `image_pipeline` exercises request dedup, LRU cache, and async decode.
  let colors : Array[String] = [
    "#2563eb", "#dc2626", "#16a34a", "#d97706", "#7c3aed", "#0891b2", "#db2777",
    "#4f46e5", "#059669", "#ea580c", "#9333ea", "#0284c7", "#e11d48", "#65a30d",
    "#0d9488", "#6366f1",
  ]
  let color = colors[idx % colors.length()]
  "data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' width='36' height='36'><rect width='36' height='36' rx='18' fill='" +
  color +
  "'/></svg>"
}

///|
fn build_stress_rows(count : Int32) -> Array[StressRow] {
  let authors : Array[(String, String)] = [
    ("Ada Lovelace", "@ada"),
    ("Grace Hopper", "@grace"),
    ("Alan Turing", "@alan"),
    ("Barbara Liskov", "@barbara"),
    ("Ken Thompson", "@ken"),
    ("Leslie Lamport", "@lamport"),
    ("Margaret Hamilton", "@margaret"),
    ("Donald Knuth", "@knuth"),
  ]
  let channels : Array[String] = [
    "#fabric-core", "#macos-driver", "#taffy-layout", "#perf-gate", "#visual-qa",
    "#image-pipe", "#overlay-stack", "#locale-pass",
  ]
  let rows : Array[StressRow] = Array(capacity=count)
  for i in 0..<count {
    let (author, handle) = authors[i % authors.length()]
    let channel = channels[i / 3 % channels.length()]
    let hh = 9 + i / 60 % 12
    let mm = i % 60
    let mm_str = if mm < 10 { "0\{mm}" } else { "\{mm}" }
    rows.push({
      id: i,
      author,
      handle,
      channel,
      avatar_uri: stress_avatar_data_uri(i),
      body_en: "Row #\{i}: Frame pipeline sync in \{channel} — retired instructions & bounded LRU check.",
      body_zh: "第 \{i} 行：\{channel} 渲染管线同步 — 硬件指令计数与有界 LRU 校验。",
      body_ja: "行 #\{i}：\{channel} パイプライン同期 — 命令カウンタと有界キャッシュ検証。",
      timestamp: "\{hh}:\{mm_str}",
      unread: if i % 7 == 0 {
        i % 5 + 1
      } else {
        0
      },
    })
  }
  rows
}

///|
fn stress_design_system(
  palette_idx : Int32,
  locale_idx : Int32,
) -> @style.DesignSystemSpec {
  let base = @style.default_design_system()
  let (name, light_primary, dark_primary, light_accent, dark_accent) = match
    palette_idx % 3 {
    1 => ("stress-crimson", 0xdc2626ffU, 0xf87171ffU, 0x0ea5e9ffU, 0x38bdf8ffU)
    2 => ("stress-emerald", 0x059669ffU, 0x34d399ffU, 0x8b5cf6ffU, 0xa78bfaFFU)
    _ => ("stress-indigo", 0x2563ebffU, 0x60a5faffU, 0x6366f1ffU, 0x818cf8ffU)
  }
  let sans_font = match locale_idx % 3 {
    1 => "PingFang SC"
    2 => "Hiragino Sans"
    _ => "SF Pro Text"
  }
  base.extend_spec(name~, tokens_patch={
    ..@style.DesignTokensPatch::empty(),
    light: Some(Map([("primary", light_primary), ("accent", light_accent)])),
    dark: Some(Map([("primary", dark_primary), ("accent", dark_accent)])),
    fonts: Some(Map([("sans", sans_font)])),
  })
}

///|
fn stress_locale_code(locale_idx : Int32) -> String {
  match locale_idx % 3 {
    1 => "zh-Hans"
    2 => "ja-JP"
    _ => "en-US"
  }
}

///|
fn stress_palette_name(palette_idx : Int32) -> String {
  match palette_idx % 3 {
    1 => "Crimson"
    2 => "Emerald"
    _ => "Indigo"
  }
}

///|
/// Build the interactive 5,200-row high-pressure stress scene.
pub fn stress_app(
  row_count~ : Int32 = STRESS_ROW_COUNT,
) -> @view.ViewNode[Unit, @view.NoEnv] {
  @effect_ui.ViewCtx::make(()).child(
    @effect_ui.kit_view_root_component(
      fn() {
        @components.reactive_scoped(
          fn() {
            let rows = build_stress_rows(row_count)
            let sig_rows = @components.owned_signal(rows)
            let sig_palette = @components.owned_signal(0)
            let sig_dark = @components.owned_signal(false)
            let sig_locale = @components.owned_signal(0)
            let sig_scroll_y = @components.owned_signal(0.0)
            let sig_viewport_h = @components.owned_signal(540.0)
            let sig_selected_row = @components.owned_signal(0)
            let sig_modal_1 = @components.owned_signal(false)
            let sig_modal_2 = @components.owned_signal(false)
            let sig_ctx_menu = @components.owned_signal(false)
            let sig_status = @components.owned_signal(
              "Stress ready · \{row_count} rows · en-US · Indigo",
            )
            let overlay_stack = @components.OverlayStackController::new()
            let rich_ctrl = @editor.RichEditorController::from_markdown(
              "# Wave 6 Stress Inspector\n\nSelect **rich text** spans while scrolling **\{row_count}** virtualized rows, toggling *ColorOnlyThemePass*, *LocalePass*, and multi-layer `OverlayStack` dialogs.",
              viewport_width=320.0,
              line_height=20.0,
            )

            @theme.set_app_appearance_dark(false)
            @theme.set_app_design_system(stress_design_system(0, 0))

            let cycle_theme = fn() {
              let next_pal = (sig_palette.get() + 1) % 3
              ignore(sig_palette.set(next_pal))
              let loc = sig_locale.get()
              // Palette-only change (same locale/font) triggers ColorOnlyThemePass!
              @theme.set_app_design_system(stress_design_system(next_pal, loc))
              ignore(
                sig_status.set(
                  "Theme: \{stress_palette_name(next_pal)} (ColorOnlyThemePass) · \{stress_locale_code(loc)}",
                ),
              )
            }

            let toggle_dark = fn() {
              let next_dark = !sig_dark.get()
              ignore(sig_dark.set(next_dark))
              @theme.set_app_appearance_dark(next_dark)
              ignore(
                sig_status.set(
                  if next_dark {
                    "Appearance: Dark"
                  } else {
                    "Appearance: Light"
                  },
                ),
              )
            }

            let cycle_locale = fn() {
              let next_loc = (sig_locale.get() + 1) % 3
              ignore(sig_locale.set(next_loc))
              let pal = sig_palette.get()
              // Font family + copy change triggers LocalePass!
              @theme.set_app_design_system(stress_design_system(pal, next_loc))
              ignore(
                sig_status.set(
                  "Locale: \{stress_locale_code(next_loc)} (LocalePass) · \{stress_palette_name(pal)}",
                ),
              )
            }

            let scroll_step = fn(delta : Double) {
              let max_y = (row_count.to_double() * 68.0 - sig_viewport_h.get()).max(
                0.0,
              )
              let next_y = (sig_scroll_y.get() + delta).max(0.0).min(max_y)
              ignore(sig_scroll_y.set(next_y))
              sig_status.set(
                "Scroll offset: \{next_y.to_int()}px / \{max_y.to_int()}px",
              )
            }

            let pal = @theme.resolve_palette(Apple, Light)

            @components.with_kit_ctx(fn(ctx) {
              @view.vstack(
                testid="stress-root",
                class="w-full h-full flex-col bg-background text-foreground overflow-hidden",
                [
                  // Header toolbar: theme (ColorOnlyThemePass), dark mode, locale (LocalePass),
                  // scroll step, and multi-layer overlays.
                  @view.vstack(
                    testid="stress-header",
                    class="w-full px-3 py-2 flex-col gap-2 bg-surface border-b border-border shrink-0",
                    [
                      @view.vstack(class="flex-col gap-0.5 min-w-0", [
                        @view.dyn_label(
                          fn() {
                            match sig_locale.get() % 3 {
                              1 => "Holt 高压压测 · \{row_count} 行"
                              2 => "Holt 負荷テスト · \{row_count} 行"
                              _ => "Holt Stress Lab · \{row_count} Rows"
                            }
                          },
                          testid="stress-title",
                        )
                        |> @view.with_class(
                          "text-sm font-semibold text-foreground",
                        ),
                        @view.dyn_label(
                          fn() {
                            "Locale: \{stress_locale_code(sig_locale.get())} · Palette: \{stress_palette_name(sig_palette.get())} · Overlays: \{overlay_stack.depth()}"
                          },
                          testid="stress-subtitle",
                        )
                        |> @view.with_class("text-[12] text-muted"),
                      ]),
                      @view.hstack(
                        class="w-full flex-row items-center gap-1.5 flex-wrap",
                        [
                          @components.button(
                            ctx,
                            "Palette Pass",
                            size="sm",
                            variant="primary",
                            on_press=fn(_) { cycle_theme() },
                            testid="stress-theme-btn",
                          ),
                          @components.button(
                            ctx,
                            "Dark/Light",
                            size="sm",
                            variant="secondary",
                            on_press=fn(_) { toggle_dark() },
                            testid="stress-dark-btn",
                          ),
                          @components.button(
                            ctx,
                            "Locale Pass",
                            size="sm",
                            variant="secondary",
                            on_press=fn(_) { cycle_locale() },
                            testid="stress-locale-btn",
                          ),
                          @components.button(
                            ctx,
                            "+680px",
                            size="sm",
                            variant="secondary",
                            on_press=fn(_) { ignore(scroll_step(680.0)) },
                            testid="stress-scroll-down-btn",
                          ),
                          @components.button(
                            ctx,
                            "Top",
                            size="sm",
                            variant="secondary",
                            on_press=fn(_) {
                              ignore(sig_scroll_y.set(0.0))
                              ignore(sig_status.set("Scroll offset: 0px"))
                            },
                            testid="stress-scroll-top-btn",
                          ),
                          @components.button(
                            ctx,
                            "Modal L1",
                            size="sm",
                            variant="secondary",
                            on_press=fn(_) {
                              let open = !sig_modal_1.get()
                              ignore(sig_modal_1.set(open))
                              if !open {
                                ignore(sig_modal_2.set(false))
                              }
                            },
                            testid="stress-modal-1-btn",
                          ),
                          @components.context_menu(
                            sig_ctx_menu,
                            anchor_rect=fn() { None },
                            items=[
                              @components.menu_item(
                                "jump-mid",
                                "Jump to Row 2500",
                                on_select=fn() {
                                  ignore(sig_scroll_y.set(2500.0 * 68.0))
                                  ignore(sig_ctx_menu.set(false))
                                  ignore(sig_status.set("Jumped to Row 2500"))
                                },
                              ),
                              @components.menu_item(
                                "open-l1",
                                "Open Stacked Modal",
                                on_select=fn() {
                                  ignore(sig_ctx_menu.set(false))
                                  ignore(sig_modal_1.set(true))
                                },
                              ),
                              @components.menu_item(
                                "cycle-pal",
                                "Switch Palette",
                                on_select=fn() {
                                  ignore(sig_ctx_menu.set(false))
                                  ignore(cycle_theme())
                                },
                              ),
                            ],
                            target=@components.button(
                              ctx,
                              "More",
                              size="sm",
                              variant="secondary",
                              on_press=fn(_) {
                                ignore(sig_ctx_menu.set(!sig_ctx_menu.get()))
                              },
                              testid="stress-ctx-btn",
                            ),
                            palette=Some(pal),
                            id="stress-ctx-menu",
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Main split body: 5,200-row virtualized image+text feed + rich text selection inspector.
                  @view.hstack(
                    testid="stress-body",
                    class="w-full flex-1 min-h-0 flex-row overflow-hidden",
                    [
                      // Left: 5,200-row VirtualList with async images + localized text.
                      @view.vstack(
                        testid="stress-list-pane",
                        class="flex-1 min-h-0 h-full flex-col overflow-hidden border-r border-border",
                        [
                          ui_virtual_list(
                            fn() { sig_rows.get() },
                            key=fn(r) { r.id },
                            estimated_row_height=68.0,
                            viewport_height=fn() { sig_viewport_h.get() },
                            scroll_offset=fn() { sig_scroll_y.get() },
                            on_scroll=Some(fn(y) { ignore(sig_scroll_y.set(y)) }),
                            overscan=1.5,
                            class="w-full flex-1 bg-background",
                            id="stress-virtual-list",
                            render=fn(row, _idx) {
                              ui_pressable(
                                id="stress-row-\{row.id}",
                                class="w-full h-[68px] px-3 py-2 flex-row items-center gap-3 border-b border-border bg-surface",
                                on_click=Some(fn() {
                                  ignore(sig_selected_row.set(row.id))
                                  ignore(
                                    sig_status.set(
                                      "Selected row #\{row.id} (\{row.author})",
                                    ),
                                  )
                                }),
                                children=[
                                  ui_image(
                                    row.avatar_uri,
                                    class="w-[36px] h-[36px] rounded-full shrink-0",
                                    id="stress-avatar-\{row.id}",
                                  ),
                                  @view.vstack(
                                    class="flex-1 flex-col gap-0.5 overflow-hidden",
                                    [
                                      @view.hstack(
                                        class="w-full flex-row items-center justify-between gap-2",
                                        [
                                          @view.label(
                                            "\{row.author} \{row.handle} · \{row.channel}",
                                            class="text-[12] font-semibold text-foreground truncate",
                                          ),
                                          @view.label(
                                            row.timestamp,
                                            class="text-[12] text-muted shrink-0",
                                          ),
                                        ],
                                      ),
                                      @view.dyn_label(fn() {
                                        match sig_locale.get() % 3 {
                                          1 => row.body_zh
                                          2 => row.body_ja
                                          _ => row.body_en
                                        }
                                      })
                                      |> @view.with_class(
                                        "text-[12] text-muted select-text truncate",
                                      ),
                                    ],
                                  ),
                                  if row.unread > 0 {
                                    @view.vstack(
                                      class="px-2 py-0.5 rounded-full bg-primary shrink-0",
                                      [
                                        @view.label(
                                          "\{row.unread}",
                                          class="text-[12] font-semibold text-white",
                                        ),
                                      ],
                                    )
                                  } else {
                                    @view.label("", class="w-0 h-0")
                                  },
                                ],
                              )
                            },
                          ),
                        ],
                      ),
                      // Right: Rich text selection + live resize responsive inspector.
                      @view.vstack(
                        testid="stress-inspector-pane",
                        class="w-[340px] h-full p-3 flex-col gap-3 bg-surface shrink-0 overflow-hidden",
                        [
                          @view.dyn_label(
                            fn() {
                              let sz = match ui_viewport_size_class() {
                                Compact => "Compact"
                                Medium => "Medium"
                                Expanded => "Expanded"
                              }
                              "Inspector · Row #\{sig_selected_row.get()} · Viewport: \{sz}"
                            },
                            testid="stress-inspector-title",
                          )
                          |> @view.with_class(
                            "text-[12] font-semibold text-foreground",
                          ),
                          @editor.rich_text_view(
                            "**Selectable Rich Text**: Holt *ColorOnlyThemePass*, *LocalePass*, `VirtualList` (5,200 rows), and `OverlayStack` optical dimming.",
                            palette=Some(pal),
                            id="stress-rich-text",
                          ),
                          @editor.rich_editor_viewport(
                            rich_ctrl,
                            viewport_height=160.0,
                            palette=Some(pal),
                            id="stress-rich-editor",
                          ),
                          @view.label(
                            "Selection probe: drag or double-click text to verify Caret & SelectionShape geometry.",
                            class="text-[12] text-muted select-text",
                            testid="stress-select-probe",
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Multi-layer OverlayStack modals (Layer 1 -> Layer 2).
                  @components.modal_dialog(
                    sig_modal_1,
                    title="Stress Overlay Layer 1",
                    stack=Some(overlay_stack),
                    on_close=Some(fn() {
                      ignore(sig_modal_2.set(false))
                      ignore(sig_modal_1.set(false))
                    }),
                    body=fn() {
                      @view.vstack(class="flex-col gap-2", [
                        @view.label(
                          "Layer 1 modal on OverlayStack. Open Layer 2 to verify constant optical dimming and Escape LIFO unwind.",
                          class="text-[12] text-foreground select-text",
                        ),
                        @view.hstack(class="flex-row gap-2", [
                          @components.button(
                            ctx,
                            "Open Modal L2",
                            size="sm",
                            variant="primary",
                            on_press=fn(_) { ignore(sig_modal_2.set(true)) },
                            testid="stress-modal-2-btn",
                          ),
                          @components.button(
                            ctx,
                            "Close L1",
                            size="sm",
                            variant="secondary",
                            on_press=fn(_) {
                              ignore(sig_modal_2.set(false))
                              ignore(sig_modal_1.set(false))
                            },
                            testid="stress-modal-1-close-btn",
                          ),
                        ]),
                      ])
                    },
                    id="stress-modal-1",
                  ),
                  @components.modal_dialog(
                    sig_modal_2,
                    title="Stress Overlay Layer 2 (Stacked)",
                    stack=Some(overlay_stack),
                    on_close=Some(fn() { ignore(sig_modal_2.set(false)) }),
                    body=fn() {
                      @view.vstack(class="flex-col gap-2", [
                        @view.label(
                          "Layer 2 nested modal on OverlayStack (depth=2).",
                          class="text-[12] text-foreground select-text",
                        ),
                        @components.button(
                          ctx,
                          "Close L2",
                          size="sm",
                          variant="primary",
                          on_press=fn(_) { ignore(sig_modal_2.set(false)) },
                          testid="stress-modal-2-close-btn",
                        ),
                      ])
                    },
                    id="stress-modal-2",
                  ),
                  // Footer status bar
                  @view.hstack(
                    testid="stress-footer",
                    class="w-full px-3 py-1.5 flex-row items-center justify-between bg-surface border-t border-border shrink-0",
                    [
                      @view.dyn_label(
                        fn() { sig_status.get() },
                        testid="stress-status",
                      )
                      |> @view.with_class("text-[12] text-muted truncate"),
                    ],
                  ),
                ],
              )
            })
          },
          key="stress-app",
        )
      },
      name="StressKitRoot",
    ),
    (),
  )
}
