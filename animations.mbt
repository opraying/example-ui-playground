///|
/// Wave 11 Motion Showcase — 4 real-time, 120fps Core Animation / MotionOps pages:
/// - `motion-springs`: Live 5-spring race (`snappy` / `bouncy` / `gentle` / `smooth` / `interactive`),
///   timing curve race (`ease-linear` / `ease-in` / `ease-out` / `ease-in-out`), surface morph,
///   and live Tailwind `animate-*` loops.
/// - `motion-presence`: Real `.presence_enter()` / `.presence_exit(pop_layout=true)` cards and
///   live toast stack with `Fade` / `Grow` / `Pop` / `Slide` effects.
/// - `motion-layout`: Real FLIP layout reorder & expand/collapse (`.layout_id` + `.layout_motion`)
///   and spring-driven sliding tab indicator.
/// - `motion-gestures`: Live pointer drag with instant tracking + bouncy spring snap-back on
///   release, plus tactile press/hover spring micro-interactions.

///|
priv struct SpringLane {
  name : String
  label : String
  feel : String
  ease_cls : String
  pill_cls : String
}

///|
fn spring_lanes() -> Array[SpringLane] {
  [
    {
      name: "snappy",
      label: "Snappy",
      feel: "Crisp · small controls & toggles",
      ease_cls: "ease-spring-snappy",
      pill_cls: "bg-accent",
    },
    {
      name: "bouncy",
      label: "Bouncy",
      feel: "Playful overshoot · emphasis & badges",
      ease_cls: "ease-spring-bouncy",
      pill_cls: "bg-emerald-500",
    },
    {
      name: "gentle",
      label: "Gentle",
      feel: "Calm critically-damped · large panels",
      ease_cls: "ease-spring-gentle",
      pill_cls: "bg-sky-500",
    },
    {
      name: "smooth",
      label: "Smooth",
      feel: "Balanced · general-purpose motion",
      ease_cls: "ease-spring-smooth",
      pill_cls: "bg-amber-500",
    },
    {
      name: "interactive",
      label: "Interactive",
      feel: "Ultra-fast · gesture follow & handoff",
      ease_cls: "ease-spring-interactive",
      pill_cls: "bg-rose-500",
    },
  ]
}

///|
fn motion_fmt_1d(v : Double) -> String {
  let neg = v < 0.0
  let mag = (v.abs() * 10.0).round().to_int()
  let whole = mag / 10
  let frac = mag % 10
  let prefix = if neg && mag > 0 { "-" } else { "" }
  "\{prefix}\{whole}.\{frac}"
}

