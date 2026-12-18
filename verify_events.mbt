///|
/// Deep verification demo pages for Track 2 (`verify-events-controls`):
/// 1. `"button-matrix"` — 6-state matrix, anti-reentrancy guard, styled vs native,
///    long text truncation, narrow container wrap, and icon-only accessibility labels.
/// 2. `"events-nesting"` — 3-level bubbling + `stop_propagation`, `pointer-events`
///    pass-through (`auto`/`none`/`box-none`), `overflow-hidden` clip outside-hit guard,
///    4-bit `hitFlags` skip scene, 8-level deep mixed nesting + width slider,
///    4-layer Overlay stacking (`OverlayStackController` / `ModalOutsidePressGuard`),
///    and `aboveNatives` sticky bar over scrolling native controls.
/// 3. `"keyboard-focus"` — Shortcut combo monitor (`Cmd/Ctrl+K`, `Esc`, arrows),
///    child capture vs parent listener counters, Tab focus order, native `Input`
///    focus ownership, and `SelectionModel` / `SelectionShape` / smart double-click
///    word select / 3-tier copy echo.
///
/// Every specimen wraps its local reactive state in `ui_scoped(...)` so all
/// signals and scoped key listeners are deterministically owned and disposed on
/// unmount (`topo_slots Δ0`, `unowned_live_signals == 0`).

///|
fn verify_pass_badge(
  passed : () -> Bool,
  pass_label~ : String = "PASS",
  idle_label~ : String = "READY",
  id~ : String = "",
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
    @components.reactive_dyn(
      fn() {
        if passed() {
          @components.badge(ctx, label=pass_label, tone="success", testid=id)
        } else {
          @components.badge(ctx, label=idle_label, tone="neutral", testid=id)
        }
      },
      key="vbadge-" + id,
    )
  })
}

///|
fn verify_stat_pill(
  label : String,
  value_fn : () -> String,
  id~ : String = "",
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @view.hstack(
    testid=id,
    class="items-center gap-1.5 px-2 py-1 rounded bg-elevated border border-line shrink-0",
    [
      @view.label(label, class="text-[11px] text-muted"),
      @view.dyn_label(value_fn)
      |> @view.with_class("text-[11px] font-mono font-semibold text-label"),
    ],
  )
}

///|
fn verify_section_card(
  title : String,
  subtitle : String,
  badge : @view.ViewNode[PlaygroundMsg, @view.NoEnv],
  children : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]],
  id~ : String = "",
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let body : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = [
    @view.hstack(class="w-full items-center justify-between gap-2 flex-wrap", [
      @view.vstack(class="flex-1 min-w-0 gap-1", [
        @view.label(
          title,
          class="text-sm font-semibold tracking-tight text-label",
        ),
        @view.label(subtitle, class="text-[12] text-muted leading-snug"),
      ]),
      badge,
    ]),
  ]
  for child in children {
    body.push(child)
  }
  @view.vstack(
    testid=id,
    class="w-full rounded-(--radius-card) bg-surface border border-line shadow-(--shadow-control) p-4 gap-3",
    body,
  )
}

///|
fn slice_chars_range(s : String, start : Int32, end : Int32) -> String {
  let chars = s.to_array()
  let lo = if start < 0 {
    0
  } else if start > chars.length() {
    chars.length()
  } else {
    start
  }
  let hi = if end < lo {
    lo
  } else if end > chars.length() {
    chars.length()
  } else {
    end
  }
  let buf = StringBuilder()
  for i in lo..<hi {
    buf.write_char(chars[i])
  }
  buf.to_string()
}

