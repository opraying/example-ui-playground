///|
/// Gallery executable entry.
/// Demo pages live beside this file.

///|
pub fn app() -> @view.ViewNode[Unit, @view.NoEnv] {
  if is_conformance_mode() {
    conformance_app()
  } else {
    gallery_app()
  }
}