///|
/// 1. `motion-springs`: Real 120fps spring race, timing curve race, surface morph, and `animate-*`.
fn verify_motion_springs_view(
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.reactive_scoped(
    fn() {
      let lanes = spring_lanes()
      let sig_spring_right = @components.owned_signal(false)
      let sig_timing_right = @components.owned_signal(false)
      let sig_timing_dur = @components.owned_signal("duration-500")
      let sig_shape_pill = @components.owned_signal(false)
      let sig_css_anim_on = @components.owned_signal(true)
      let sig_css_restart = @components.owned_signal(0)
      let sig_roller_val = @components.owned_signal(1024)
      let sig_scrub_pct = @components.owned_signal(0.35)

      let toggle_spring_race = fn() {
        let next = !sig_spring_right.peek()
        ignore(sig_spring_right.set(next))
        dispatch(
          LogEvent(
            "Spring Race -> \{if next { "Right (220px)" } else { "Left (0px)" }}",
          ),
        )
      }

      let toggle_timing_race = fn() {
        let next = !sig_timing_right.peek()
        ignore(sig_timing_right.set(next))
        dispatch(
          LogEvent(
            "Timing Race (\{sig_timing_dur.peek()}) -> \{if next { "Right" } else { "Left" }}",
          ),
        )
      }

      let timing_lanes : Array[(String, String, String)] = [
        ("Linear", "ease-linear", "Constant speed"),
        ("Ease In", "ease-in", "Accelerate out"),
        ("Ease Out", "ease-out", "Decelerate in (UI default)"),
        ("Ease In-Out", "ease-in-out", "Symmetric S-curve"),
      ]

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        @view.vstack(testid="verify-motion-springs", class="w-full gap-3", [
          ve_card(
            "Spring Presets Race (Live 120fps Core Animation)",
            "Click the button (or tap any lane) to launch all 5 physical springs simultaneously. Click again mid-flight to feel smooth interruption.",
            "Live Springs",
            [
              @view.hstack(
                class="w-full items-center justify-between gap-2 flex-wrap",
                [
                  @components.button(
                    ctx,
                    "Race All 5 Springs (Left ↔ Right)",
                    size="sm",
                    variant="primary",
                    on_press=fn(_) { toggle_spring_race() },
                    testid="motion-springs-flip",
                  ),
                  @view.dyn_label(
                    fn() {
                      if sig_spring_right.get() {
                        "Target: Right (220px) · click again to reverse mid-flight"
                      } else {
                        "Target: Left (0px) · click to launch all 5 springs"
                      }
                    },
                    testid="motion-springs-readout",
                  )
                  |> @view.with_class("text-[12] text-muted"),
                ],
              ),
              @view.vstack(
                class="w-full gap-2",
                lanes.map(fn(lane) {
                  ui_pressable(
                    id="motion-lane-" + lane.name,
                    class="w-full items-center gap-3 rounded-(--radius-control) bg-canvas border border-line px-3 py-2",
                    on_click=Some(toggle_spring_race),
                    children=[
                      @view.vstack(class="w-[180] shrink-0 gap-0.5", [
                        @view.label(
                          lane.label,
                          class="text-[12] font-bold text-label",
                        ),
                        @view.label(lane.feel, class="text-[11px] text-muted"),
                      ]),
                      @view.vstack(
                        class="w-[292] h-[34] rounded-full bg-surface border border-line px-1.5 items-center flex-row",
                        [
                          @view.vstack(
                            testid="motion-pill-" + lane.name,
                            class="w-[56] h-[22] rounded-full " + lane.pill_cls,
                            [],
                          )
                          |> @view.bind_class(fn() {
                            let pos = if sig_spring_right.get() {
                              "translate-x-[220px]"
                            } else {
                              "translate-x-0"
                            }
                            "w-[56] h-[22] rounded-full transition-transform " +
                            lane.ease_cls +
                            " " +
                            lane.pill_cls +
                            " " +
                            pos
                          }),
                        ],
                      ),
                    ],
                  )
                }),
              ),
            ],
            id="ve-card-motion-presets",
          ),
          ve_card(
            "Surface Morph, Shadow & Tailwind animate-* Loops",
            "Live CornerRadius / BorderWidth / BorderColor / Scale / Shadow spring morph alongside native animate-spin, animate-pulse, animate-bounce, animate-ping (phase-synced & auto-paused when inactive).",
            "Live Native",
            [
              @view.hstack(class="w-full items-center gap-2 flex-wrap", [
                @components.button(
                  ctx,
                  "Morph Shape, Border & Shadow",
                  size="sm",
                  variant="primary",
                  on_press=fn(_) {
                    let next = !sig_shape_pill.peek()
                    ignore(sig_shape_pill.set(next))
                    dispatch(
                      LogEvent("Motion shape & shadow morph: pill=\{next}"),
                    )
                  },
                  testid="motion-shape-morph-toggle",
                ),
                @components.button(
                  ctx,
                  "Pause / Resume Loops",
                  size="sm",
                  variant="secondary",
                  on_press=fn(_) {
                    let next = !sig_css_anim_on.peek()
                    ignore(sig_css_anim_on.set(next))
                    dispatch(LogEvent("Motion animate-*: active=\{next}"))
                  },
                  testid="motion-css-anim-toggle",
                ),
                @components.button(
                  ctx,
                  "Restart Loops",
                  size="sm",
                  variant="secondary",
                  on_press=fn(_) {
                    let next = sig_css_restart.peek() + 1
                    ignore(sig_css_restart.set(next))
                    dispatch(LogEvent("Motion animate-* restart=\{next}"))
                  },
                  testid="motion-css-anim-restart",
                ),
              ]),
              @view.hstack(
                class="w-full items-center justify-between gap-4 flex-wrap py-1.5 px-1",
                [
                  @view.hstack(class="items-center gap-4", [
                    @view.vstack(class="items-center gap-2", [
                      ui_builder(
                        @view.NativeKind::VStack.tag(),
                        "motion-demo-spin",
                        "w-[26] h-[26] rounded-[6px] border-[2px] border-accent bg-accent/20 animate-spin",
                      )
                      .dyn_attr("ui_prop:motionRestart", fn() {
                        sig_css_restart.get().to_string()
                      })
                      .children([])
                      |> @view.bind_class(fn() {
                        let anim = if sig_css_anim_on.get() {
                          "animate-spin"
                        } else {
                          "animate-none"
                        }
                        "w-[26] h-[26] rounded-[6px] border-[2px] border-accent bg-accent/20 " +
                        anim
                      }),
                      @view.label(
                        "spin",
                        class="text-[10px] font-mono text-muted",
                      ),
                    ]),
                    @view.vstack(class="items-center gap-1", [
                      ui_builder(
                        @view.NativeKind::VStack.tag(),
                        "motion-demo-pulse",
                        "w-[26] h-[26] rounded-full bg-accent animate-pulse",
                      )
                      .dyn_attr("ui_prop:motionRestart", fn() {
                        sig_css_restart.get().to_string()
                      })
                      .children([])
                      |> @view.bind_class(fn() {
                        let anim = if sig_css_anim_on.get() {
                          "animate-pulse"
                        } else {
                          "animate-none"
                        }
                        "w-[26] h-[26] rounded-full bg-accent " + anim
                      }),
                      @view.label(
                        "pulse",
                        class="text-[10px] font-mono text-muted",
                      ),
                    ]),
                    @view.vstack(class="items-center gap-1", [
                      ui_builder(
                        @view.NativeKind::VStack.tag(),
                        "motion-demo-bounce",
                        "w-[26] h-[26] rounded-full bg-emerald-500 animate-bounce",
                      )
                      .dyn_attr("ui_prop:motionRestart", fn() {
                        sig_css_restart.get().to_string()
                      })
                      .children([])
                      |> @view.bind_class(fn() {
                        let anim = if sig_css_anim_on.get() {
                          "animate-bounce"
                        } else {
                          "animate-none"
                        }
                        "w-[26] h-[26] rounded-full bg-emerald-500 " + anim
                      }),
                      @view.label(
                        "bounce",
                        class="text-[10px] font-mono text-muted",
                      ),
                    ]),
                    @view.vstack(class="items-center gap-1", [
                      ui_builder(
                        @view.NativeKind::VStack.tag(),
                        "motion-demo-ping",
                        "w-[20] h-[20] rounded-full bg-amber-500 animate-ping",
                      )
                      .dyn_attr("ui_prop:motionRestart", fn() {
                        sig_css_restart.get().to_string()
                      })
                      .children([])
                      |> @view.bind_class(fn() {
                        let anim = if sig_css_anim_on.get() {
                          "animate-ping"
                        } else {
                          "animate-none"
                        }
                        "w-[20] h-[20] rounded-full bg-amber-500 " + anim
                      }),
                      @view.label(
                        "ping",
                        class="text-[10px] font-mono text-muted",
                      ),
                    ]),
                  ]),
                  ui_pressable(
                    id="motion-demo-morph-card",
                    class="h-[48] px-5 rounded-[6px] border-[1px] border-line bg-surface shadow-sm items-center justify-center transition-all ease-spring-bouncy flex-col",
                    on_click=Some(fn() {
                      ignore(sig_shape_pill.set(!sig_shape_pill.peek()))
                    }),
                    children=[
                      @view.dyn_label(fn() {
                        if sig_shape_pill.get() {
                          "Pill · r=24 · border=3px · shadow-2xl · 1.05x"
                        } else {
                          "Card · r=6 · border=1px · shadow-sm · 1.00x"
                        }
                      })
                      |> @view.with_class("text-[12] font-mono text-label"),
                    ],
                  )
                  |> @view.bind_class(fn() {
                    if sig_shape_pill.get() {
                      "h-[48] px-5 rounded-[24px] border-[3px] border-accent bg-accent/15 shadow-2xl scale-105 items-center justify-center transition-all ease-spring-bouncy"
                    } else {
                      "h-[48] px-5 rounded-[6px] border-[1px] border-line bg-surface shadow-sm scale-100 items-center justify-center transition-all ease-spring-bouncy"
                    }
                  }),
                ],
              ),
              @view.hstack(
                class="w-full items-center justify-between gap-3 flex-wrap pt-1 border-t border-line",
                [
                  @view.hstack(class="items-center gap-2", [
                    @components.number_roller(
                      ctx,
                      sig_roller_val,
                      prefix="$",
                      id="motion-demo-roller",
                    ),
                    @components.button(
                      ctx,
                      "+125",
                      size="sm",
                      variant="secondary",
                      on_press=fn(_) {
                        ignore(sig_roller_val.set(sig_roller_val.peek() + 125))
                      },
                      testid="motion-roller-inc",
                    ),
                    @components.button(
                      ctx,
                      "-42",
                      size="sm",
                      variant="secondary",
                      on_press=fn(_) {
                        ignore(
                          sig_roller_val.set(
                            (sig_roller_val.peek() - 42).max(0),
                          ),
                        )
                      },
                      testid="motion-roller-dec",
                    ),
                  ]),
                  @view.hstack(class="items-center gap-2", [
                    @view.dyn_label(fn() {
                      let pct = (sig_scrub_pct.get() * 100.0).round().to_int()
                      "Scrub \{pct}%"
                    })
                    |> @view.with_class("text-[11px] font-mono text-muted"),
                    @components.button(
                      ctx,
                      "0%",
                      size="sm",
                      variant="secondary",
                      on_press=fn(_) { ignore(sig_scrub_pct.set(0.0)) },
                      testid="motion-scrub-0",
                    ),
                    @components.button(
                      ctx,
                      "50%",
                      size="sm",
                      variant="secondary",
                      on_press=fn(_) { ignore(sig_scrub_pct.set(0.5)) },
                      testid="motion-scrub-50",
                    ),
                    @components.button(
                      ctx,
                      "100%",
                      size="sm",
                      variant="secondary",
                      on_press=fn(_) { ignore(sig_scrub_pct.set(1.0)) },
                      testid="motion-scrub-100",
                    ),
                    @view.vstack(
                      testid="motion-scrub-track",
                      class="w-[96] h-[14] rounded-full bg-neutral-200 dark:bg-neutral-700 border border-line overflow-hidden",
                      [
                        ui_builder(
                          @view.NativeKind::VStack.tag(),
                          "motion-scrub-fill",
                          "h-[14] rounded-full bg-accent",
                        )
                        .dyn_attr("ui_prop:motionScrubProgress", fn() {
                          sig_scrub_pct.get().to_string()
                        })
                        .children([]),
                      ],
                    ),
                  ]),
                ],
              ),
            ],
            id="ve-card-motion-css-anim",
          ),
          ve_card(
            "Timing Curves & Duration Comparison",
            "Pick a duration and launch all 4 cubic-bezier timing curves side by side to compare acceleration profiles.",
            "Timing Curves",
            [
              @view.hstack(class="w-full items-center gap-2 flex-wrap", [
                @components.button(
                  ctx,
                  "Play Timing Race",
                  size="sm",
                  variant="primary",
                  on_press=fn(_) { toggle_timing_race() },
                  testid="motion-timing-play",
                ),
                @components.reactive_dyn(fn() {
                  let cur = sig_timing_dur.get()
                  let opts : Array[(String, String, String)] = [
                    ("200ms", "duration-200", "motion-dur-200"),
                    ("300ms", "duration-300", "motion-dur-300"),
                    ("500ms", "duration-500", "motion-dur-500"),
                    ("700ms", "duration-700", "motion-dur-700"),
                  ]
                  @view.hstack(
                    class="items-center gap-1.5",
                    opts.map(fn(opt) {
                      let (label, dur_cls, bid) = opt
                      @components.button(
                        ctx,
                        label,
                        size="sm",
                        variant=if cur == dur_cls {
                          "primary"
                        } else {
                          "secondary"
                        },
                        on_press=fn(_) {
                          ignore(sig_timing_dur.set(dur_cls))
                          toggle_timing_race()
                        },
                        testid=bid,
                      )
                    }),
                  )
                }),
              ]),
              @view.vstack(
                class="w-full gap-1.5",
                timing_lanes.map(fn(tl) {
                  let (label, ease_cls, hint) = tl
                  ui_pressable(
                    class="w-full items-center gap-3 rounded-(--radius-control) bg-canvas border border-line px-3 py-1.5",
                    on_click=Some(toggle_timing_race),
                    children=[
                      @view.vstack(class="w-[180] shrink-0 gap-0.5", [
                        @view.label(
                          label,
                          class="text-[12] font-bold text-label",
                        ),
                        @view.label(hint, class="text-[11px] text-muted"),
                      ]),
                      @view.vstack(
                        class="w-[292] h-[28] rounded-full bg-surface border border-line px-1.5 items-center flex-row",
                        [
                          @view.vstack(
                            class="w-[44] h-[18] rounded-full bg-accent",
                            [],
                          )
                          |> @view.bind_class(fn() {
                            let pos = if sig_timing_right.get() {
                              "translate-x-[232px]"
                            } else {
                              "translate-x-0"
                            }
                            "w-[44] h-[18] rounded-full bg-accent transition-transform " +
                            sig_timing_dur.get() +
                            " " +
                            ease_cls +
                            " " +
                            pos
                          }),
                        ],
                      ),
                    ],
                  )
                }),
              ),
            ],
            id="ve-card-motion-timing",
          ),
        ])
      })
    },
    key="verify-motion:springs",
  )
}