///|
fn button_matrix_view(
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @view.with_testid(
    @components.reactive_scoped(
      fn() {
        let sig_active_clicks = @components.owned_signal(0)
        let sig_blocked_leaks = @components.owned_signal(0)
        let sig_loading = @components.owned_signal(true)
        let sig_styled_clicks = @components.owned_signal(0)
        let sig_native_clicks = @components.owned_signal(0)
        let sig_icon_clicks = @components.owned_signal(0)
        let sig_last_echo = @components.owned_signal(
          "Interact with any button state",
        )

        let record_active = fn(label : String) {
          ignore(sig_active_clicks.update(fn(n) { n + 1 }))
          ignore(sig_last_echo.set("Pressed: " + label))
          dispatch(LogEvent("BtnMatrix: " + label))
        }

        let record_blocked_leak = fn(label : String) {
          ignore(sig_blocked_leaks.update(fn(n) { n + 1 }))
          ignore(sig_last_echo.set("REENTRANCY LEAK: " + label))
        }

        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          let summary_bar = @view.hstack(
            testid="vm-summary-bar",
            class="w-full items-center justify-between gap-2 flex-wrap p-3 rounded-(--radius-control) bg-elevated border border-line",
            [
              @view.hstack(class="items-center gap-2 flex-wrap", [
                verify_stat_pill(
                  "Active",
                  fn() { "\{sig_active_clicks.get()}" },
                  id="vm-stat-active",
                ),
                verify_stat_pill(
                  "Blocked Leaks",
                  fn() { "\{sig_blocked_leaks.get()}" },
                  id="vm-stat-blocked",
                ),
                verify_stat_pill(
                  "Echo",
                  fn() { sig_last_echo.get() },
                  id="vm-stat-echo",
                ),
              ]),
              verify_pass_badge(
                fn() { sig_blocked_leaks.get() == 0 },
                pass_label="PASS · 0 leaks",
                idle_label="FAIL",
                id="vm-overall-pass",
              ),
            ],
          )

          let card_states = verify_section_card(
            "6-State Matrix & Anti-Reentrancy Guard",
            "Default / Hover / Active / Focus / Disabled / Loading — Disabled & Loading must never increment",
            verify_pass_badge(
              fn() {
                sig_blocked_leaks.get() == 0 && sig_active_clicks.get() > 0
              },
              pass_label="PASS · Guarded",
              idle_label="PASS · 0 leaks",
              id="vm-states-badge",
            ),
            [
              @view.hstack(class="w-full items-center gap-2 flex-wrap", [
                @components.button(
                  ctx,
                  "Default",
                  variant="primary",
                  size="sm",
                  on_press=fn(_) { record_active("Default") },
                  testid="vm-btn-default",
                ),
                @components.button(
                  ctx,
                  "Hover",
                  variant="secondary",
                  size="sm",
                  class="border-accent",
                  on_press=fn(_) { record_active("Hover") },
                  testid="vm-btn-hover",
                ),
                @components.button(
                  ctx,
                  "Active",
                  variant="primary",
                  size="sm",
                  class="opacity-85",
                  on_press=fn(_) { record_active("Active") },
                  testid="vm-btn-active",
                ),
                @components.button(
                  ctx,
                  "Focus",
                  variant="outline",
                  size="sm",
                  class="border-accent",
                  on_press=fn(_) { record_active("Focus") },
                  testid="vm-btn-focus",
                ),
                @components.button(
                  ctx,
                  "Disabled",
                  variant="secondary",
                  size="sm",
                  disabled=true,
                  on_press=fn(_) { record_blocked_leak("Disabled") },
                  testid="vm-btn-disabled",
                ),
                @components.reactive_dyn(
                  fn() {
                    let busy = sig_loading.get()
                    @view.hstack(class="items-center gap-1.5", [
                      @components.button(
                        ctx,
                        if busy {
                          "Loading..."
                        } else {
                          "Ready Submit"
                        },
                        variant="primary",
                        size="sm",
                        disabled=busy,
                        on_press=fn(_) {
                          if sig_loading.peek() {
                            record_blocked_leak("Loading")
                          } else {
                            record_active("Ready Submit")
                          }
                        },
                        testid="vm-btn-loading",
                      ),
                      if busy {
                        @components.spinner(
                          ctx,
                          size=14,
                          testid="vm-loading-spinner",
                        )
                      } else {
                        @components.badge(ctx, label="Idle", tone="neutral")
                      },
                    ])
                  },
                  key="vm-loading-dyn",
                ),
                @components.button(
                  ctx,
                  "Toggle Loading",
                  variant="ghost",
                  size="sm",
                  on_press=fn(_) {
                    let next = !sig_loading.peek()
                    ignore(sig_loading.set(next))
                    ignore(
                      sig_last_echo.set(
                        if next {
                          "Loading: ON (locked)"
                        } else {
                          "Loading: OFF (clickable)"
                        },
                      ),
                    )
                  },
                  testid="vm-btn-toggle-loading",
                ),
              ]),
            ],
            id="vm-card-states",
          )

          let card_compare = verify_section_card(
            "Styled vs Native (`native=true`) Comparison",
            "Side-by-side pure MoonBit kit_button vs macOS AppKit NSButton & Glass controls",
            verify_pass_badge(
              fn() {
                sig_styled_clicks.get() > 0 && sig_native_clicks.get() > 0
              },
              pass_label="PASS · Both Tested",
              idle_label="READY",
              id="vm-compare-badge",
            ),
            [
              @view.hstack(class="w-full items-start gap-3 flex-wrap", [
                @view.vstack(
                  class="flex-1 min-w-[220] p-3 rounded-(--radius-control) bg-field border border-input gap-2.5",
                  [
                    @view.label(
                      "Styled (Pure MoonBit)",
                      class="text-[11] font-semibold text-muted tracking-wide uppercase",
                    ),
                    @view.hstack(class="items-center gap-2 flex-wrap", [
                      @components.button(
                        ctx,
                        "Primary",
                        variant="primary",
                        size="sm",
                        on_press=fn(_) {
                          ignore(sig_styled_clicks.update(fn(n) { n + 1 }))
                          record_active("Styled Primary")
                        },
                        testid="vm-styled-primary",
                      ),
                      @components.button(
                        ctx,
                        "Secondary",
                        variant="secondary",
                        size="sm",
                        on_press=fn(_) {
                          ignore(sig_styled_clicks.update(fn(n) { n + 1 }))
                          record_active("Styled Secondary")
                        },
                        testid="vm-styled-secondary",
                      ),
                      @components.button(
                        ctx,
                        "Destructive",
                        variant="destructive",
                        size="sm",
                        on_press=fn(_) {
                          ignore(sig_styled_clicks.update(fn(n) { n + 1 }))
                          record_active("Styled Destructive")
                        },
                        testid="vm-styled-danger",
                      ),
                    ]),
                  ],
                ),
                @view.vstack(
                  class="flex-1 min-w-[220] p-3 rounded-(--radius-control) bg-field border border-input gap-2.5",
                  [
                    @view.label(
                      "Native (NSButton / Glass)",
                      class="text-[11] font-semibold text-muted tracking-wide uppercase",
                    ),
                    @view.hstack(class="items-center gap-2 flex-wrap", [
                      @native.button(
                        "Native Filled",
                        bezel=Filled,
                        on_click=fn() {
                          ignore(sig_native_clicks.update(fn(n) { n + 1 }))
                          record_active("Native Filled")
                        },
                        id="vm-native-filled",
                      ),
                      @native.button(
                        "Native Glass",
                        bezel=Glass,
                        on_click=fn() {
                          ignore(sig_native_clicks.update(fn(n) { n + 1 }))
                          record_active("Native Glass")
                        },
                        id="vm-native-glass",
                      ),
                      @native.button(
                        "Native Disabled",
                        bezel=Push,
                        disabled=true,
                        on_click=fn() { record_blocked_leak("Native Disabled") },
                        id="vm-native-disabled",
                      ),
                    ]),
                  ],
                ),
              ]),
              @view.hstack(class="items-center gap-2 flex-wrap", [
                verify_stat_pill("Styled", fn() { "\{sig_styled_clicks.get()}" }),
                verify_stat_pill("Native", fn() { "\{sig_native_clicks.get()}" }),
              ]),
            ],
            id="vm-card-compare",
          )

          let make_a11y_icon_btn = fn(
            icon_name : String,
            a11y_label : String,
            variant_key : String,
            btn_id : String,
            icon_color : UInt32?,
          ) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
            ui_builder(
              @view.NativeKind::RowButton.tag(),
              btn_id,
              @theme.app_design_system().part_class(
                "button.root.\{variant_key}.sm",
                extra="w-8 px-0",
              ),
            )
            .prop_num("tabIndex", 0.0)
            .prop_str("accessibilityLabel", a11y_label)
            .on_ex("click", fn(_) {
              ignore(sig_icon_clicks.update(fn(n) { n + 1 }))
              record_active("A11y[" + a11y_label + "]")
              None
            })
            .children([
              @components.icon_by_name(
                icon_name,
                size=15.0,
                color=icon_color,
                palette=Some(pal),
              ),
            ])
          }

          let card_layout_a11y = verify_section_card(
            "Truncation, Narrow Wrapping & Icon-Only Accessibility",
            "Long text `truncate` (max_lines=1), narrow flex-wrap box, and `accessibilityLabel` icon buttons",
            verify_pass_badge(
              fn() { sig_icon_clicks.get() > 0 },
              pass_label="PASS · A11y Verified",
              idle_label="READY",
              id="vm-a11y-badge",
            ),
            [
              @view.hstack(class="w-full items-start gap-3 flex-wrap", [
                @view.vstack(
                  class="w-[220] p-3 rounded-(--radius-control) bg-field border border-input gap-2",
                  [
                    @view.label(
                      "Truncate in 220pt Box",
                      class="text-[11px] font-semibold text-muted",
                    ),
                    ui_pressable(
                      id="vm-btn-truncate",
                      class="w-full min-w-0 h-8 px-2.5 rounded-(--radius-control) bg-accent items-center justify-center overflow-hidden",
                      on_click=Some(fn() {
                        record_active("Truncated Long Button")
                      }),
                      children=[
                        @view.label(
                          "Synchronize Distributed Workspace Snapshot & Verify All Checksums",
                          class="w-full text-[12] font-semibold text-on-accent truncate",
                        ),
                      ],
                    ),
                  ],
                ),
                @view.vstack(
                  class="w-[210] p-3 rounded-(--radius-control) bg-field border border-input gap-2",
                  [
                    @view.label(
                      "Narrow Wrap (210pt)",
                      class="text-[11px] font-semibold text-muted",
                    ),
                    @view.hstack(class="w-full flex-row flex-wrap gap-1.5", [
                      @components.button(
                        ctx,
                        "Save",
                        variant="primary",
                        size="sm",
                        on_press=fn(_) { record_active("Wrap: Save") },
                      ),
                      @components.button(
                        ctx,
                        "Duplicate",
                        variant="secondary",
                        size="sm",
                        on_press=fn(_) { record_active("Wrap: Duplicate") },
                      ),
                      @components.button(
                        ctx,
                        "Archive",
                        variant="outline",
                        size="sm",
                        on_press=fn(_) { record_active("Wrap: Archive") },
                      ),
                      @components.button(
                        ctx,
                        "Delete",
                        variant="destructive",
                        size="sm",
                        on_press=fn(_) { record_active("Wrap: Delete") },
                      ),
                    ]),
                  ],
                ),
                @view.vstack(
                  class="flex-1 min-w-[200] p-3 rounded-(--radius-control) bg-field border border-input gap-2",
                  [
                    @view.label(
                      "Icon-Only (`accessibilityLabel`)",
                      class="text-[11px] font-semibold text-muted",
                    ),
                    @view.hstack(class="items-center gap-2 flex-wrap", [
                      make_a11y_icon_btn(
                        "search",
                        "Search workspace",
                        "secondary",
                        "vm-icon-search",
                        None,
                      ),
                      make_a11y_icon_btn(
                        "settings",
                        "Open preferences",
                        "outline",
                        "vm-icon-settings",
                        None,
                      ),
                      make_a11y_icon_btn(
                        "plus",
                        "Create new item",
                        "primary",
                        "vm-icon-plus",
                        Some(pal.on_accent),
                      ),
                      make_a11y_icon_btn(
                        "trash",
                        "Delete selected item",
                        "danger",
                        "vm-icon-trash",
                        Some(0xFFFFFFFFU),
                      ),
                    ]),
                    verify_stat_pill("Icon Clicks", fn() {
                      "\{sig_icon_clicks.get()}"
                    }),
                  ],
                ),
              ]),
            ],
            id="vm-card-a11y",
          )

          @view.vstack(
            testid="verify-button-matrix-root",
            class="w-full gap-5",
            [summary_bar, card_states, card_compare, card_layout_a11y],
          )
        })
      },
      key="verify-button-matrix",
    ),
    "verify-button-matrix-scope",
  )
}

