///|
fn vlist_rendered_rows(host : PlaygroundTestHost) -> Array[Int32] {
  let out : Array[Int32] = []
  for rid in 0..<1100 {
    if host.mock.node_by_testid("ve-scale-row-\{rid}") is Some(_) {
      out.push(rid)
    }
  }
  out
}

///|
test "ui_virtual_list: native scroll advances the rendered window (not stuck on screen 1)" {
  let host = PlaygroundTestHost::mount(fn() { app_preset(initial_demo="list") })
  let mut t = 16.0
  ignore(host.session.step_frame(t))
  t += 16.0
  ignore(host.session.step_frame(t))
  let before = vlist_rendered_rows(host)
  assert_true(before.length() > 0)
  // 280px viewport / 34px rows + 2*2 overscan: the window stays small.
  assert_true(before.length() <= 16)
  let viewport = host.mock.node_by_testid("ve-scale-vlist").unwrap()
  host.mock.scroll_to(viewport, 0.0, 34.0 * 500.0)
  t += 16.0
  ignore(host.session.step_frame(t))
  t += 16.0
  ignore(host.session.step_frame(t))
  let after = vlist_rendered_rows(host)
  assert_true(after.length() > 0)
  assert_true(after.length() <= 16)
  for rid in after {
    assert_true(!before.contains(rid))
  }
  // The scroll viewport node itself survives scrolling (stable outer node).
  assert_eq(host.mock.node_by_testid("ve-scale-vlist"), Some(viewport))
}