///|
/// 2. `motion-presence`: Real enter / exit & retire animations (`Fade` / `Grow` / `Pop` / `Slide`)
/// plus an interactive toast stack where dismissed items retire in place while siblings glide up.
fn verify_motion_presence_view(
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.reactive_scoped(
    fn() {
      let effects : Array[String] = ["Fade", "Grow", "Pop", "Slide"]
      let sig_effect = @components.owned_signal("Pop")
      let sig_visible = @components.owned_signal(true)
      let sig_toasts = @components.owned_signal([
        "Welcome to Verx Motion", "Core Animation Retire Active",
      ])
      let sig_next_id = @components.owned_signal(3)

      let toggle_card = fn() {
        let next = !sig_visible.peek()
        ignore(sig_visible.set(next))
        dispatch(
          LogEvent(
            "Presence (\{sig_effect.peek()}): \{if next { "Enter" } else { "Retire Exit" }}",
          ),
        )
      }

      let add_toast = fn() {
        let idx = sig_next_id.peek()
        ignore(sig_next_id.set(idx + 1))
        let cur = sig_toasts.peek().copy()
        cur.push("Notification #\{idx} · click to dismiss")
        ignore(sig_toasts.set(cur))
        dispatch(LogEvent("Presence Toast added #\{idx}"))
      }

      let dismiss_toast = fn(label : String) {
        let next = sig_toasts.peek().filter(fn(item) { item != label })
        ignore(sig_toasts.set(next))
        dispatch(LogEvent("Presence Toast retired: " + label))
      }

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        @view.vstack(testid="verify-motion-presence", class="w-full gap-3", [
          ve_card(
            "Mount / Unmount with retire (Zero-Leak Exit)",
            "Choose an effect and toggle the card. On exit, the logical node unmounts immediately while the native layer finishes its exit animation.",
            "Presence",
            [
              @components.reactive_dyn(fn() {
                let active_eff = sig_effect.get()
                @view.hstack(
                  class="w-full items-center gap-1.5 flex-wrap",
                  effects.map(fn(ename) {
                    @components.button(
                      ctx,
                      ename,
                      size="sm",
                      variant=if active_eff == ename {
                        "primary"
                      } else {
                        "secondary"
                      },
                      on_press=fn(_) {
                        ignore(sig_effect.set(ename))
                        dispatch(LogEvent("Presence effect: " + ename))
                      },
                      testid="motion-presence-eff-" + ename,
                    )
                  }),
                )
              }),
              @view.hstack(class="w-full items-center gap-2 flex-wrap", [
                @components.button(
                  ctx,
                  "Show / Hide Card",
                  size="sm",
                  variant="primary",
                  on_press=fn(_) { toggle_card() },
                  testid="motion-presence-toggle",
                ),
                @view.dyn_label(
                  fn() {
                    let status = if sig_visible.get() {
                      "Mounted"
                    } else {
                      "Retired"
                    }
                    "Effect: \{sig_effect.get()} · Status: \{status}"
                  },
                  testid="motion-presence-readout",
                )
                |> @view.with_class("text-[12] text-muted"),
              ]),
              @view.vstack(
                class="w-full h-[104] rounded-(--radius-control) bg-canvas border border-line p-3 items-center justify-center overflow-hidden",
                [
                  @components.reactive_show(
                    fn() { sig_visible.get() },
                    fn() {
                      let eff = sig_effect.peek()
                      let scale_from = match eff {
                        "Grow" => 0.86
                        "Pop" => 0.78
                        _ => 1.0
                      }
                      let scale_to = match eff {
                        "Grow" => 0.88
                        "Pop" => 0.78
                        _ => 1.0
                      }
                      @view.vstack(
                        testid="motion-presence-card",
                        class="w-full rounded-(--radius-control) bg-elevated border border-accent px-4 py-3 gap-1",
                        [
                          @view.label(
                            "Live Presence Card · \{eff}",
                            class="text-sm font-bold text-label",
                          ),
                          @view.label(
                            "Click \"Show / Hide Card\" rapidly to test smooth mid-flight exit interruption.",
                            class="text-[12] text-muted",
                          ),
                        ],
                      )
                      |> @view.with_presence(
                        enter=if scale_from < 1.0 {
                          Grow(scale=scale_from)
                        } else {
                          Fade
                        },
                        exit=if scale_to < 1.0 {
                          Pop(scale=scale_to)
                        } else {
                          Fade
                        },
                        transition=@view.anim_timing(duration_ms=260.0),
                      )
                    },
                    key="motion-presence-slot",
                  ),
                ],
              ),
            ],
            id="ve-card-motion-presence",
          ),
          ve_card(
            "Interactive Toast Stack (Retire + Sibling FLIP)",
            "Add notifications and click any toast to dismiss it. Dismissed items fade/shrink in place while remaining items slide up smoothly.",
            "Live Stack",
            [
              @view.hstack(class="w-full items-center gap-2", [
                @components.button(
                  ctx,
                  "Add Notification",
                  size="sm",
                  variant="primary",
                  on_press=fn(_) { add_toast() },
                  testid="motion-presence-add-toast",
                ),
                @components.button(
                  ctx,
                  "Clear All",
                  size="sm",
                  variant="outline",
                  on_press=fn(_) {
                    ignore(sig_toasts.set([]))
                    dispatch(LogEvent("Presence Toasts cleared"))
                  },
                  testid="motion-presence-clear-toast",
                ),
              ]),
              @view.vstack(class="w-full gap-2 min-h-[48]", [
                @components.reactive_dyn(
                  fn() {
                    let out : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
                    for msg in sig_toasts.get() {
                      out.push(
                        ui_pressable(
                          class="w-full items-center justify-between rounded-(--radius-control) bg-canvas border border-line px-3 py-2",
                          on_click=Some(fn() { dismiss_toast(msg) }),
                          children=[
                            @view.label(msg, class="text-[12] text-label"),
                            @view.label(
                              "Dismiss ×",
                              class="text-[11px] font-bold text-accent",
                            ),
                          ],
                        )
                        |> @view.with_motion(@view.anim_spring(), layout=true)
                        |> @view.with_presence(
                          enter=Grow(scale=0.92),
                          exit=Pop(scale=0.90),
                          transition=@view.anim_timing(duration_ms=220.0),
                        ),
                      )
                    }
                    @view.ViewNode::fragment(out)
                  },
                  key="motion-toasts-list",
                ),
              ]),
            ],
            id="ve-card-motion-toasts",
          ),
        ])
      })
    },
    key="verify-motion:presence",
  )
}