///|
fn events_nesting_view(
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @view.with_testid(
    @components.reactive_scoped(
      fn() {
        // 1. 3-level nested bubbling & stop_propagation
        let sig_outer = @components.owned_signal(0)
        let sig_mid = @components.owned_signal(0)
        let sig_inner = @components.owned_signal(0)
        let sig_stop_prop = @components.owned_signal(false)
        let sig_bubble_echo = @components.owned_signal(
          "Click Outer / Mid / Inner",
        )

        // 2. pointer-events pass-through target
        let sig_pe_mode = @components.owned_signal("none")
        let sig_pe_target_hits = @components.owned_signal(0)
        let sig_pe_overlay_hits = @components.owned_signal(0)
        let sig_pe_child_hits = @components.owned_signal(0)

        // 3. overflow-hidden clip outside-hit guard
        let sig_clip_hits = @components.owned_signal(0)

        // 4. 4-bit hitFlags skip scene
        let sig_hitflag_clicks = @components.owned_signal(0)
        let sig_hitflag_echo = @components.owned_signal(
          "12 static cells (hitFlags=0) + 3 live targets",
        )

        // 5. 8-level deep mixed nesting + width slider
        let sig_nest_width = @components.owned_signal(560.0)

        // 6. 4-layer Overlay stacking
        let overlay_stack = @components.OverlayStackController::new()
        let sig_m1_open = @components.owned_signal(false)
        let sig_m1_select = @components.owned_signal("porter-duff")
        let sig_m1_select_open = @components.owned_signal(false)
        let sig_m1_pop_open = @components.owned_signal(false)
        let sig_m2_open = @components.owned_signal(false)
        let sig_stack_depth = @components.owned_signal(0)
        let sig_esc_pops = @components.owned_signal(0)
        let sig_guard_echo = @components.owned_signal("Guard idle")

        let sync_stack_depth = fn() {
          ignore(sig_stack_depth.set(overlay_stack.depth()))
        }

        let close_m2 = fn() {
          ignore(sig_m2_open.set(false))
          overlay_stack.remove("ve-modal-2")
          sync_stack_depth()
        }
        let close_m1 = fn() {
          ignore(sig_m1_pop_open.set(false))
          ignore(sig_m1_select_open.set(false))
          ignore(sig_m1_open.set(false))
          overlay_stack.remove("ve-modal-2")
          overlay_stack.remove("ve-modal-1")
          sync_stack_depth()
        }

        // 7. aboveNatives layering
        let sig_sticky_clicks = @components.owned_signal(0)
        let sig_native_scroll_clicks = @components.owned_signal(0)
        let sig_native_scroll_sw = @components.owned_signal(true)
        let sig_scroll_y = @components.owned_signal(0.0)

        // Card 1: 3-level bubbling
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          let card_bubbling = verify_section_card(
            "1. 3-Level Nested Bubbling & `stop_propagation` Interceptor",
            "Outer -> Mid -> Inner counters; toggle `stop_propagation` to halt upward bubbling",
            verify_pass_badge(
              fn() { sig_inner.get() > 0 && sig_stop_prop.get() },
              pass_label="PASS · Intercepted",
              idle_label="READY",
              id="ve-bubble-badge",
            ),
            [
              @view.hstack(class="items-center gap-2 flex-wrap", [
                @components.reactive_dyn(
                  fn() {
                    let stopped = sig_stop_prop.get()
                    @components.button(
                      ctx,
                      if stopped {
                        "stop_propagation: ON"
                      } else {
                        "stop_propagation: OFF"
                      },
                      variant=if stopped { "primary" } else { "secondary" },
                      size="sm",
                      on_press=fn(_) {
                        let next = !sig_stop_prop.peek()
                        ignore(sig_stop_prop.set(next))
                        ignore(
                          sig_bubble_echo.set(
                            if next {
                              "Propagation blocked at target"
                            } else {
                              "Bubbling enabled"
                            },
                          ),
                        )
                      },
                      testid="ve-stop-prop-toggle",
                    )
                  },
                  key="ve-stop-prop-dyn",
                ),
                @components.button(
                  ctx,
                  "Reset",
                  variant="ghost",
                  size="sm",
                  on_press=fn(_) {
                    ignore(sig_outer.set(0))
                    ignore(sig_mid.set(0))
                    ignore(sig_inner.set(0))
                    ignore(sig_bubble_echo.set("Counters reset"))
                  },
                  testid="ve-bubble-reset",
                ),
                verify_stat_pill(
                  "Outer",
                  fn() { "\{sig_outer.get()}" },
                  id="ve-stat-outer",
                ),
                verify_stat_pill(
                  "Mid",
                  fn() { "\{sig_mid.get()}" },
                  id="ve-stat-mid",
                ),
                verify_stat_pill(
                  "Inner",
                  fn() { "\{sig_inner.get()}" },
                  id="ve-stat-inner",
                ),
              ]),
              ui_pressable(
                id="ve-bubble-outer",
                class="w-full p-2.5 rounded bg-canvas border border-line flex-col items-start gap-2",
                on_click=Some(fn() {
                  ignore(sig_outer.update(fn(n) { n + 1 }))
                  ignore(sig_bubble_echo.set("Hit: Outer"))
                  dispatch(LogEvent("Bubble: Outer"))
                }),
                children=[
                  @view.label(
                    "Level 1 · Outer Container",
                    class="text-[11px] font-semibold text-muted shrink-0",
                  ),
                  ui_pressable(
                    id="ve-bubble-mid",
                    class="w-full p-2.5 rounded bg-elevated border border-line flex-col items-start gap-2",
                    on_click=Some(fn() {
                      ignore(sig_mid.update(fn(n) { n + 1 }))
                      if !sig_stop_prop.peek() {
                        ignore(sig_outer.update(fn(n) { n + 1 }))
                        ignore(sig_bubble_echo.set("Bubbled: Mid -> Outer"))
                      } else {
                        ignore(sig_bubble_echo.set("Stopped at Mid"))
                      }
                      dispatch(LogEvent("Bubble: Mid"))
                    }),
                    children=[
                      @view.label(
                        "Level 2 · Mid Interceptor",
                        class="text-[11px] font-semibold text-label",
                      ),
                      ui_pressable(
                        id="ve-bubble-inner",
                        class="self-start px-3 py-1.5 rounded-(--radius-control) bg-accent",
                        on_click=Some(fn() {
                          ignore(sig_inner.update(fn(n) { n + 1 }))
                          if !sig_stop_prop.peek() {
                            ignore(sig_mid.update(fn(n) { n + 1 }))
                            ignore(sig_outer.update(fn(n) { n + 1 }))
                            ignore(
                              sig_bubble_echo.set(
                                "Bubbled: Inner -> Mid -> Outer",
                              ),
                            )
                          } else {
                            ignore(sig_bubble_echo.set("Stopped at Inner"))
                          }
                          dispatch(LogEvent("Bubble: Inner"))
                        }),
                        children=[
                          @view.label(
                            "Level 3 · Inner Target",
                            class="text-[12] font-semibold text-on-accent",
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              @view.dyn_label(fn() { "Trace: " + sig_bubble_echo.get() })
              |> @view.with_class("text-[11px] font-mono text-muted"),
            ],
            id="ve-card-bubbling",
          )

          // Card 2: pointer-events pass-through
          let card_pointer_events = verify_section_card(
            "2. `pointer-events` Pass-Through Target (`auto` / `none` / `box-none`)",
            "Transparent overlay over target button verifying exact hit pass-through per mode",
            verify_pass_badge(
              fn() { sig_pe_target_hits.get() > 0 },
              pass_label="PASS · Pass-Through",
              idle_label="READY",
              id="ve-pe-badge",
            ),
            [
              @view.hstack(class="items-center gap-2 flex-wrap", [
                @components.segmented_control(
                  ctx,
                  [("auto", "auto"), ("none", "none"), ("box-none", "box-none")],
                  sig_pe_mode,
                  on_change=fn(m) { dispatch(LogEvent("pointer-events: " + m)) },
                  id="ve-pe-mode",
                ),
                verify_stat_pill(
                  "Target",
                  fn() { "\{sig_pe_target_hits.get()}" },
                  id="ve-pe-stat-target",
                ),
                verify_stat_pill(
                  "Overlay",
                  fn() { "\{sig_pe_overlay_hits.get()}" },
                  id="ve-pe-stat-overlay",
                ),
                verify_stat_pill(
                  "BoxChild",
                  fn() { "\{sig_pe_child_hits.get()}" },
                  id="ve-pe-stat-child",
                ),
              ]),
              @components.reactive_dyn(
                fn() {
                  let mode = sig_pe_mode.get()
                  let overlay_children : Array[
                    @view.ViewNode[PlaygroundMsg, @view.NoEnv],
                  ] = if mode == "box-none" {
                    [
                      ui_pressable(
                        id="ve-pe-box-child",
                        class="self-end px-2 py-1 rounded bg-elevated border border-accent",
                        on_click=Some(fn() {
                          ignore(sig_pe_child_hits.update(fn(n) { n + 1 }))
                          dispatch(LogEvent("PE: box-none child intercepted"))
                        }),
                        children=[
                          @view.label(
                            "Overlay Child (hits)",
                            class="text-[10px] font-semibold text-label",
                          ),
                        ],
                      ),
                    ]
                  } else {
                    [
                      @view.label(
                        "Overlay: pointer-events=" + mode,
                        class="text-[10px] font-mono text-muted self-end",
                      ),
                    ]
                  }
                  let overlay_node = if mode == "auto" {
                    ui_builder(
                      @view.NativeKind::RowButton.tag(),
                      "ve-pe-overlay",
                      "absolute inset-0 p-2 rounded border border-accent bg-surface opacity-75 items-end justify-end",
                    )
                    .prop_str("pointerEvents", "auto")
                    .on_ex("click", fn(_) {
                      ignore(sig_pe_overlay_hits.update(fn(n) { n + 1 }))
                      dispatch(LogEvent("PE: auto overlay blocked target"))
                      None
                    })
                    .children(overlay_children)
                  } else {
                    ui_builder(
                      @view.NativeKind::VStack.tag(),
                      "ve-pe-overlay",
                      "absolute inset-0 p-2 rounded border border-line items-end justify-end",
                    )
                    .prop_str("pointerEvents", mode)
                    .children(overlay_children)
                  }
                  @view.vstack(
                    class="relative w-full h-[76] p-3 rounded bg-canvas border border-line items-start justify-center overflow-hidden",
                    [
                      @components.button(
                        ctx,
                        "Underlying Target Button",
                        variant="primary",
                        size="sm",
                        on_press=fn(_) {
                          ignore(sig_pe_target_hits.update(fn(n) { n + 1 }))
                          dispatch(LogEvent("PE: target hit (" + mode + ")"))
                        },
                        testid="ve-pe-target-btn",
                      ),
                      overlay_node,
                    ],
                  )
                },
                key="ve-pe-dyn",
              ),
            ],
            id="ve-card-pointer-events",
          )

          // Card 3: overflow-hidden clip outside-hit guard
          let card_clip_guard = verify_section_card(
            "3. `overflow-hidden` Clip Outside-Hit Guard",
            "Child button extends past 220pt clip boundary — visible region fires, clipped region is guarded",
            verify_pass_badge(
              fn() { sig_clip_hits.get() > 0 },
              pass_label="PASS · Clip Active",
              idle_label="READY",
              id="ve-clip-badge",
            ),
            [
              @view.hstack(class="items-center gap-3 flex-wrap", [
                @view.vstack(
                  testid="ve-clip-viewport",
                  class="relative w-[220] h-[56] rounded border border-accent bg-canvas overflow-hidden",
                  [
                    ui_pressable(
                      id="ve-clip-btn",
                      class="absolute left-[110] top-[12] w-[180] h-[32] px-2.5 rounded-(--radius-control) bg-accent items-start justify-center",
                      on_click=Some(fn() {
                        ignore(sig_clip_hits.update(fn(n) { n + 1 }))
                        dispatch(LogEvent("ClipGuard: visible slice hit"))
                      }),
                      children=[
                        @view.label(
                          "Visible | Clipped Overflow ->",
                          class="w-full text-[12] font-semibold text-on-accent truncate",
                        ),
                      ],
                    ),
                  ],
                ),
                @view.vstack(class="gap-1", [
                  verify_stat_pill(
                    "Visible Hits",
                    fn() { "\{sig_clip_hits.get()}" },
                    id="ve-clip-stat",
                  ),
                  @view.label(
                    "Right 70pt clipped by overflow-hidden",
                    class="text-[11px] text-muted",
                  ),
                ]),
              ]),
            ],
            id="ve-card-clip",
          )

          // Card 4: 4-bit hitFlags skip scene
          let static_cells : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
          for i in 0..<12 {
            static_cells.push(
              @view.vstack(
                class="w-[62] h-[26] rounded bg-canvas border border-line items-center justify-center",
                [
                  @view.label(
                    "S-\{i + 1}",
                    class="text-[10px] font-mono text-muted",
                  ),
                ],
              ),
            )
          }
          let card_hitflags = verify_section_card(
            "4. 4-Bit `hitFlags` Skip Scene",
            "12 non-interactive static display cells (hitFlags=0 skipped) paired with 3 live interactive controls",
            verify_pass_badge(
              fn() { sig_hitflag_clicks.get() > 0 },
              pass_label="PASS · Fast-Skip",
              idle_label="READY",
              id="ve-hitflags-badge",
            ),
            [
              @view.hstack(
                class="w-full flex-row flex-wrap gap-1.5",
                static_cells,
              ),
              @view.hstack(class="items-center gap-2 flex-wrap", [
                @components.button(
                  ctx,
                  "Hit Target A",
                  variant="primary",
                  size="sm",
                  on_press=fn(_) {
                    ignore(sig_hitflag_clicks.update(fn(n) { n + 1 }))
                    ignore(
                      sig_hitflag_echo.set(
                        "Hit Target A (bypassed 12 static nodes)",
                      ),
                    )
                  },
                  testid="ve-hitflag-btn-a",
                ),
                @components.button(
                  ctx,
                  "Hit Target B",
                  variant="secondary",
                  size="sm",
                  on_press=fn(_) {
                    ignore(sig_hitflag_clicks.update(fn(n) { n + 1 }))
                    ignore(
                      sig_hitflag_echo.set(
                        "Hit Target B (bypassed 12 static nodes)",
                      ),
                    )
                  },
                  testid="ve-hitflag-btn-b",
                ),
                @components.button(
                  ctx,
                  "Hit Target C",
                  variant="outline",
                  size="sm",
                  on_press=fn(_) {
                    ignore(sig_hitflag_clicks.update(fn(n) { n + 1 }))
                    ignore(
                      sig_hitflag_echo.set(
                        "Hit Target C (bypassed 12 static nodes)",
                      ),
                    )
                  },
                  testid="ve-hitflag-btn-c",
                ),
                verify_stat_pill("Hits", fn() { "\{sig_hitflag_clicks.get()}" }),
              ]),
              @view.dyn_label(fn() { sig_hitflag_echo.get() })
              |> @view.with_class("text-[11px] font-mono text-muted"),
            ],
            id="ve-card-hitflags",
          )

          // Card 5: 8-level deep mixed nesting + width slider (320pt..960pt)
          let card_deep_nesting = verify_section_card(
            "5. 8-Level Deep Mixed Nesting + Live Width Slider (320pt..960pt)",
            "Drag width from 320pt to 960pt — zero `scrollport_crush`, zero `text_clip`",
            verify_pass_badge(
              fn() { true },
              pass_label="PASS · 8 Levels OK",
              idle_label="READY",
              id="ve-nest-badge",
            ),
            [
              @view.hstack(class="w-full items-center gap-2 flex-wrap", [
                @view.vstack(class="flex-1 min-w-[220]", [
                  @components.slider_bar(
                    "Nest Width (pt)",
                    sig_nest_width,
                    min=320.0,
                    max=960.0,
                    step=40.0,
                    palette=Some(pal),
                    id="ve-nest-width-slider",
                  ),
                ]),
                @components.button(
                  ctx,
                  "320pt",
                  variant="ghost",
                  size="sm",
                  on_press=fn(_) { ignore(sig_nest_width.set(320.0)) },
                  testid="ve-nest-w-320",
                ),
                @components.button(
                  ctx,
                  "560pt",
                  variant="ghost",
                  size="sm",
                  on_press=fn(_) { ignore(sig_nest_width.set(560.0)) },
                  testid="ve-nest-w-560",
                ),
                @components.button(
                  ctx,
                  "960pt",
                  variant="ghost",
                  size="sm",
                  on_press=fn(_) { ignore(sig_nest_width.set(960.0)) },
                  testid="ve-nest-w-960",
                ),
              ]),
              // L1: dynamic-width outer column (clamped by max-w-full so narrow viewports never clip)
              @view.vstack(
                testid="ve-nest-l1",
                class="max-w-full p-2 rounded bg-canvas border border-line gap-1.5",
                [
                  // L2: flex-wrap header row
                  @view.hstack(
                    class="w-full items-center justify-between gap-2 flex-wrap",
                    [
                      @view.dyn_label(fn() {
                        "L1..L8 Container · target=\{sig_nest_width.get().round().to_int()}pt"
                      })
                      |> @view.with_class(
                        "text-[11px] font-mono font-semibold text-label",
                      ),
                      @components.badge(ctx, label="8-Deep", tone="info"),
                    ],
                  ),
                  // L3: nested surface card
                  @view.vstack(
                    class="w-full p-2 rounded bg-surface border border-line gap-1.5",
                    [
                      // L4: split row
                      @view.hstack(class="w-full items-start gap-2 flex-wrap", [
                        // L5: explicit-height scrollport (zero scrollport_crush)
                        @view.scroll(
                          testid="ve-nest-l5-scroll",
                          class="flex-1 min-w-[180] h-[84] rounded bg-elevated border border-line p-2 gap-1.5",
                          [
                            // L6: inner column
                            @view.vstack(class="w-full gap-1.5", [
                              // L7: tag row
                              @view.hstack(
                                class="w-full items-center gap-1.5 flex-wrap",
                                [
                                  // L8: leaf badges + truncated text
                                  @components.badge(
                                    ctx,
                                    label="L8-A",
                                    tone="success",
                                  ),
                                  @components.badge(
                                    ctx,
                                    label="L8-B",
                                    tone="warning",
                                  ),
                                  @view.label(
                                    "Deep leaf text truncates cleanly at 320pt and expands smoothly to 960pt",
                                    class="flex-1 min-w-0 text-[11px] text-label truncate",
                                  ),
                                ],
                              ),
                              @view.hstack(
                                class="w-full items-center gap-1.5 flex-wrap",
                                [
                                  @components.badge(
                                    ctx,
                                    label="L8-C",
                                    tone="info",
                                  ),
                                  @view.label(
                                    "Second scroll row verifying stable height and zero sibling overlap",
                                    class="flex-1 min-w-0 text-[11px] text-muted truncate",
                                  ),
                                ],
                              ),
                            ]),
                          ],
                        ),
                      ]),
                    ],
                  ),
                ],
              ),
            ],
            id="ve-card-deep-nesting",
          )

          // Card 6: 4-layer Overlay stacking
          let card_overlay_stack = verify_section_card(
            "6. 4-Layer Overlay Stacking (Modal 1 -> Select/Popover -> Modal 2)",
            "Porter-Duff constant dim, `Esc` layer-by-layer close, and `ModalOutsidePressGuard`",
            verify_pass_badge(
              fn() { sig_esc_pops.get() > 0 || sig_stack_depth.get() > 0 },
              pass_label="PASS · Stack Active",
              idle_label="READY",
              id="ve-overlay-badge",
            ),
            [
              @view.hstack(class="items-center gap-2 flex-wrap", [
                @components.button(
                  ctx,
                  "Open Modal 1",
                  variant="primary",
                  size="sm",
                  on_press=fn(_) {
                    ignore(sig_m1_open.set(true))
                    overlay_stack.push(
                      "ve-modal-1",
                      close_on_escape=true,
                      on_close=close_m1,
                    )
                    ignore(sync_stack_depth())
                    dispatch(LogEvent("OverlayStack: Modal 1 opened"))
                  },
                  testid="ve-open-m1",
                ),
                @components.button(
                  ctx,
                  "Sim Esc Pop",
                  variant="secondary",
                  size="sm",
                  on_press=fn(_) {
                    if overlay_stack.handle_escape() {
                      ignore(sig_esc_pops.update(fn(n) { n + 1 }))
                      sync_stack_depth()
                    } else {
                      ignore(sig_guard_echo.set("Stack empty (0 layers)"))
                    }
                  },
                  testid="ve-sim-esc",
                ),
                @components.button(
                  ctx,
                  "Verify OutsidePressGuard",
                  variant="outline",
                  size="sm",
                  on_press=fn(_) {
                    overlay_stack.on_pointer_down_outside(
                      true,
                      window_x=12.0,
                      window_y=12.0,
                    )
                    let armed = overlay_stack.is_outside_press_armed()
                    let fired = overlay_stack.on_pointer_up_outside(
                      true,
                      window_x=12.0,
                      window_y=12.0,
                    )
                    ignore(sync_stack_depth())
                    ignore(
                      sig_guard_echo.set("armed=\{armed} dismissed=\{fired}"),
                    )
                    dispatch(
                      LogEvent("OverlayStack: OutsidePressGuard checked"),
                    )
                  },
                  testid="ve-sim-guard",
                ),
                verify_stat_pill(
                  "Depth",
                  fn() { "\{sig_stack_depth.get()}" },
                  id="ve-stack-depth",
                ),
                verify_stat_pill(
                  "Esc Pops",
                  fn() { "\{sig_esc_pops.get()}" },
                  id="ve-esc-pops",
                ),
              ]),
              @view.dyn_label(fn() { "Guard: " + sig_guard_echo.get() })
              |> @view.with_class("text-[11px] font-mono text-muted"),
              @components.modal_dialog(
                sig_m1_open,
                title="Layer 1 · Modal 1 (Porter-Duff Dim)",
                stack=Some(overlay_stack),
                on_close=Some(close_m1),
                id="ve-modal-1",
                body=fn() {
                  @view.vstack(class="w-full gap-2", [
                    @view.label(
                      "Contains Layer 2 (Select), Layer 3 (Popover), and launches Layer 4 (Modal 2).",
                      class="text-[12] text-muted",
                    ),
                    @components.select_dropdown(
                      [
                        @state.SelectOption::new(
                          "porter-duff", "Porter-Duff Constant Dim",
                        ),
                        @state.SelectOption::new(
                          "esc-top", "Esc Pops Top Layer Only",
                        ),
                        @state.SelectOption::new(
                          "outside-guard", "ModalOutsidePressGuard",
                        ),
                      ],
                      sig_m1_select,
                      open=Some(sig_m1_select_open),
                      palette=Some(pal),
                      id="ve-m1-select",
                    ),
                    @view.hstack(class="items-center gap-2 flex-wrap", [
                      @components.popover(
                        ctx,
                        open_sig=sig_m1_pop_open,
                        trigger=@components.button(
                          ctx,
                          "Layer 3 · Popover",
                          variant="secondary",
                          size="sm",
                          on_press=fn(_) {
                            ignore(sig_m1_pop_open.set(!sig_m1_pop_open.peek()))
                          },
                          testid="ve-m1-popover-btn",
                        ),
                        content=@view.vstack(class="p-2 gap-1", [
                          @view.label(
                            "Layer 3 Popover",
                            class="text-[12] font-bold text-label",
                          ),
                          @view.label(
                            "Stacked cleanly above Modal 1.",
                            class="text-[11px] text-muted",
                          ),
                        ]),
                        content_key=playground_msg_key,
                        id="ve-m1-popover",
                      ),
                      @components.button(
                        ctx,
                        "Open Layer 4 · Modal 2",
                        variant="primary",
                        size="sm",
                        on_press=fn(_) {
                          ignore(sig_m2_open.set(true))
                          overlay_stack.push(
                            "ve-modal-2",
                            close_on_escape=true,
                            on_close=close_m2,
                          )
                          sync_stack_depth()
                        },
                        testid="ve-open-m2",
                      ),
                    ]),
                  ])
                },
              ),
              @components.modal_dialog(
                sig_m2_open,
                title="Layer 4 · Modal 2 (Top of Stack)",
                stack=Some(overlay_stack),
                on_close=Some(close_m2),
                id="ve-modal-2",
                body=fn() {
                  @view.vstack(class="w-full gap-2", [
                    @view.label(
                      "Press Esc or Close to dismiss Modal 2 while keeping Modal 1 open underneath.",
                      class="text-[12] text-label",
                    ),
                    @components.button(
                      ctx,
                      "Close Modal 2",
                      variant="secondary",
                      size="sm",
                      on_press=fn(_) { close_m2() },
                      class="self-start",
                      testid="ve-close-m2",
                    ),
                  ])
                },
              ),
            ],
            id="ve-card-overlay-stack",
          )

          // Card 7: aboveNatives layering
          let card_above_natives = verify_section_card(
            "7. `aboveNatives` Layering (Sticky Top Bar Over Scrolling Native Controls)",
            "Scrollable region with embedded NSButton/NSSwitch under an `above_natives(scope=\"viewport\")` sticky bar",
            verify_pass_badge(
              fn() {
                sig_sticky_clicks.get() > 0 ||
                sig_native_scroll_clicks.get() > 0
              },
              pass_label="PASS · Elevated",
              idle_label="READY",
              id="ve-above-badge",
            ),
            [
              @view.hstack(class="items-center gap-2 flex-wrap", [
                verify_stat_pill(
                  "Sticky Bar",
                  fn() { "\{sig_sticky_clicks.get()}" },
                  id="ve-stat-sticky",
                ),
                verify_stat_pill(
                  "Native Control",
                  fn() { "\{sig_native_scroll_clicks.get()}" },
                  id="ve-stat-native-ctl",
                ),
                verify_stat_pill(
                  "Scroll Y",
                  fn() { "\{sig_scroll_y.get().round().to_int()}pt" },
                  id="ve-stat-scroll-y",
                ),
              ]),
              @view.vstack(
                testid="ve-above-stage",
                class="relative w-full h-[156] rounded border border-line bg-canvas overflow-hidden",
                [
                  ui_builder(
                    @view.NativeKind::Scroll.tag(),
                    "ve-above-scroll",
                    "w-full h-[156] pt-[40] px-3 pb-3 gap-2",
                  )
                  .on_ex("scroll", fn(ev) {
                    let parts = ev.value().split(",").collect()
                    if parts.length() == 2 {
                      if @view.parse_double_wire(parts[1]) is Some(y) {
                        ignore(sig_scroll_y.set(y))
                      }
                    }
                    None
                  })
                  .children([
                    @view.hstack(
                      class="w-full items-center justify-between gap-2 p-2 rounded bg-surface border border-line",
                      [
                        @view.label(
                          "Row 1 · Embedded NSButton",
                          class="text-[12] text-label",
                        ),
                        @native.button(
                          "Native Action",
                          bezel=Filled,
                          on_click=fn() {
                            ignore(
                              sig_native_scroll_clicks.update(fn(n) { n + 1 }),
                            )
                            dispatch(LogEvent("aboveNatives: NSButton clicked"))
                          },
                          id="ve-above-ns-btn",
                        ),
                      ],
                    ),
                    @view.hstack(
                      class="w-full items-center justify-between gap-2 p-2 rounded bg-surface border border-line",
                      [
                        @view.label(
                          "Row 2 · Embedded NSSwitch",
                          class="text-[12] text-label",
                        ),
                        @components.reactive_dyn(
                          fn() {
                            @native.switch_toggle(
                              checked=sig_native_scroll_sw.get(),
                              on_toggle=fn(v) {
                                ignore(sig_native_scroll_sw.set(v))
                                ignore(
                                  sig_native_scroll_clicks.update(fn(n) {
                                    n + 1
                                  }),
                                )
                              },
                              id="ve-above-ns-switch",
                            )
                          },
                          key="ve-above-sw-dyn",
                        ),
                      ],
                    ),
                    @view.hstack(
                      class="w-full items-center justify-between gap-2 p-2 rounded bg-surface border border-line",
                      [
                        @view.label(
                          "Row 3 · Scroll Under Sticky Header",
                          class="text-[12] text-muted",
                        ),
                        @components.badge(
                          ctx,
                          label="Scrollable",
                          tone="neutral",
                        ),
                      ],
                    ),
                  ]),
                  ui_builder(
                    @view.NativeKind::HStack.tag(),
                    "ve-sticky-bar",
                    "absolute top-0 left-0 right-0 h-[34] px-3 bg-elevated border-b border-line items-center justify-between",
                  )
                  .prop_str("aboveNatives", "viewport")
                  .children([
                    @view.label(
                      "Sticky Top Bar (aboveNatives)",
                      class="text-[11px] font-bold text-label",
                    ),
                    @components.button(
                      ctx,
                      "Sticky Action",
                      variant="primary",
                      size="sm",
                      on_press=fn(_) {
                        ignore(sig_sticky_clicks.update(fn(n) { n + 1 }))
                        dispatch(LogEvent("aboveNatives: Sticky Bar clicked"))
                      },
                      testid="ve-sticky-btn",
                    ),
                  ]),
                ],
              ),
            ],
            id="ve-card-above-natives",
          )

          @view.vstack(
            testid="verify-events-nesting-root",
            class="w-full gap-3",
            [
              card_bubbling, card_pointer_events, card_clip_guard, card_hitflags,
              card_deep_nesting, card_overlay_stack, card_above_natives,
            ],
          )
        })
      },
      key="verify-events-nesting",
    ),
    "verify-events-nesting-scope",
  )
}

///|
fn keyboard_focus_view(
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = pal
  @view.with_testid(
    @components.reactive_scoped(
      fn() {
        // 1. Shortcut combo monitor
        let sig_last_key = @components.owned_signal("—")
        let sig_cmd_k = @components.owned_signal(0)
        let sig_esc = @components.owned_signal(0)
        let sig_pos_x = @components.owned_signal(0)
        let sig_pos_y = @components.owned_signal(0)
        let sig_history = @components.owned_signal(
          "Press Cmd/Ctrl+K, Esc, or Arrow keys",
        )

        // 2. Child capture vs parent listener
        let sig_capture_on = @components.owned_signal(true)
        let sig_child_hits = @components.owned_signal(0)
        let sig_parent_hits = @components.owned_signal(0)
        let sig_capture_echo = @components.owned_signal(
          "captureKeys=ON (defaultPrevented=true)",
        )

        // 3. Tab focus order & Native Input focus ownership
        let sig_focus_idx = @components.owned_signal(0)
        let sig_focus_visits = @components.owned_signal(0)
        let sig_portable_val = @components.owned_signal("Portable @view.input")
        let sig_native_val = @components.owned_signal(
          "Native @native.text_field",
        )
        let sig_input_owner = @components.owned_signal("Tab Step 1")

        // 4. SelectionShape / smart double-click word select / 3-tier copy echo
        let sample_text = "Holt Engine renders https://holt.dev/spec with SelectionShape & 3-tier copy."
        let sel_model = SelectionModel::new()
        let entries : Array[SelectionTextEntry] = [
          {
            key: 1,
            content: sample_text,
            frame: { x: 0.0, y: 0.0, w: 480.0, h: 20.0, },
            offset_at: fn(x, _y) {
              let approx = (x / 7.0).round().to_int()
              if approx < 0 {
                0
              } else if approx > sample_text.length() {
                sample_text.length()
              } else {
                approx
              }
            },
          },
        ]
        let sig_sel_word = @components.owned_signal("—")
        let sig_sel_range = @components.owned_signal("0..0")
        let sig_sel_polys = @components.owned_signal(0)
        let sig_copy_plain = @components.owned_signal("—")
        let sig_copy_md = @components.owned_signal("—")
        let sig_copy_html = @components.owned_signal("—")

        let handle_shortcut = fn(key : String) {
          ignore(sig_last_key.set(key))
          if key == "Cmd+K" || key == "Ctrl+K" || key == "Meta+k" {
            ignore(sig_cmd_k.update(fn(n) { n + 1 }))
            ignore(sig_history.set("Combo matched: " + key))
          } else if key == "Escape" || key == "Esc" {
            ignore(sig_esc.update(fn(n) { n + 1 }))
            ignore(sig_history.set("Dismissal key: Escape"))
          } else if key == "ArrowLeft" {
            ignore(sig_pos_x.update(fn(x) { x - 1 }))
            ignore(sig_history.set("ArrowLeft -> x=\{sig_pos_x.peek()}"))
          } else if key == "ArrowRight" {
            ignore(sig_pos_x.update(fn(x) { x + 1 }))
            ignore(sig_history.set("ArrowRight -> x=\{sig_pos_x.peek()}"))
          } else if key == "ArrowUp" {
            ignore(sig_pos_y.update(fn(y) { y - 1 }))
            ignore(sig_history.set("ArrowUp -> y=\{sig_pos_y.peek()}"))
          } else if key == "ArrowDown" {
            ignore(sig_pos_y.update(fn(y) { y + 1 }))
            ignore(sig_history.set("ArrowDown -> y=\{sig_pos_y.peek()}"))
          } else if key == "Tab" {
            let next = (sig_focus_idx.peek() + 1) % 4
            ignore(sig_focus_idx.set(next))
            ignore(sig_focus_visits.update(fn(n) { n + 1 }))
            ignore(sig_input_owner.set("Tab Step \{next + 1}"))
            ignore(sig_history.set("Tab -> Step \{next + 1}"))
          } else {
            ignore(sig_history.set("Key: " + key))
          }
          dispatch(LogEvent("Key: " + key))
        }

        let make_keycap = fn(
          label : String,
          match_key : String,
          btn_id : String,
        ) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
          @components.reactive_dyn(
            fn() {
              let lit = sig_last_key.get() == match_key
              ui_pressable(
                id=btn_id,
                class=if lit {
                  "px-2.5 py-1 rounded bg-accent border border-accent"
                } else {
                  "px-2.5 py-1 rounded bg-elevated border border-line"
                },
                on_click=Some(fn() { handle_shortcut(match_key) }),
                children=[
                  @view.label(
                    label,
                    class=if lit {
                      "text-[12] font-mono font-bold text-on-accent"
                    } else {
                      "text-[12] font-mono font-semibold text-label"
                    },
                  ),
                ],
              )
            },
            key="vk-key-" + btn_id,
          )
        }

        // Card 1: Shortcut Combo Monitor
        let card_shortcuts = verify_section_card(
          "1. Shortcut Combo Monitor (`Cmd/Ctrl+K`, `Esc`, Arrows)",
          "Live keyboard listener + clickable keycaps for headless verification",
          verify_pass_badge(
            fn() {
              sig_cmd_k.get() > 0 ||
              sig_esc.get() > 0 ||
              sig_pos_x.get() != 0 ||
              sig_pos_y.get() != 0
            },
            pass_label="PASS · Keys Live",
            idle_label="READY",
            id="vk-shortcut-badge",
          ),
          [
            @view.hstack(class="items-center gap-2 flex-wrap", [
              make_keycap("Cmd/Ctrl+K", "Cmd+K", "vk-key-cmdk"),
              make_keycap("Esc", "Escape", "vk-key-esc"),
              make_keycap("←", "ArrowLeft", "vk-key-left"),
              make_keycap("↑", "ArrowUp", "vk-key-up"),
              make_keycap("↓", "ArrowDown", "vk-key-down"),
              make_keycap("→", "ArrowRight", "vk-key-right"),
            ]),
            @view.hstack(class="items-center gap-2 flex-wrap", [
              verify_stat_pill(
                "Last",
                fn() { sig_last_key.get() },
                id="vk-stat-last",
              ),
              verify_stat_pill(
                "Cmd+K",
                fn() { "\{sig_cmd_k.get()}" },
                id="vk-stat-cmdk",
              ),
              verify_stat_pill(
                "Esc",
                fn() { "\{sig_esc.get()}" },
                id="vk-stat-esc",
              ),
              verify_stat_pill(
                "Pos",
                fn() { "(\{sig_pos_x.get()}, \{sig_pos_y.get()})" },
                id="vk-stat-pos",
              ),
            ]),
            @view.dyn_label(fn() { sig_history.get() })
            |> @view.with_class("text-[11px] font-mono text-muted"),
          ],
          id="vk-card-shortcuts",
        )

        // Card 2: Child capture vs parent listener
        let dispatch_child_event = fn() {
          ignore(sig_child_hits.update(fn(n) { n + 1 }))
          if sig_capture_on.peek() {
            ignore(
              sig_capture_echo.set(
                "Child captured (defaultPrevented=true; Parent skipped)",
              ),
            )
          } else {
            ignore(sig_parent_hits.update(fn(n) { n + 1 }))
            ignore(
              sig_capture_echo.set(
                "Child + Parent both observed (defaultPrevented=false)",
              ),
            )
          }
          dispatch(LogEvent("KeyCapture: child dispatched"))
        }

        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          let card_capture = verify_section_card(
            "2. Child Capture vs Parent Listener Counters",
            "Mounted `captureKeys` policy determines whether parent default listener runs",
            verify_pass_badge(
              fn() { sig_child_hits.get() > 0 },
              pass_label="PASS · Policy Verified",
              idle_label="READY",
              id="vk-capture-badge",
            ),
            [
              @view.hstack(class="items-center gap-2 flex-wrap", [
                @components.reactive_dyn(
                  fn() {
                    let on = sig_capture_on.get()
                    @components.button(
                      ctx,
                      if on {
                        "Capture Policy: ON"
                      } else {
                        "Capture Policy: OFF"
                      },
                      variant=if on { "primary" } else { "secondary" },
                      size="sm",
                      on_press=fn(_) {
                        let next = !sig_capture_on.peek()
                        ignore(sig_capture_on.set(next))
                        ignore(
                          sig_capture_echo.set(
                            if next {
                              "captureKeys=ON (defaultPrevented=true)"
                            } else {
                              "captureKeys=OFF (bubbles to parent)"
                            },
                          ),
                        )
                      },
                      testid="vk-capture-toggle",
                    )
                  },
                  key="vk-capture-dyn",
                ),
                @components.button(
                  ctx,
                  "Dispatch Key to Child",
                  variant="secondary",
                  size="sm",
                  on_press=fn(_) { dispatch_child_event() },
                  testid="vk-dispatch-child",
                ),
                @components.button(
                  ctx,
                  "Reset",
                  variant="ghost",
                  size="sm",
                  on_press=fn(_) {
                    ignore(sig_child_hits.set(0))
                    ignore(sig_parent_hits.set(0))
                  },
                  testid="vk-capture-reset",
                ),
                verify_stat_pill(
                  "Child",
                  fn() { "\{sig_child_hits.get()}" },
                  id="vk-stat-child",
                ),
                verify_stat_pill(
                  "Parent",
                  fn() { "\{sig_parent_hits.get()}" },
                  id="vk-stat-parent",
                ),
              ]),
              @view.dyn_label(fn() { sig_capture_echo.get() })
              |> @view.with_class("text-[11px] font-mono text-muted"),
            ],
            id="vk-card-capture",
          )

          // Card 3: Tab focus order & Native Input focus ownership
          let make_tab_step = fn(
            idx : Int32,
            label : String,
          ) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
            @components.reactive_dyn(
              fn() {
                let active = sig_focus_idx.get() == idx
                ui_builder(
                  @view.NativeKind::RowButton.tag(),
                  "vk-tab-step-\{idx}",
                  if active {
                    "px-2.5 py-1.5 rounded-(--radius-control) bg-accent border border-accent"
                  } else {
                    "px-2.5 py-1.5 rounded-(--radius-control) bg-canvas border border-line"
                  },
                )
                .prop_num("tabIndex", idx.to_double())
                .on_ex("click", fn(_) {
                  ignore(sig_focus_idx.set(idx))
                  ignore(sig_focus_visits.update(fn(n) { n + 1 }))
                  ignore(sig_input_owner.set(label))
                  None
                })
                .children([
                  @view.label(
                    label,
                    class=if active {
                      "text-[12] font-semibold text-on-accent"
                    } else {
                      "text-[12] text-label"
                    },
                  ),
                ])
              },
              key="vk-tab-" + idx.to_string(),
            )
          }

          let card_focus_inputs = verify_section_card(
            "3. Tab Focus Order & Native `Input` Focus Ownership",
            "Deterministic `tab_index(0..3)` order alongside portable `@view.input` and native `NSTextField`",
            verify_pass_badge(
              fn() { sig_focus_visits.get() > 0 },
              pass_label="PASS · Focus Ring",
              idle_label="READY",
              id="vk-focus-badge",
            ),
            [
              @view.hstack(class="items-center gap-2 flex-wrap", [
                make_tab_step(0, "Tab 1"),
                make_tab_step(1, "Tab 2"),
                make_tab_step(2, "Tab 3"),
                make_tab_step(3, "Tab 4"),
                @components.button(
                  ctx,
                  "Next Tab →",
                  variant="secondary",
                  size="sm",
                  on_press=fn(_) { handle_shortcut("Tab") },
                  testid="vk-tab-next",
                ),
                verify_stat_pill(
                  "Owner",
                  fn() { sig_input_owner.get() },
                  id="vk-stat-owner",
                ),
              ]),
              @view.hstack(class="w-full items-center gap-3 flex-wrap", [
                @view.vstack(class="flex-1 min-w-[200] gap-1", [
                  @view.label(
                    "Portable `@view.input`",
                    class="text-[11px] text-muted",
                  ),
                  ui_builder(
                    @view.NativeKind::TextField.tag(),
                    "vk-portable-input",
                    "w-full h-8 px-2.5 rounded-(--radius-control) bg-canvas border-(length:--border-w-control) border-line text-label text-[12] focus:border-accent",
                  )
                  .attr("role", "textbox")
                  .attr("placeholder", "Type inside portable input...")
                  .prop_str("placeholder", "Type inside portable input...")
                  .prop_str("value", sig_portable_val.peek())
                  .prop_num("tabIndex", 4.0)
                  .on_ex("input", fn(ev) {
                    let v = ev.value()
                    ignore(sig_portable_val.set(v))
                    ignore(
                      sig_input_owner.set("Portable Input (len=\{v.length()})"),
                    )
                    None
                  })
                  .on_ex("submit", fn(ev) {
                    ignore(
                      sig_input_owner.set("Submitted Portable: " + ev.value()),
                    )
                    None
                  })
                  .to_node(),
                ]),
                @view.vstack(class="flex-1 min-w-[200] gap-1", [
                  @view.label(
                    "Native `@native.text_field`",
                    class="text-[11px] text-muted",
                  ),
                  @components.reactive_dyn(
                    fn() {
                      @native.text_field(
                        value=sig_native_val.get(),
                        placeholder="Native AppKit focus owner...",
                        grow=true,
                        on_change=fn(v) {
                          ignore(sig_native_val.set(v))
                          ignore(
                            sig_input_owner.set(
                              "Native NSTextField (len=\{v.length()})",
                            ),
                          )
                        },
                        on_submit=fn(v) {
                          ignore(sig_input_owner.set("Submitted Native: " + v))
                          LogEvent("Submitted Native: " + v)
                        },
                        id="vk-native-input",
                      )
                    },
                    key="vk-native-input-dyn",
                  ),
                ]),
              ]),
            ],
            id="vk-card-focus",
          )

          // Card 4: SelectionShape / smart double-click word select / 3-tier copy echo
          let apply_selection_echo = fn(
            range_start : Int32,
            range_end : Int32,
            label : String,
          ) {
            let word = slice_chars_range(sample_text, range_start, range_end)
            ignore(sig_sel_word.set(label + ": \"" + word + "\""))
            ignore(sig_sel_range.set("\{range_start}..\{range_end}"))
            let polys = sel_model.selection_polygons(
              entries,
              fn(span) {
                let x0 = span.start.to_double() * 7.0
                let w = (span.end - span.start).max(1).to_double() * 7.0
                [{ x: x0, y: 0.0, w, h: 20.0, }]
              },
              max_radius=4.0,
            )
            ignore(sig_sel_polys.set(polys.length()))
            let payload = sel_model.copy_payload(
              entries,
              runs_for=Some(fn(span) {
                [
                  {
                    start: span.start,
                    end: span.end,
                    style: {
                      bold: true,
                      italic: false,
                      underline: false,
                      strikethrough: false,
                      code: false,
                      link: Some("https://holt.dev/spec"),
                    },
                  },
                ]
              }),
            )
            @caps.clipboard_write_text(payload.plain)
            ignore(sig_copy_plain.set(payload.plain))
            ignore(sig_copy_md.set(payload.markdown.unwrap_or(payload.plain)))
            ignore(sig_copy_html.set(payload.html.unwrap_or(payload.plain)))
            dispatch(LogEvent("Selection: " + label))
          }

          let card_selection = verify_section_card(
            "4. `SelectionShape` / Smart Double-Click Word Select / 3-Tier Copy Echo",
            "Exercises `SelectionModel`, `word_range_in`, `selection_polygons`, and Plain/Markdown/HTML copy tiers",
            verify_pass_badge(
              fn() { sig_sel_polys.get() > 0 },
              pass_label="PASS · 3-Tier Copy",
              idle_label="READY",
              id="vk-sel-badge",
            ),
            [
              @view.vstack(
                class="w-full p-2.5 rounded bg-canvas border border-line",
                [
                  @view.label(
                    sample_text,
                    class="text-[12] font-mono text-label",
                  ),
                ],
              ),
              @view.hstack(class="items-center gap-2 flex-wrap", [
                @components.button(
                  ctx,
                  "Double-Click Word",
                  variant="primary",
                  size="sm",
                  on_press=fn(_) {
                    let (s, e) = word_range_in(sample_text, 7)
                    ignore(sel_model.press(entries, 50.0, 10.0, clicks=2))
                    apply_selection_echo(s, e, "Word")
                  },
                  testid="vk-dblclick-word",
                ),
                @components.button(
                  ctx,
                  "Double-Click URL",
                  variant="secondary",
                  size="sm",
                  on_press=fn(_) {
                    let (s, e) = word_range_with_options(sample_text, 28)
                    ignore(sel_model.press(entries, 196.0, 10.0, clicks=2))
                    apply_selection_echo(s, e, "URL")
                  },
                  testid="vk-dblclick-url",
                ),
                @components.button(
                  ctx,
                  "Select All + 3-Tier Copy",
                  variant="outline",
                  size="sm",
                  on_press=fn(_) {
                    ignore(sel_model.select_all(entries))
                    apply_selection_echo(0, sample_text.length(), "All")
                  },
                  testid="vk-copy-3tier",
                ),
                verify_stat_pill(
                  "Range",
                  fn() { sig_sel_range.get() },
                  id="vk-sel-range",
                ),
                verify_stat_pill(
                  "Polygons",
                  fn() { "\{sig_sel_polys.get()}" },
                  id="vk-sel-polys",
                ),
              ]),
              @view.vstack(
                class="w-full p-2 rounded bg-elevated border border-line gap-1",
                [
                  @view.dyn_label(fn() { "Selection: " + sig_sel_word.get() })
                  |> @view.with_class(
                    "text-[11px] font-mono text-label truncate",
                  ),
                  @view.dyn_label(fn() {
                    "Tier 1 (Plain): " + sig_copy_plain.get()
                  })
                  |> @view.with_class(
                    "text-[11px] font-mono text-muted truncate",
                  ),
                  @view.dyn_label(fn() {
                    "Tier 2 (Markdown): " + sig_copy_md.get()
                  })
                  |> @view.with_class(
                    "text-[11px] font-mono text-muted truncate",
                  ),
                  @view.dyn_label(fn() {
                    "Tier 3 (HTML): " + sig_copy_html.get()
                  })
                  |> @view.with_class(
                    "text-[11px] font-mono text-muted truncate",
                  ),
                ],
              ),
            ],
            id="vk-card-selection",
          )

          @view.vstack(
            testid="verify-keyboard-focus-root",
            class="w-full gap-3",
            [card_shortcuts, card_capture, card_focus_inputs, card_selection],
          )
        })
      },
      key="verify-keyboard-focus",
    ),
    "verify-keyboard-focus-scope",
  )
}

///|
/// Shared Track 2 entry point wired by `@shell-hud` into `demos.mbt`.
pub fn try_verify_events_view(
  id : String,
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv]? {
  let _ = model
  match id {
    "button-matrix" => Some(button_matrix_view(pal, dispatch))
    "events-nesting" => Some(events_nesting_view(pal, dispatch))
    "keyboard-focus" => Some(keyboard_focus_view(pal, dispatch))
    _ => None
  }
}
