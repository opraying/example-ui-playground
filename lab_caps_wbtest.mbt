///|
test "LabState initializes HTTP/caps/sandbox signals and renders lab-caps-probe" {
  let model = initial_playground_model()
  assert_eq(model.lab.caps_status.peek(), "Caps: idle")
  assert_eq(model.lab.sandbox_status.peek(), "Sandbox: ready")
  assert_eq(model.lab.http_status.peek(), "HTTP: idle")
  assert_eq(model.lab.http_url.peek(), "https://example.com")
  let entry = match find_entry("lab-caps-probe") {
    Some(e) => e
    None => fail("missing lab-caps-probe entry")
  }
  let pal = @theme.resolve_palette(Apple, Light)
  let node = match specimen_lab_view(entry, model, pal, fn(_) { () }) {
    Some(n) => n
    None => fail("specimen_lab_view returned None for lab-caps-probe")
  }
  ignore(node)
}