///|
/// 3. `motion-layout`: Real FLIP reorder/expand (`.layout_id` + `.layout_motion`) and
/// spring-sliding segmented tab indicator.
fn verify_motion_layout_view(
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.reactive_scoped(
    fn() {
      let sig_order = @components.owned_signal([
        "Alpha", "Beta", "Gamma", "Delta",
      ])
      let sig_expanded = @components.owned_signal(false)
      let sig_active_tab = @components.owned_signal(0)
      let tabs : Array[String] = ["Overview", "Physics", "Presence", "Gestures"]

      let card_accent = fn(name : String) -> String {
        match name {
          "Alpha" => "border-accent bg-accent/10"
          "Beta" => "border-emerald-500 bg-emerald-500/10"
          "Gamma" => "border-amber-500 bg-amber-500/10"
          _ => "border-rose-500 bg-rose-500/10"
        }
      }

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        @view.vstack(testid="verify-motion-layout", class="w-full gap-3", [
          ve_card(
            "FLIP Layout Reorder & Expand (layout_id + layout_motion)",
            "Click Reverse or Rotate — each card flies to its new slot via real Core Animation FLIP. Click rapidly mid-flight for smooth handoff.",
            "FLIP",
            [
              @view.hstack(class="w-full items-center gap-2 flex-wrap", [
                @components.button(
                  ctx,
                  "Reverse Order",
                  size="sm",
                  variant="primary",
                  on_press=fn(_) {
                    let cur = sig_order.peek().copy()
                    cur.rev_in_place()
                    ignore(sig_order.set(cur))
                    dispatch(LogEvent("Layout FLIP: Reverse"))
                  },
                  testid="motion-layout-reverse",
                ),
                @components.button(
                  ctx,
                  "Rotate Left",
                  size="sm",
                  variant="secondary",
                  on_press=fn(_) {
                    let cur = sig_order.peek()
                    if cur.length() > 1 {
                      let next : Array[String] = []
                      for i in 1..<cur.length() {
                        next.push(cur[i])
                      }
                      next.push(cur[0])
                      ignore(sig_order.set(next))
                    }
                    dispatch(LogEvent("Layout FLIP: Rotate"))
                  },
                  testid="motion-layout-rotate",
                ),
                @components.button(
                  ctx,
                  "Toggle Expand / Collapse",
                  size="sm",
                  variant="outline",
                  on_press=fn(_) {
                    let next = !sig_expanded.peek()
                    ignore(sig_expanded.set(next))
                    dispatch(LogEvent("Layout FLIP: expanded=\{next}"))
                  },
                  testid="motion-layout-expand",
                ),
              ]),
              @view.hstack(class="w-full gap-2 flex-wrap", [
                @components.reactive_dyn(
                  fn() {
                    let out : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
                    for item in sig_order.get() {
                      out.push(
                        @view.vstack(
                          class="w-[120] rounded-(--radius-control) border px-3 py-2.5 gap-0.5 " +
                            card_accent(item),
                          [
                            @view.label(
                              item,
                              class="text-sm font-bold text-label",
                            ),
                            @view.label(
                              "FLIP Card",
                              class="text-[11px] text-muted",
                            ),
                          ],
                        )
                        |> @view.with_matched_geometry("flip-" + item)
                        |> @view.with_motion(@view.anim_spring(), layout=true),
                      )
                    }
                    @view.ViewNode::fragment(out)
                  },
                  key="motion-flip-order",
                ),
              ]),
              @view.vstack(
                testid="motion-layout-expand-box",
                class="w-full overflow-hidden rounded-(--radius-control) bg-canvas border border-line px-3 py-2 gap-0.5",
                [
                  @components.reactive_dyn(
                    fn() {
                      if (fn() { sig_expanded.get() })() {
                        (fn() {
                          @view.vstack(class="w-full gap-1", [
                            @view.label(
                              "Expanded Panel (Spring Size FLIP)",
                              class="text-[12] font-bold text-label",
                            ),
                            @view.label(
                              "Height and sibling positions animate via real layout_motion (spring, size mode).",
                              class="text-[11px] text-muted",
                            ),
                          ])
                        })()
                      } else {
                        (fn() {
                          @view.label(
                            "Collapsed Panel — click \"Toggle Expand / Collapse\"",
                            class="text-[12] text-muted",
                          )
                        })()
                      }
                    },
                    key="motion-presence-exit-banner",
                  ),
                ],
              )
              |> @view.bind_class(fn() {
                if sig_expanded.get() {
                  "w-full overflow-hidden rounded-(--radius-control) bg-canvas border border-accent p-4 gap-1.5"
                } else {
                  "w-full overflow-hidden rounded-(--radius-control) bg-canvas border border-line px-3 py-2 gap-0.5"
                }
              })
              |> @view.with_motion(@view.anim_spring(), layout=true),
            ],
            id="ve-card-motion-flip",
          ),
          ve_card(
            "Spring Sliding Tab Indicator",
            "Click any tab (or click rapidly back and forth) — the active pill glides at 120fps with ease-spring-snappy.",
            "Tab Pill",
            [
              @view.vstack(class="w-full gap-2", [
                @view.hstack(
                  class="items-center gap-1 rounded-(--radius-control) bg-canvas border border-line p-1",
                  [
                    @view.hstack(class="items-center", [
                      @components.button(
                        ctx,
                        tabs[0],
                        size="sm",
                        variant="ghost",
                        on_press=fn(_) { ignore(sig_active_tab.set(0)) },
                        testid="motion-tab-btn-0",
                      ),
                      @components.button(
                        ctx,
                        tabs[1],
                        size="sm",
                        variant="ghost",
                        on_press=fn(_) { ignore(sig_active_tab.set(1)) },
                        testid="motion-tab-btn-1",
                      ),
                      @components.button(
                        ctx,
                        tabs[2],
                        size="sm",
                        variant="ghost",
                        on_press=fn(_) { ignore(sig_active_tab.set(2)) },
                        testid="motion-tab-btn-2",
                      ),
                      @components.button(
                        ctx,
                        tabs[3],
                        size="sm",
                        variant="ghost",
                        on_press=fn(_) { ignore(sig_active_tab.set(3)) },
                        testid="motion-tab-btn-3",
                      ),
                    ]),
                  ],
                ),
                @view.vstack(
                  class="w-[368] h-[10] rounded-full bg-surface border border-line px-1 items-center flex-row",
                  [
                    @view.vstack(
                      testid="motion-tab-pill",
                      class="w-[84] h-[6] rounded-full bg-accent transition-transform ease-spring-snappy",
                      [],
                    )
                    |> @view.bind_class(fn() {
                      let pos = match sig_active_tab.get() {
                        1 => "translate-x-[90px]"
                        2 => "translate-x-[180px]"
                        3 => "translate-x-[270px]"
                        _ => "translate-x-0"
                      }
                      "w-[84] h-[6] rounded-full bg-accent transition-transform ease-spring-snappy " +
                      pos
                    }),
                  ],
                ),
                @view.dyn_label(
                  fn() {
                    let idx = sig_active_tab.get()
                    "Active tab: \{tabs[idx]} · click tabs rapidly to interrupt mid-flight"
                  },
                  testid="motion-layout-readout",
                )
                |> @view.with_class("text-[11px] font-mono text-muted"),
              ]),
            ],
            id="ve-card-motion-tabs",
          )
          |> @view.with_motion(@view.anim_spring(), layout=true),
        ])
      })
    },
    key="verify-motion:layout",
  )
}

