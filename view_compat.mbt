///|
/// Playground-specific callback/image/virtual-list helpers over `verx` (`@view`, `@components`).

///|
pub fn[Msg] ui_builder(
  tag : String,
  id : String,
  class : String,
) -> @view.ViewBuilder[Msg, @view.NoEnv] {
  let mut b = @view.ViewBuilder::make(tag)
  if id != "" {
    b = b.attr("id", id).attr("data-testid", id).prop_str("testid", id)
  }
  if class != "" {
    b = b
      .prop_str("class", class)
      .prop_str("chrome", @view.encode_chrome_mode(Styled))
  }
  b
}

///|
pub fn[Msg] ui_pressable(
  class~ : String = "",
  on_click~ : (() -> Unit)? = None,
  children~ : Array[@view.ViewNode[Msg, @view.NoEnv]] = [],
  id~ : String = "",
) -> @view.ViewNode[Msg, @view.NoEnv] {
  let mut b = ui_builder(@view.NativeKind::RowButton.tag(), id, class)
  if on_click is Some(cb) {
    b = b.on_ex("click", fn(_) {
      cb()
      None
    })
  }
  b.children(children)
}

///|
pub fn[Msg] ui_input(
  value~ : String = "",
  placeholder~ : String = "",
  class~ : String = "",
  on_input~ : ((String) -> Unit)? = None,
  on_submit~ : ((String) -> Unit)? = None,
  id~ : String = "",
) -> @view.ViewNode[Msg, @view.NoEnv] {
  let mut b = ui_builder(@view.NativeKind::TextField.tag(), id, class)
    .attr("role", "textbox")
    .prop_str("value", value)
  if placeholder != "" {
    b = b.attr("placeholder", placeholder).prop_str("placeholder", placeholder)
  }
  if on_input is Some(cb) {
    b = b.on_ex("input", fn(ev) {
      cb(ev.value())
      None
    })
  }
  if on_submit is Some(cb) {
    b = b.on_ex("submit", fn(ev) {
      cb(ev.value())
      None
    })
  }
  b.to_node()
}

///|
pub fn[Msg] ui_image(
  src : String,
  class~ : String = "",
  id~ : String = "",
) -> @view.ViewNode[Msg, @view.NoEnv] {
  ui_builder("ui:image", id, class).prop_str("src", src).to_node()
}

///|
/// Windowed list inside a native scroll viewport.
///
/// The `ui:scroll` node is stable (built once); only its content column is
/// reactive, so scrolling never rebuilds or patches the viewport itself. The
/// viewport reports its offset through `on_scroll`; feed it back into the
/// signal behind `scroll_offset` or the window never leaves the first screen.
pub fn[T, K, Msg] ui_virtual_list(
  items : () -> Array[T],
  key~ : (T) -> K,
  estimated_row_height~ : Double = 44.0,
  viewport_height~ : () -> Double = fn() { 320.0 },
  scroll_offset~ : () -> Double = fn() { 0.0 },
  on_scroll~ : ((Double) -> Unit)? = None,
  overscan~ : Double = 2.0,
  class~ : String = "",
  id~ : String = "",
  render~ : (T, Int32) -> @view.ViewNode[Msg, @view.NoEnv],
) -> @view.ViewNode[Msg, @view.NoEnv] {
  ignore(key)
  let mut viewport = ui_builder(@view.NativeKind::Scroll.tag(), id, class)
  if on_scroll is Some(cb) {
    viewport = viewport.on_ex("scroll", fn(ev) {
      // Wire payload is "x,y".
      let parts = ev.value().split(",").collect()
      if parts.length() == 2 {
        if @view.parse_double_wire(parts[1]) is Some(y) {
          cb(y)
        }
      }
      None
    })
  }
  let content = @components.reactive_dyn(
    fn() {
      let arr = items()
      let rh = estimated_row_height
      let over = overscan.to_int()
      let start = ((scroll_offset() / rh).floor().to_int() - over).max(0)
      let count = (viewport_height() / rh).ceil().to_int() + over * 2 + 1
      let end = (start + count).min(arr.length())
      let visible : Array[@view.ViewNode[Msg, @view.NoEnv]] = []
      if start > 0 {
        let head = start.to_double() * rh
        visible.push(@view.vstack(class="w-full shrink-0 h-[\{head}px]", []))
      }
      for i in start..<end {
        visible.push(render(arr[i], i))
      }
      let tail = arr.length().to_double() * rh - end.to_double() * rh
      if tail > 0.0 {
        visible.push(@view.vstack(class="w-full shrink-0 h-[\{tail}px]", []))
      }
      @view.vstack(class="w-full shrink-0 flex-col", visible)
    },
    key="vlist:" + id,
  )
  viewport.children([content])
}
