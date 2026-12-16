///|
/// Real-device 11-cell pixel conformance calibration sheet (`--conformance` /
/// `HOLT_CONFORMANCE=1` / `?conformance=1`) for macOS, iOS Simulator, and Web.

///|
pub fn is_conformance_mode() -> Bool {
  for arg in @env.args() {
    if arg == "--conformance" {
      return true
    }
  }
  match @caps.env_var("HOLT_CONFORMANCE") {
    Some(v) if v == "1" || v == "true" => return true
    _ => ()
  }
  match @caps.active_cap_bundle().app_links.app_url() {
    Some(url) if url.contains("conformance=1") => return true
    _ => ()
  }
  false
}

///|
fn conf_cell(
  idx : Int32,
  id : String,
  children : Array[@view.ViewNode[Unit, @view.NoEnv]],
) -> @view.ViewNode[Unit, @view.NoEnv] {
  let x = 8 + idx % 3 * 100
  let y = 8 + idx / 3 * 100
  @view.vstack(
    testid=id,
    class="absolute left-[\{x}px] top-[\{y}px] w-[100px] h-[100px]",
    children,
  )
}

///|
/// Build the 316x416pt fiducial conformance sheet covering all 11 cases:
/// 0 background, 1 pixel_aligned, 2 corner_radius, 3 border, 4 border_dashed,
/// 5 opacity, 6 group_opacity, 7 clip, 8 shadow_blur, 9 gradient,
/// 10 tailwind_native_button (dual-track Tailwind container wrapping OS-native button).
pub fn conformance_app() -> @view.ViewNode[Unit, @view.NoEnv] {
  let cells : Array[@view.ViewNode[Unit, @view.NoEnv]] = [
    // 0: background
    conf_cell(0, "conf-cell-background", [
      @view.vstack(
        class="absolute left-[20px] top-[30px] w-[60px] h-[40px] bg-[#ff0000]",
        [],
      ),
    ]),
    // 1: pixel_aligned
    conf_cell(1, "conf-cell-pixel-aligned", [
      @view.vstack(
        class="absolute left-[20px] top-[30px] w-[60px] h-[40px] bg-[#ff0000]",
        [],
      ),
    ]),
    // 2: corner_radius
    conf_cell(2, "conf-cell-corner-radius", [
      @view.vstack(
        class="absolute left-[10px] top-[10px] w-[80px] h-[80px] bg-[#ff0000] rounded-[20px] corner-round",
        [],
      ),
    ]),
    // 3: border
    conf_cell(3, "conf-cell-border", [
      @view.vstack(
        class="absolute left-[10px] top-[10px] w-[80px] h-[80px] bg-[#ffff00] border-[6px] border-[#0000ff]",
        [],
      ),
    ]),
    // 4: border_dashed
    conf_cell(4, "conf-cell-border-dashed", [
      @view.vstack(
        class="absolute left-[10px] top-[10px] w-[80px] h-[80px] bg-[#ffff00] border-[4px] border-dashed border-[#0000ff]",
        [],
      ),
    ]),
    // 5: opacity
    conf_cell(5, "conf-cell-opacity", [
      @view.vstack(
        class="absolute left-[20px] top-[20px] w-[60px] h-[60px] bg-[#ff0000] opacity-50",
        [],
      ),
    ]),
    // 6: group_opacity
    conf_cell(6, "conf-cell-group-opacity", [
      @view.vstack(
        class="absolute left-[10px] top-[10px] w-[80px] h-[80px] opacity-50",
        [
          @view.vstack(
            class="absolute left-[0px] top-[0px] w-[50px] h-[50px] bg-[#ff0000]",
            [],
          ),
          @view.vstack(
            class="absolute left-[30px] top-[30px] w-[50px] h-[50px] bg-[#ff0000]",
            [],
          ),
        ],
      ),
    ]),
    // 7: clip
    conf_cell(7, "conf-cell-clip", [
      @view.vstack(
        class="absolute left-[20px] top-[20px] w-[60px] h-[60px] rounded-[16px] corner-round overflow-hidden",
        [
          @view.vstack(
            class="absolute left-[-20px] top-[-20px] w-[100px] h-[100px] bg-[#ff0000]",
            [],
          ),
        ],
      ),
    ]),
    // 8: shadow_blur
    conf_cell(8, "conf-cell-shadow-blur", [
      @view.vstack(
        class="absolute left-[20px] top-[8px] w-[60px] h-[30px] bg-[#ff0000] shadow-[0px_44px_8px_0px_#000000]",
        [],
      ),
    ]),
    // 9: gradient
    conf_cell(9, "conf-cell-gradient", [
      @view.vstack(
        class="absolute left-[10px] top-[10px] w-[80px] h-[80px] bg-linear-to-b from-[#ff0000] to-[#0000ff]",
        [],
      ),
    ]),
    // 10: tailwind_native_button (dual-track Tailwind container wrapping OS-native button)
    conf_cell(10, "conf-cell-tailwind-native-button", [
      @view.vstack(
        testid="conf-native-wrapper",
        class="absolute left-[10px] top-[18px] w-[80px] h-[64px] bg-[#ffff00] border-[4px] border-[#0000ff] rounded-[12px] flex items-center justify-center",
        [
          @native.button(
            "OK",
            bezel=@native.NativeBezel::Filled,
            tint=Accent,
            width=52.0,
            height=28.0,
            id="conf-native-btn",
          ),
        ],
      ),
    ]),
  ]

  let sheet_children : Array[@view.ViewNode[Unit, @view.NoEnv]] = [
    // Fiducial registration markers (#ff00ff 8x8 at top-left and bottom-right)
    @view.vstack(
      testid="conf-marker-tl",
      class="absolute left-[0px] top-[0px] w-[8px] h-[8px] bg-[#ff00ff]",
      [],
    ),
    @view.vstack(
      testid="conf-marker-br",
      class="absolute left-[308px] top-[408px] w-[8px] h-[8px] bg-[#ff00ff]",
      [],
    ),
    // Display color-space calibration swatches (red, blue, yellow)
    @view.vstack(
      testid="conf-swatch-red",
      class="absolute left-[16px] top-[0px] w-[8px] h-[8px] bg-[#ff0000]",
      [],
    ),
    @view.vstack(
      testid="conf-swatch-blue",
      class="absolute left-[32px] top-[0px] w-[8px] h-[8px] bg-[#0000ff]",
      [],
    ),
    @view.vstack(
      testid="conf-swatch-yellow",
      class="absolute left-[48px] top-[0px] w-[8px] h-[8px] bg-[#ffff00]",
      [],
    ),
  ]
  for c in cells {
    sheet_children.push(c)
  }

  @view.vstack(
    testid="conformance-backdrop",
    class="w-full h-full bg-[#282828] relative",
    [
      @view.vstack(
        testid="conformance-sheet",
        class="absolute left-[24px] top-[68px] w-[316px] h-[416px] bg-[#ffffff]",
        sheet_children,
      ),
    ],
  )
}