///|
/// 4. `motion-gestures`: Real pointer drag (1:1 tracking) + automatic bouncy spring snap-back
/// on release, plus tactile spring scale micro-interactions.
fn verify_motion_gestures_view(
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.reactive_scoped(
    fn() {
      let sig_target_pos = @components.owned_signal("center")
      let sig_drag_dx = @components.owned_signal(0.0)
      let sig_dragging = @components.owned_signal(false)
      let sig_pressed = @components.owned_signal(false)
      let drag_start_x : Ref[Double] = { val: 0.0, }

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        @view.vstack(testid="verify-motion-gestures", class="w-full gap-3", [
          ve_card(
            "Drag & Automatic Spring Snap-Back",
            "Click Nudge Left / Right / Center to launch a 120fps bouncy spring, or grab and drag the puck horizontally (1:1 tracking) and release to snap back.",
            "Drag + Spring",
            [
              @components.reactive_dyn(fn() {
                let cur = sig_target_pos.get()
                @view.hstack(class="w-full items-center gap-2 flex-wrap", [
                  @components.button(
                    ctx,
                    "Nudge Left (-110px)",
                    size="sm",
                    variant=if cur == "left" { "primary" } else { "secondary" },
                    on_press=fn(_) {
                      ignore(sig_dragging.set(false))
                      ignore(sig_drag_dx.set(0.0))
                      ignore(sig_target_pos.set("left"))
                      dispatch(LogEvent("Gesture puck -> -110px"))
                    },
                    testid="motion-gesture-flick-left",
                  ),
                  @components.button(
                    ctx,
                    "Spring to Center (0px)",
                    size="sm",
                    variant=if cur == "center" {
                      "primary"
                    } else {
                      "secondary"
                    },
                    on_press=fn(_) {
                      ignore(sig_dragging.set(false))
                      ignore(sig_drag_dx.set(0.0))
                      ignore(sig_target_pos.set("center"))
                      dispatch(LogEvent("Gesture puck -> Center (0px)"))
                    },
                    testid="motion-gesture-reset",
                  ),
                  @components.button(
                    ctx,
                    "Nudge Right (+110px)",
                    size="sm",
                    variant=if cur == "right" { "primary" } else { "secondary" },
                    on_press=fn(_) {
                      ignore(sig_dragging.set(false))
                      ignore(sig_drag_dx.set(0.0))
                      ignore(sig_target_pos.set("right"))
                      dispatch(LogEvent("Gesture puck -> +110px"))
                    },
                    testid="motion-gesture-flick-right",
                  ),
                ])
              }),
              @view.vstack(
                testid="motion-gesture-arena",
                class="w-full h-[116] rounded-(--radius-control) bg-canvas border border-line items-center justify-center overflow-hidden",
                [
                  ui_builder(
                    @view.NativeKind::VStack.tag(),
                    "motion-gesture-puck",
                    "w-[184] h-[56] overflow-hidden rounded-(--radius-card) bg-accent items-center justify-center px-3 py-1.5 gap-0.5 transition-transform ease-spring-bouncy translate-x-0",
                  )
                  .on_ex("pointer_down", fn(_) {
                    ignore(sig_dragging.set(true))
                    drag_start_x.val = 0.0
                    ignore(sig_drag_dx.set(0.0))
                    None
                  })
                  .on_ex("pointer_move", fn(_) {
                    if sig_dragging.peek() {
                      let next_x = (0.0 - drag_start_x.val)
                        .max(-140.0)
                        .min(140.0)
                      ignore(sig_drag_dx.set(next_x))
                    }
                    None
                  })
                  .on_ex("pointer_up", fn(_) {
                    if sig_dragging.peek() {
                      let dx = sig_drag_dx.peek()
                      ignore(sig_dragging.set(false))
                      ignore(sig_drag_dx.set(0.0))
                      ignore(
                        sig_target_pos.set(
                          if dx > 55.0 {
                            "right"
                          } else if dx < -55.0 {
                            "left"
                          } else {
                            "center"
                          },
                        ),
                      )
                      dispatch(LogEvent("Gesture release -> spring settle"))
                    }
                    None
                  })
                  .children([
                    @view.label(
                      "Drag or Nudge ↔",
                      class="w-full text-center text-[12] font-bold text-on-accent",
                    ),
                    @view.dyn_label(fn() {
                      if sig_dragging.get() {
                        "dx: \{motion_fmt_1d(sig_drag_dx.get())}px"
                      } else {
                        match sig_target_pos.get() {
                          "left" => "-110px"
                          "right" => "+110px"
                          _ => "0px"
                        }
                      }
                    })
                    |> @view.with_class(
                      "w-full text-center text-[11px] font-mono text-on-accent",
                    ),
                  ])
                  |> @view.bind_class(fn() {
                    if sig_dragging.get() {
                      "w-[184] h-[56] overflow-hidden rounded-(--radius-card) bg-accent scale-105 items-center justify-center px-3 py-1.5 gap-0.5 transition-none"
                    } else {
                      let pos = match sig_target_pos.get() {
                        "left" => "-translate-x-[110px]"
                        "right" => "translate-x-[110px]"
                        _ => "translate-x-0"
                      }
                      "w-[184] h-[56] overflow-hidden rounded-(--radius-card) bg-accent scale-100 items-center justify-center px-3 py-1.5 gap-0.5 transition-transform ease-spring-bouncy " +
                      pos
                    }
                  })
                  |> @view.bind_translate_x(fn() {
                    if sig_dragging.get() {
                      sig_drag_dx.get()
                    } else {
                      0.0
                    }
                  }),
                ],
              ),
              @view.dyn_label(
                fn() {
                  let mode = if sig_dragging.get() {
                    "Dragging (1:1 tracking)"
                  } else {
                    "Spring physics active (ease-spring-bouncy)"
                  }
                  "\{mode} · target=\{sig_target_pos.get()}"
                },
                testid="motion-gesture-readout",
              )
              |> @view.with_class("text-[12] font-mono text-muted"),
            ],
            id="ve-card-motion-drag",
          ),
          ve_card(
            "Tactile Press Scale (ease-spring-snappy)",
            "Click or press the button below to feel real spring scale micro-interaction (scale-95 ↔ scale-100).",
            "Press Scale",
            [
              @view.hstack(class="w-full items-center gap-3 flex-wrap", [
                ui_pressable(
                  id="motion-pressable-btn",
                  class="min-w-[220] h-[38] items-center justify-center rounded-(--radius-control) bg-surface border border-accent px-4 transition-transform ease-spring-snappy",
                  on_click=Some(fn() {
                    let next = !sig_pressed.peek()
                    ignore(sig_pressed.set(next))
                    dispatch(
                      LogEvent("Pressable spring scale: pressed=\{next}"),
                    )
                  }),
                  children=[
                    @view.dyn_label(fn() {
                      if sig_pressed.get() {
                        "Pressed (0.95x) · Release"
                      } else {
                        "Idle (1.00x) · Press Me"
                      }
                    })
                    |> @view.with_class("text-[12] font-bold text-label"),
                  ],
                )
                |> @view.bind_class(fn() {
                  if sig_pressed.get() {
                    "min-w-[220] h-[38] items-center justify-center rounded-(--radius-control) bg-accent/15 border border-accent px-4 scale-95 transition-transform ease-spring-snappy"
                  } else {
                    "min-w-[220] h-[38] items-center justify-center rounded-(--radius-control) bg-surface border border-accent px-4 scale-100 transition-transform ease-spring-snappy"
                  }
                }),
                @view.dyn_label(
                  fn() {
                    let s = if sig_pressed.get() { "0.95" } else { "1.00" }
                    "Active scale: \{s}"
                  },
                  testid="motion-pressable-readout",
                )
                |> @view.with_class("text-[12] font-mono text-muted"),
              ]),
            ],
            id="ve-card-motion-pressable",
          ),
        ])
      })
    },
    key="verify-motion:gestures",
  )
}
