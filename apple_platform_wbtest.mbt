///|
test "example-ui-playground apple-platform routes, sandbox file+db counts, knob drag clamp, i18n, and CoLayer mount" {
  // Clamp knob within track [0..240 - 28]
  assert_eq(clamp_apple_knob_offset(-10.0, 0.0, 240.0), 0.0)
  assert_eq(clamp_apple_knob_offset(500.0, 0.0, 240.0), 212.0)

  // i18n localization lookup parity
  let cat = build_apple_lab_catalog()
  assert_eq(translate_apple_lab(cat, "zh-Hans", "overview.title"), "你好")
  assert_eq(translate_apple_lab(cat, "ja", "host.title"), "日本語")

  let engine = @effect_ui.TestEngine::new()
  let rt = engine.mount(apple_lab_comp())

  assert_true(engine.click("btn-go-host"))
  assert_true(rt.current_model().current_route() == Host)
  assert_true(engine.click("btn-knob-right"))
  assert_eq(rt.current_model().knob_x, 212.0)
  assert_true(engine.click("btn-knob-left"))
  assert_eq(rt.current_model().knob_x, 0.0)

  assert_true(engine.click("btn-open-detail"))
  assert_true(rt.current_model().current_route() == HostDetail)

  assert_true(engine.click("btn-host-add"))
  assert_true(engine.click("btn-host-add"))
  assert_eq(rt.current_model().counts.file_value, "2")
  assert_eq(rt.current_model().counts.db_count, 2)

  assert_true(engine.click("btn-host-back"))
  assert_true(rt.current_model().current_route() == Host)

  assert_true(engine.click("lab-nav-Appearance"))
  assert_true(engine.click("lang-zh"))
  assert_eq(rt.current_model().lang, "zh-Hans")

  rt.unmount()

  @theme.reset_app_theme()
  let mock = @testing.MockNativeHost::new(viewport_w=1180.0, viewport_h=900.0)
  let session = @testing.NativeSession::mount_view(mock.host_ops(), fn() {
    app_preset(initial_demo="apple-platform")
  })
  ignore(session.step_frame(16.0))
  ignore(session.step_frame(32.0))
  assert_true(mock.snapshot_json().stringify().contains("Apple Platform Lab"))
  let report = session.audit_layout_tree()
  assert_eq(report.issues.length(), 0)
  session.close()
  @theme.reset_app_theme()
}
