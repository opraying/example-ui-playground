///|
/// Gallery navigation helpers.
/// Sidebar section assembly lives in `app.mbt`; this module holds shared nav ids.

///|
pub fn nav_item_id(prefix : String, id : String) -> String {
  if prefix == "" {
    id
  } else {
    prefix + id
  }
}

///|
pub fn is_nav_heading_id(id : String) -> Bool {
  id.has_prefix("_h-")
}
