///|
/// Specimen demo builders for the 10 styled core components (`sheet_panel`,
/// `alert_dialog`, `secure_field`, `number_input`, `collapsible`, `carousel`,
/// `avatar_group`, `link_view`, `aspect_ratio_box`, `menubar`).

///|
pub fn try_core_extra_view(
  id : String,
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv]? {
  let _ = pal
  match id {
    "sheet-panel" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @view.vstack(class="gap-2.5 items-start self-start", [
            @view.hstack(class="items-center gap-2 flex-wrap", [
              @components.button(
                ctx,
                "Open Right Sheet",
                variant="primary",
                size="sm",
                on_press=fn(_) {
                  ignore(model.sig_sheet_side.set(@components.SheetSide::Right))
                  ignore(model.sig_sheet_open.set(true))
                  dispatch(LogEvent("Sheet: open right"))
                },
                testid="demo-sheet-right-btn",
              ),
              @components.button(
                ctx,
                "Open Left Sheet",
                variant="secondary",
                size="sm",
                on_press=fn(_) {
                  ignore(model.sig_sheet_side.set(@components.SheetSide::Left))
                  ignore(model.sig_sheet_open.set(true))
                  dispatch(LogEvent("Sheet: open left"))
                },
                testid="demo-sheet-left-btn",
              ),
              @components.button(
                ctx,
                "Open Bottom Sheet",
                variant="outline",
                size="sm",
                on_press=fn(_) {
                  ignore(
                    model.sig_sheet_side.set(@components.SheetSide::Bottom),
                  )
                  ignore(model.sig_sheet_open.set(true))
                  dispatch(LogEvent("Sheet: open bottom"))
                },
                testid="demo-sheet-bottom-btn",
              ),
            ]),
            @components.reactive_dyn(
              fn() {
                let side = model.sig_sheet_side.get()
                let side_label = match side {
                  Left => "Left"
                  Right => "Right"
                  Bottom => "Bottom"
                }
                @components.sheet_panel(
                  model.sig_sheet_open,
                  title="Inspector (\{side_label})",
                  side~,
                  on_close=Some(fn() { dispatch(LogEvent("Sheet: closed")) }),
                  body=fn() {
                    @view.vstack(class="w-full gap-2", [
                      @view.label(
                        "Edge drawer anchored to \{side_label} with backdrop dismiss.",
                        class="text-[12] text-muted",
                      ),
                      @components.button(
                        ctx,
                        "Done",
                        size="sm",
                        variant="primary",
                        on_press=fn(_) {
                          ignore(model.sig_sheet_open.set(false))
                        },
                        testid="demo-sheet-done",
                      ),
                    ])
                  },
                  id="demo-sheet-panel",
                )
              },
              key="demo-sheet-host",
            ),
          ])
        }),
      )
    "alert-dialog" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @view.vstack(class="gap-2.5 items-start self-start", [
            @components.button(
              ctx,
              "Delete Project...",
              variant="destructive",
              size="sm",
              on_press=fn(_) {
                ignore(model.sig_alert_open.set(true))
                dispatch(LogEvent("AlertDialog: open"))
              },
              testid="demo-alert-dialog-btn",
            ),
            @components.alert_dialog(
              ctx,
              open=model.sig_alert_open,
              title="Delete project?",
              description="This permanently removes all snapshots and cannot be undone.",
              confirm_label="Delete Forever",
              cancel_label="Cancel",
              destructive=true,
              on_confirm=fn(_) { dispatch(LogEvent("AlertDialog: confirmed")) },
              on_cancel=fn(_) { dispatch(LogEvent("AlertDialog: cancelled")) },
              id="demo-alert-dialog",
            ),
          ])
        }),
      )
    "secure-field" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @view.vstack(class="gap-2.5 items-start self-start", [
            @components.secure_field(
              ctx,
              model.sig_secure_val,
              label="API Secret",
              placeholder="Enter secret token...",
              on_change=fn(v) {
                dispatch(LogEvent("SecureField: \{v.length()} chars"))
              },
              id="demo-secure-field",
            ),
            @view.dyn_label(fn() {
              "Length: \{model.sig_secure_val.get().length()} chars"
            })
            |> @view.with_class("text-[12] font-mono text-muted"),
          ])
        }),
      )
    "number-input" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {

          // Label above the stepper (not beside it) so − / value / + keep their intrinsic widths.
          @view.vstack(class="gap-2.5 items-start self-start min-w-0", [
            @view.label(
              "Worker Pool (0–100, step 5)",
              class="text-[12] font-semibold text-label",
            ),
            @view.hstack(class="items-center shrink-0 self-start", [
              @components.number_input(
                ctx,
                model.sig_number_val,
                min=Some(0.0),
                max=Some(100.0),
                step=5.0,
                label="",
                on_change=fn(v) {
                  dispatch(
                    LogEvent(
                      "NumberInput: \{@components.format_number_text(v)}",
                    ),
                  )
                },
                id="demo-number-input",
              ),
            ]),
            @view.dyn_label(fn() {
              "Clamped value: \{@components.format_number_text(model.sig_number_val.get())}"
            })
            |> @view.with_class("text-[12] font-mono text-muted"),
          ])
        }),
      )
    "collapsible" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @components.collapsible(
            ctx,
            "Build Diagnostics",
            open=model.sig_collapsible_open,
            content=@view.vstack(class="w-full gap-1", [
              @view.label(
                "Target: native + js (zero FFI leaks)",
                class="text-[12] text-label",
              ),
              @view.label(
                "Soak invariant: topo_slots Δ0, unowned_live_signals == 0",
                class="text-[12] font-mono text-muted",
              ),
            ]),
            subtitle="Click to toggle details",
            on_change=fn(b, _) {
              dispatch(
                LogEvent(
                  if b {
                    "Collapsible: open"
                  } else {
                    "Collapsible: closed"
                  },
                ),
              )
            },
            id="demo-collapsible",
            content_key=playground_msg_key,
          )
        }),
      )
    "carousel" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @components.carousel(
            ctx,
            [
              @view.vstack(class="w-full gap-1", [
                @view.label(
                  "Slide 1 · Reactive Graph",
                  class="text-sm font-bold text-label",
                ),
                @view.label(
                  "Fine-grained signals with automatic owner disposal.",
                  class="text-[12] text-muted",
                ),
              ]),
              @view.vstack(class="w-full gap-1", [
                @view.label(
                  "Slide 2 · Taffy Layout",
                  class="text-sm font-bold text-label",
                ),
                @view.label(
                  "Deterministic Flexbox & Grid layout across native and JS.",
                  class="text-[12] text-muted",
                ),
              ]),
              @view.vstack(class="w-full gap-1", [
                @view.label(
                  "Slide 3 · Design Systems",
                  class="text-sm font-bold text-label",
                ),
                @view.label(
                  "Live Default, Shadcn, and 8-bit token themes.",
                  class="text-[12] text-muted",
                ),
              ]),
            ],
            active_index=model.sig_carousel_idx,
            looping=true,
            show_dots=true,
            on_change=fn(i, _) {
              dispatch(LogEvent("Carousel: slide \{i + 1}"))
            },
            id="demo-carousel",
            content_key=playground_msg_key,
          )
        }),
      )
    "avatar-group" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @view.hstack(class="items-center gap-4 flex-wrap", [
            @components.avatar_group(
              ctx,
              items=[
                ("AL", "#3b82f6"),
                ("BK", "#10b981"),
                ("CM", "#8b5cf6"),
                ("DN", "#f59e0b"),
                ("EV", "#ef4444"),
              ],
              max_visible=3,
              size=34.0,
              testid="demo-avatar-group",
            ),
            @view.label(
              "5 members (max 3 visible)",
              class="text-[12] text-muted",
            ),
          ])
        }),
      )
    "link-view" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @view.hstack(class="items-center gap-3 flex-wrap", [
            @components.link_view(
              ctx,
              "Inline Guide",
              href="#guide",
              kind="inline",
              on_press=fn() { dispatch(LogEvent("Link: Inline Guide")) },
              testid="demo-link-inline",
            ),
            @components.link_view(
              ctx,
              "Settings Route",
              href="/settings",
              kind="route",
              on_press=fn() { dispatch(LogEvent("Link: Settings Route")) },
              testid="demo-link-route",
            ),
            @components.link_view(
              ctx,
              "MoonBit Docs",
              href="https://docs.moonbitlang.com",
              kind="external",
              on_press=fn() { dispatch(LogEvent("Link: MoonBit Docs")) },
              testid="demo-link-external",
            ),
            @components.link_view(
              ctx,
              "Disabled Link",
              disabled=true,
              testid="demo-link-disabled",
            ),
          ])
        }),
      )
    "aspect-ratio-box" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @view.hstack(class="items-end gap-3 flex-wrap", [
            @components.aspect_ratio_box(
              ctx,
              aspect=@components.AspectRatio::Ratio16x9,
              width=160.0,
              children=[
                @view.label(
                  "16:9",
                  class="text-[12] font-mono font-bold text-accent",
                ),
              ],
              id="demo-ar-16x9",
              content_key=playground_msg_key,
            ),
            @components.aspect_ratio_box(
              ctx,
              aspect=@components.AspectRatio::Ratio4x3,
              width=120.0,
              children=[
                @view.label(
                  "4:3",
                  class="text-[12] font-mono font-bold text-label",
                ),
              ],
              id="demo-ar-4x3",
              content_key=playground_msg_key,
            ),
            @components.aspect_ratio_box(
              ctx,
              aspect=@components.AspectRatio::Ratio1x1,
              width=80.0,
              children=[
                @view.label(
                  "1:1",
                  class="text-[12] font-mono font-bold text-muted",
                ),
              ],
              id="demo-ar-1x1",
              content_key=playground_msg_key,
            ),
          ])
        }),
      )
    "menubar" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @components.menu_bar(
            ctx,
            [
              @components.MenubarMenu::new("file", "File", [
                @components.menu_item("new", "New Tab", shortcut="Cmd+T", on_select=fn() {
                  dispatch(LogEvent("Menubar: File > New Tab"))
                }),
                @components.menu_item("save", "Save", shortcut="Cmd+S", on_select=fn() {
                  dispatch(LogEvent("Menubar: File > Save"))
                }),
                @components.menu_separator(),
                @components.menu_item(
                  "close",
                  "Close Window",
                  shortcut="Cmd+W",
                  on_select=fn() { dispatch(LogEvent("Menubar: File > Close")) },
                ),
              ]),
              @components.MenubarMenu::new("edit", "Edit", [
                @components.menu_item("undo", "Undo", shortcut="Cmd+Z", on_select=fn() {
                  dispatch(LogEvent("Menubar: Edit > Undo"))
                }),
                @components.menu_item("copy", "Copy", shortcut="Cmd+C", on_select=fn() {
                  dispatch(LogEvent("Menubar: Edit > Copy"))
                }),
              ]),
              @components.MenubarMenu::new("view", "View", [
                @components.menu_item("zoom-in", "Zoom In", shortcut="Cmd++", on_select=fn() {
                  dispatch(LogEvent("Menubar: View > Zoom In"))
                }),
                @components.menu_item(
                  "hud",
                  "Toggle HUD",
                  checked=model.hud_visible,
                  on_select=fn() { dispatch(ToggleHud) },
                ),
              ]),
            ],
            active_menu=model.sig_menubar_active,
            id="demo-menubar",
            on_select=fn(item_id, _) {
              match item_id {
                "new" => dispatch(LogEvent("Menubar: File > New Tab"))
                "save" => dispatch(LogEvent("Menubar: File > Save"))
                "close" => dispatch(LogEvent("Menubar: File > Close"))
                "undo" => dispatch(LogEvent("Menubar: Edit > Undo"))
                "copy" => dispatch(LogEvent("Menubar: Edit > Copy"))
                "zoom-in" => dispatch(LogEvent("Menubar: View > Zoom In"))
                "hud" => dispatch(ToggleHud)
                _ => ()
              }
            },
          )
        }),
      )
    "emoji-picker" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @view.vstack(class="w-full gap-3", [
            @components.emoji_picker(
              ctx,
              selected=model.sig_emoji_selected,
              on_select=fn(glyph) {
                dispatch(LogEvent("EmojiPicker: " + glyph))
              },
              id="demo-emoji-picker",
            ),
            @view.hstack(
              class="items-center gap-2 self-start px-2.5 py-1.5 rounded-(--radius-control) border border-input bg-field",
              [
                @view.label(
                  "Selected",
                  class="text-[11] font-semibold text-muted tracking-wide uppercase",
                ),
                @view.dyn_label(
                  fn() { model.sig_emoji_selected.get() },
                  testid="demo-emoji-selected",
                )
                |> @view.with_class("text-[15] leading-none"),
              ],
            ),
          ])
        }),
      )
    "terminal-view" =>
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @components.terminal_view(
            ctx,
            model.sig_terminal_lines,
            title="Holt Build Shell",
            prompt="$",
            placeholder="Try: help, status, clear",
            on_command=fn(cmd, _) {
              dispatch(LogEvent("Terminal: " + cmd))
              let reply = if cmd == "help" {
                @components.TerminalLine::new(
                  "commands: help | status | clear | <any text>",
                  tone=Info,
                )
              } else if cmd == "status" {
                @components.TerminalLine::new(
                  "ok: native+js healthy, 0 leaks",
                  tone=Success,
                )
              } else {
                @components.TerminalLine::new("echo: " + cmd, tone=Dim)
              }
              ignore(
                model.sig_terminal_lines.update(fn(prev) {
                  @components.append_terminal_line(prev, reply)
                }),
              )
            },
            on_clear=fn(_) { dispatch(LogEvent("Terminal: cleared")) },
            id="demo-terminal-view",
          )
        }),
      )
    _ => None
  }
}

///|
/// Switch specimens (SwitchDemo). Dedicated card page.
pub fn switch_demo_page(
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
    "Switch",
    "Boolean switch, checkbox, and radio companions",
    [
      gallery_card(
        "Switch",
        "Interactive boolean toggle",
        [embed("switch")],
        id="switch-card-switch",
        hug=true,
      ),
      gallery_card(
        "Checkbox",
        "Multi-selection checkbox",
        [embed("checkbox")],
        id="switch-card-checkbox",
        hug=true,
      ),
      gallery_card(
        "Radio",
        "Exclusive radio group",
        [embed("radio")],
        id="switch-card-radio",
        hug=true,
      ),
      gallery_card(
        "Toggle group",
        "Chip toolbar toggles",
        [embed("toggle-group")],
        id="switch-card-toggle",
        hug=true,
      ),
    ],
    id="switch-demo-page",
  )
}
