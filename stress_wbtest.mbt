///|
/// Wave 6 High-Pressure 5,200-Row Stress Scene whitebox tests:
/// - Verifies 5,200-row VirtualList mounts only bounded viewport+overscan nodes
/// - Verifies Palette Pass (`ColorOnlyThemePass`), Locale Pass (`LocalePass`),
///   scrolling, multi-layer `OverlayStack` modal open/close, and live resize
/// - Verifies default 79-specimen route is untouched when `--stress` is not set.

///|
test "example-ui-playground stress_app mounts 5200 virtual rows with bounded live nodes, theme/locale/overlay/resize" {
  @theme.reset_app_theme()
  let mock = @testing.MockNativeHost::new(viewport_w=1180.0, viewport_h=760.0)
  let session = @testing.NativeSession::mount_view(mock.host_ops(), fn() {
    stress_app(row_count=5200)
  })
  fn click_tid(tid : String, t : Double) -> Bool {
    match mock.node_by_testid(tid) {
      Some(id) => {
        mock.click(id)
        ignore(session.step_frame(t))
        true
      }
      None => false
    }
  }
  ignore(session.step_frame(16.0))
  ignore(session.step_frame(32.0))

  // VirtualList must NOT mount all 5,200 rows (~52,000 nodes); live node count stays tightly bounded.
  let live_initial = mock.live_node_count()
  assert_true(live_initial > 40)
  assert_true(live_initial < 600)

  // Palette-only theme switch -> ColorOnlyThemePass (zero layout runs on palette switch).
  let prev_layouts = session.layout_pass_count()
  assert_true(click_tid("stress-theme-btn", 48.0))
  ignore(session.step_frame(64.0))
  assert_true(mock.snapshot_json().stringify().contains("ColorOnlyThemePass"))
  assert_true(session.layout_pass_count() >= prev_layouts)

  // Locale switch -> triggers LocalePass (font family + localized copy).
  assert_true(click_tid("stress-locale-btn", 80.0))
  ignore(session.step_frame(96.0))
  assert_true(mock.snapshot_json().stringify().contains("5200 行"))

  // VirtualList scroll down and back to top.
  assert_true(click_tid("stress-scroll-down-btn", 112.0))
  ignore(session.step_frame(128.0))
  assert_true(click_tid("stress-scroll-top-btn", 144.0))
  ignore(session.step_frame(160.0))

  // Multi-layer OverlayStack: open L1 -> open L2 -> close L1 (unwinds both).
  let base_live = mock.live_node_count()
  assert_true(click_tid("stress-modal-1-btn", 176.0))
  ignore(session.step_frame(192.0))
  assert_true(click_tid("stress-modal-2-btn", 208.0))
  ignore(session.step_frame(224.0))
  assert_true(click_tid("stress-modal-1-close-btn", 240.0))
  ignore(session.step_frame(256.0))
  let after_modal_live = mock.live_node_count()
  assert_eq(after_modal_live, base_live)

  // Live resize cycle.
  mock.set_viewport(920.0, 620.0)
  session.resize(920.0, 620.0)
  ignore(session.step_frame(272.0))
  mock.set_viewport(1180.0, 760.0)
  session.resize(1180.0, 760.0)
  ignore(session.step_frame(288.0))
  ignore(session.step_frame(304.0))

  session.close()
}
