///|
/// Gallery catalog: Apps / Elements (Primitives…Documents) / Styling / Motion / Platform.
/// Kit specimens remain available as cards inside each demo page.

///|
#derive(Eq, Debug)
pub(all) enum TopGroup {
  Apps
  Elements
  Styling
  Motion
  Platform
}

///|
#derive(Eq, Debug)
pub(all) enum DemoStatus {
  Ready
  Partial
  Gap
}

///|
pub(all) struct DemoEntry {
  id : String
  name : String
  detail : String
  group : TopGroup
  part : String
  icon : String
  status : DemoStatus
}

///|
pub fn all_top_groups() -> Array[TopGroup] {
  [Apps, Elements, Styling, Motion, Platform]
}

///|
pub fn top_group_name(g : TopGroup) -> String {
  match g {
    Apps => "Apps"
    Elements => "Elements"
    Styling => "Styling"
    Motion => "Motion"
    Platform => "Platform"
  }
}

///|
pub fn demo_status_label(s : DemoStatus) -> String {
  match s {
    Ready => ""
    Partial => "partial"
    Gap => "gap"
  }
}

///|
let cached_demos : Array[DemoEntry] = [
  // Apps
  {
    id: "stocks",
    name: "Stocks",
    detail: "Quotes + kit sparklines (not live feed)",
    group: Apps,
    part: "",
    icon: "sparkles",
    status: Partial,
  },
  {
    id: "chat",
    name: "AI Chat",
    detail: "Thread + composer shell (kit shell only)",
    group: Apps,
    part: "",
    icon: "users",
    status: Partial,
  },
  {
    id: "photos",
    name: "Photos",
    detail: "Albums + image LazyGrid (not Photos.app)",
    group: Apps,
    part: "",
    icon: "image",
    status: Partial,
  },
  {
    id: "block-editor",
    name: "Block editor",
    detail: "rich_editor + markdown blocks (not slash menu)",
    group: Apps,
    part: "",
    icon: "edit",
    status: Partial,
  },
  {
    id: "task-workbench",
    name: "Task Workbench",
    detail: "Filterable tasks, form validation, KPIs",
    group: Apps,
    part: "",
    icon: "layout-grid",
    status: Ready,
  },
  // Elements · Primitives
  {
    id: "text",
    name: "Text",
    detail: "Fonts, spans, truncation, languages",
    group: Elements,
    part: "Primitives",
    icon: "file-text",
    status: Ready,
  },
  {
    id: "image",
    name: "Image",
    detail: "Resize modes, placeholders, icons",
    group: Elements,
    part: "Primitives",
    icon: "image",
    status: Ready,
  },
  {
    id: "scroll",
    name: "Scroll",
    detail: "Native scrolling only — no simulated overscroll",
    group: Elements,
    part: "Primitives",
    icon: "panel-bottom",
    status: Ready,
  },
  {
    id: "pull-to-refresh",
    name: "Pull to refresh",
    detail: "Scroll + native refresh control",
    group: Elements,
    part: "Primitives",
    icon: "download",
    status: Ready,
  },
  {
    id: "list",
    name: "List",
    detail: "Virtual lists, LazyGrid, reorder (incl. Lists & Scale)",
    group: Elements,
    part: "Primitives",
    icon: "layout-grid",
    status: Partial,
  },
  {
    id: "canvas",
    name: "Canvas",
    detail: "2D paths and RGBA drawing",
    group: Elements,
    part: "Primitives",
    icon: "edit",
    status: Partial,
  },
  {
    id: "shader",
    name: "Shader",
    detail: "WGSL shaders on the GPU",
    group: Elements,
    part: "Primitives",
    icon: "sparkles",
    status: Gap,
  },
  {
    id: "webview",
    name: "WebView",
    detail: "Inline HTML (no URL chrome)",
    group: Elements,
    part: "Primitives",
    icon: "external-link",
    status: Partial,
  },
  {
    id: "video",
    name: "Video",
    detail: "Native video surface (not full player chrome)",
    group: Elements,
    part: "Primitives",
    icon: "video",
    status: Partial,
  },
  {
    id: "events-nesting",
    name: "Events & Nesting",
    detail: "Bubbling, hitFlags, overlays, nesting arena",
    group: Elements,
    part: "Primitives",
    icon: "layers",
    status: Ready,
  },
  // Elements · Actions
  {
    id: "button",
    name: "Button",
    detail: "Kinds and sizes, icon and split, progress",
    group: Elements,
    part: "Actions",
    icon: "command",
    status: Ready,
  },
  {
    id: "link",
    name: "Link",
    detail: "Inline, route, external links",
    group: Elements,
    part: "Actions",
    icon: "external-link",
    status: Ready,
  },
  {
    id: "toggle",
    name: "Toggle",
    detail: "Toolbar toggles and segmented control",
    group: Elements,
    part: "Actions",
    icon: "sliders",
    status: Ready,
  },
  {
    id: "toolbar",
    name: "Toolbar",
    detail: "Kit toolbar, title bar and toolbar header",
    group: Elements,
    part: "Actions",
    icon: "panel-left",
    status: Ready,
  },
  {
    id: "command",
    name: "Command",
    detail: "Command palette",
    group: Elements,
    part: "Actions",
    icon: "search",
    status: Ready,
  },
  {
    id: "button-matrix",
    name: "Button Matrix",
    detail: "6-state matrix, native vs styled, a11y",
    group: Elements,
    part: "Actions",
    icon: "layout-grid",
    status: Ready,
  },
  // Elements · Inputs
  {
    id: "input",
    name: "Input",
    detail: "Field, password, search, validation",
    group: Elements,
    part: "Inputs",
    icon: "edit",
    status: Ready,
  },
  {
    id: "token-input",
    name: "Token input",
    detail: "Tags as removable tokens",
    group: Elements,
    part: "Inputs",
    icon: "edit",
    status: Ready,
  },
  {
    id: "number-input",
    name: "NumberInput",
    detail: "Stepped number with clamp",
    group: Elements,
    part: "Inputs",
    icon: "layers",
    status: Ready,
  },
  {
    id: "otp-input",
    name: "OtpInput",
    detail: "Digit code field",
    group: Elements,
    part: "Inputs",
    icon: "lock",
    status: Ready,
  },
  {
    id: "checkbox",
    name: "Checkbox",
    detail: "Multi-select checkbox",
    group: Elements,
    part: "Inputs",
    icon: "check",
    status: Ready,
  },
  {
    id: "radio",
    name: "Radio",
    detail: "Exclusive radio group",
    group: Elements,
    part: "Inputs",
    icon: "layers",
    status: Ready,
  },
  {
    id: "switch",
    name: "Switch",
    detail: "Boolean switch",
    group: Elements,
    part: "Inputs",
    icon: "sliders",
    status: Ready,
  },
  {
    id: "slider",
    name: "Slider",
    detail: "Stepped scalar slider",
    group: Elements,
    part: "Inputs",
    icon: "sliders",
    status: Ready,
  },
  {
    id: "select",
    name: "Select",
    detail: "Grouped select dropdown",
    group: Elements,
    part: "Inputs",
    icon: "chevrons-up-down",
    status: Ready,
  },
  {
    id: "combobox",
    name: "Combobox",
    detail: "Filterable combobox and tokens",
    group: Elements,
    part: "Inputs",
    icon: "chevrons-up-down",
    status: Ready,
  },
  {
    id: "date-picker",
    name: "DatePicker",
    detail: "Date picker and calendar",
    group: Elements,
    part: "Inputs",
    icon: "calendar",
    status: Ready,
  },
  {
    id: "color-picker",
    name: "ColorPicker",
    detail: "Swatches and OKLCH/HSV",
    group: Elements,
    part: "Inputs",
    icon: "pipette",
    status: Ready,
  },
  {
    id: "emoji-picker",
    name: "EmojiPicker",
    detail: "Emoji search and groups",
    group: Elements,
    part: "Inputs",
    icon: "heart",
    status: Ready,
  },
  // Elements · Navigation
  {
    id: "nav-stack",
    name: "NavStack",
    detail: "Push/pop kit stack (not UINavigationController)",
    group: Elements,
    part: "Navigation",
    icon: "sidebar",
    status: Partial,
  },
  {
    id: "split-view",
    name: "SplitView",
    detail: "Split view and dock area",
    group: Elements,
    part: "Navigation",
    icon: "columns",
    status: Ready,
  },
  {
    id: "tabs",
    name: "Tabs",
    detail: "Section switcher tabs",
    group: Elements,
    part: "Navigation",
    icon: "layout-grid",
    status: Ready,
  },
  {
    id: "pagination",
    name: "Pagination",
    detail: "Paged navigation",
    group: Elements,
    part: "Navigation",
    icon: "file-text",
    status: Ready,
  },
  {
    id: "accordion",
    name: "Accordion",
    detail: "One-open and multi-open sections",
    group: Elements,
    part: "Navigation",
    icon: "chevrons-up-down",
    status: Ready,
  },
  {
    id: "collapsible",
    name: "Collapsible",
    detail: "Summary disclosure",
    group: Elements,
    part: "Navigation",
    icon: "chevrons-up-down",
    status: Ready,
  },
  {
    id: "carousel",
    name: "Carousel",
    detail: "Paged cards and banners",
    group: Elements,
    part: "Navigation",
    icon: "image",
    status: Ready,
  },
  {
    id: "tree",
    name: "Tree",
    detail: "Tree view",
    group: Elements,
    part: "Navigation",
    icon: "git-branch",
    status: Ready,
  },
  // Elements · Overlays
  {
    id: "overlays",
    name: "Overlays",
    detail: "Popover, menu, tooltip, sheet, toast",
    group: Elements,
    part: "Overlays",
    icon: "layers",
    status: Ready,
  },
  {
    id: "popover",
    name: "Popover",
    detail: "Anchored popover",
    group: Elements,
    part: "Overlays",
    icon: "layers",
    status: Ready,
  },
  {
    id: "hover-card",
    name: "HoverCard",
    detail: "Hover preview card",
    group: Elements,
    part: "Overlays",
    icon: "layout-grid",
    status: Ready,
  },
  {
    id: "menu",
    name: "Menu",
    detail: "Menus and context menus",
    group: Elements,
    part: "Overlays",
    icon: "menu",
    status: Ready,
  },
  {
    id: "tooltip",
    name: "Tooltip",
    detail: "Hover and focus tips",
    group: Elements,
    part: "Overlays",
    icon: "info",
    status: Ready,
  },
  {
    id: "sheet",
    name: "Sheet",
    detail: "Sheet, modal, alert",
    group: Elements,
    part: "Overlays",
    icon: "panel-bottom",
    status: Ready,
  },
  {
    id: "toast",
    name: "Toast",
    detail: "Toast banners",
    group: Elements,
    part: "Overlays",
    icon: "bell",
    status: Ready,
  },
  // Elements · Data
  {
    id: "avatar",
    name: "Avatar",
    detail: "Avatar and avatar group",
    group: Elements,
    part: "Data",
    icon: "user",
    status: Ready,
  },
  {
    id: "progress",
    name: "Progress",
    detail: "Bars, rings, spinners, status",
    group: Elements,
    part: "Data",
    icon: "loader",
    status: Ready,
  },
  {
    id: "list-rows",
    name: "List rows",
    detail: "ListRow and ListSection",
    group: Elements,
    part: "Data",
    icon: "layout-grid",
    status: Ready,
  },
  {
    id: "indicators",
    name: "Meter & Rating",
    detail: "Meter tones, star rating, page dots",
    group: Elements,
    part: "Data",
    icon: "sliders",
    status: Ready,
  },
  {
    id: "data-table",
    name: "DataTable",
    detail: "Sortable data table",
    group: Elements,
    part: "Data",
    icon: "layout-grid",
    status: Ready,
  },
  {
    id: "empty-state",
    name: "EmptyState",
    detail: "Placeholder when empty",
    group: Elements,
    part: "Data",
    icon: "sparkles",
    status: Ready,
  },
  {
    id: "object-inspector",
    name: "ObjectInspector",
    detail: "Expandable object tree",
    group: Elements,
    part: "Data",
    icon: "git-branch",
    status: Ready,
  },
  {
    id: "plot",
    name: "Plot",
    detail: "Bar, line, area, pie charts",
    group: Elements,
    part: "Data",
    icon: "sparkles",
    status: Ready,
  },
  {
    id: "diff-view",
    name: "DiffView",
    detail: "Unified diff view",
    group: Elements,
    part: "Data",
    icon: "git-pull-request",
    status: Ready,
  },
  // Elements · Documents (editors deferred as light slots)
  {
    id: "text-view",
    name: "TextView",
    detail: "Code, markdown, and native TeX math layout",
    group: Elements,
    part: "Documents and workspaces",
    icon: "file-text",
    status: Ready,
  },
  {
    id: "editor",
    name: "Editor",
    detail: "Rich text view + editor (no full editor shell)",
    group: Elements,
    part: "Documents and workspaces",
    icon: "edit",
    status: Partial,
  },
  {
    id: "rich-editor",
    name: "RichEditor",
    detail: "Viewport specimen (no workspace chrome)",
    group: Elements,
    part: "Documents and workspaces",
    icon: "edit",
    status: Partial,
  },
  {
    id: "terminal",
    name: "Terminal",
    detail: "Terminal view",
    group: Elements,
    part: "Documents and workspaces",
    icon: "terminal",
    status: Partial,
  },
  {
    id: "dock",
    name: "Dock",
    detail: "Kit dock_area (not workspace chrome)",
    group: Elements,
    part: "Documents and workspaces",
    icon: "panel-left",
    status: Partial,
  },
  {
    id: "resizable",
    name: "Resizable",
    detail: "Aspect ratio and split resize",
    group: Elements,
    part: "Documents and workspaces",
    icon: "maximize",
    status: Ready,
  },
  // Styling
  {
    id: "styles",
    name: "Styles",
    detail: "Corners, borders, shadows, glass",
    group: Styling,
    part: "",
    icon: "palette",
    status: Ready,
  },
  {
    id: "tailwind",
    name: "Tailwind",
    detail: "class variants, theme, breakpoints",
    group: Styling,
    part: "",
    icon: "sparkles",
    status: Ready,
  },
  {
    id: "patterns",
    name: "Patterns",
    detail: "Press feedback and layout recipes",
    group: Styling,
    part: "",
    icon: "layout-grid",
    status: Ready,
  },
  // Motion
  {
    id: "animations",
    name: "Animations",
    detail: "Springs, presets, reduce-motion",
    group: Motion,
    part: "",
    icon: "sparkles",
    status: Ready,
  },
  {
    id: "gestures",
    name: "Gestures",
    detail: "Drag, press, spring rebound",
    group: Motion,
    part: "",
    icon: "layers",
    status: Ready,
  },
  {
    id: "physics",
    name: "Physics",
    detail: "Presence and FLIP layout motion",
    group: Motion,
    part: "",
    icon: "zap",
    status: Ready,
  },
  {
    id: "collapsing-header",
    name: "Collapsing header",
    detail: "Scroll-linked shrink (kit; not sticky-only)",
    group: Motion,
    part: "",
    icon: "panel-left",
    status: Partial,
  },
  // Platform
  {
    id: "apple-platform",
    name: "Apple Platform",
    detail: "Actions, appearance, privacy, observe, defaults, host sandbox + i18n",
    group: Platform,
    part: "",
    icon: "settings",
    status: Ready,
  },
  {
    id: "system",
    name: "System",
    detail: "Caps, clipboard, sandbox, media",
    group: Platform,
    part: "",
    icon: "cpu",
    status: Ready,
  },
  {
    id: "storage",
    name: "Storage",
    detail: "KV / notes persistence",
    group: Platform,
    part: "",
    icon: "database",
    status: Ready,
  },
  {
    id: "updater",
    name: "Updater",
    detail: "App update flow",
    group: Platform,
    part: "",
    icon: "download",
    status: Gap,
  },
  {
    id: "notifications",
    name: "Notifications",
    detail: "Permission and badge",
    group: Platform,
    part: "",
    icon: "bell",
    status: Gap,
  },
  {
    id: "sound",
    name: "Sound",
    detail: "UI sounds",
    group: Platform,
    part: "",
    icon: "layers",
    status: Gap,
  },
  {
    id: "url-scheme",
    name: "URL scheme",
    detail: "Custom URL scheme links",
    group: Platform,
    part: "",
    icon: "external-link",
    status: Gap,
  },
  {
    id: "windows",
    name: "Windows",
    detail: "Multi-window chrome",
    group: Platform,
    part: "",
    icon: "layout-grid",
    status: Gap,
  },
  {
    id: "tray",
    name: "Tray",
    detail: "System tray icon",
    group: Platform,
    part: "",
    icon: "layers",
    status: Gap,
  },
  {
    id: "global-shortcut",
    name: "Global shortcut",
    detail: "Global hotkeys",
    group: Platform,
    part: "",
    icon: "command",
    status: Gap,
  },
  {
    id: "keyboard",
    name: "Keyboard",
    detail: "Shortcuts, focus, input ownership",
    group: Platform,
    part: "",
    icon: "command",
    status: Ready,
  },
  {
    id: "standard",
    name: "Standard APIs",
    detail: "Caps probe (partial host bridges)",
    group: Platform,
    part: "",
    icon: "terminal",
    status: Partial,
  },
]

///|
pub fn all_demos() -> Array[DemoEntry] {
  cached_demos.copy()
}

///|
pub fn find_demo(id : String) -> DemoEntry? {
  for d in cached_demos {
    if d.id == id {
      return Some(d)
    }
  }
  None
}

///|
pub fn filter_demos(query : String) -> Array[DemoEntry] {
  let q = query.trim().to_owned().to_lower()
  if q == "" {
    return cached_demos.copy()
  }
  let out : Array[DemoEntry] = []
  for d in cached_demos {
    let hay = "\{d.id} \{d.name} \{d.detail} \{top_group_name(d.group)} \{d.part}".to_lower()
    if hay.contains(q) {
      out.push(d)
    }
  }
  out
}

///|
pub fn demos_in_group(group : TopGroup) -> Array[DemoEntry] {
  let out : Array[DemoEntry] = []
  for d in cached_demos {
    if d.group == group {
      out.push(d)
    }
  }
  out
}

///|
/// Legacy kit Category taxonomy — used only to pull specimens into demo cards.
#derive(Eq, Debug)
pub(all) enum Category {
  Primitives
  Actions
  Inputs
  Navigation
  Overlays
  Data
  Documents
}

///|
pub(all) struct Entry {
  id : String
  name : String
  category : Category
  summary : String
}

///|
pub fn category_name(cat : Category) -> String {
  match cat {
    Primitives => "Primitives"
    Actions => "Actions"
    Inputs => "Inputs"
    Navigation => "Navigation"
    Overlays => "Overlays"
    Data => "Data"
    Documents => "Documents"
  }
}

///|
pub fn all_categories() -> Array[Category] {
  [Primitives, Actions, Inputs, Navigation, Overlays, Data, Documents]
}

///|
let cached_catalog_entries : Array[Entry] = [
  // Kit additions (E4c / §6.6)
  {
    id: "kit-toolbar",
    name: "Toolbar",
    category: Actions,
    summary: "Kit toolbar: leading / title / trailing, top or bottom.",
  },
  {
    id: "list-section",
    name: "ListSection",
    category: Data,
    summary: "ListRow rows in an inset ListSection group.",
  },
  {
    id: "meter",
    name: "Meter",
    category: Data,
    summary: "Gauge; low / high / optimum pick the tone.",
  },
  {
    id: "rating",
    name: "Rating",
    category: Inputs,
    summary: "Whole-star rating; read-only variant.",
  },
  {
    id: "page-indicator",
    name: "PageIndicator",
    category: Navigation,
    summary: "Page dots; press a dot to jump.",
  },
  {
    id: "pull-to-refresh",
    name: "PullToRefresh",
    category: Primitives,
    summary: "Scroll with a native refresh control.",
  },
  {
    id: "token-input",
    name: "TokenInput",
    category: Inputs,
    summary: "Token chips plus a draft field.",
  },
  {
    id: "button",
    name: "Button",
    category: Actions,
    summary: "Primary, secondary, outline, ghost, destructive.",
  },
  {
    id: "macos-glass",
    name: "Liquid Glass",
    category: Actions,
    summary: "NSGlassEffectView native controls.",
  },
  {
    id: "icon-button",
    name: "IconButton",
    category: Actions,
    summary: "Compact icon trigger.",
  },
  {
    id: "copy-button",
    name: "CopyButton",
    category: Actions,
    summary: "Clipboard copy with status.",
  },
  {
    id: "chip",
    name: "Chip",
    category: Actions,
    summary: "Selectable filter pill.",
  },
  {
    id: "stepper",
    name: "Stepper",
    category: Inputs,
    summary: "Bounded stepper.",
  },
  {
    id: "segmented",
    name: "SegmentedControl",
    category: Actions,
    summary: "Segmented switcher.",
  },
  {
    id: "label",
    name: "Label",
    category: Primitives,
    summary: "Semantic label and callout.",
  },
  { id: "badge", name: "Badge", category: Primitives, summary: "Tone badges.", },
  { id: "avatar", name: "Avatar", category: Data, summary: "Monogram avatar.", },
  {
    id: "icon",
    name: "Icon",
    category: Primitives,
    summary: "Lucide / SF Symbol icons.",
  },
  { id: "kbd", name: "Kbd", category: Primitives, summary: "Key caps.", },
  {
    id: "card",
    name: "Card",
    category: Primitives,
    summary: "Bordered surface card.",
  },
  {
    id: "separator",
    name: "Separator",
    category: Primitives,
    summary: "Hairline divider.",
  },
  {
    id: "skeleton",
    name: "Skeleton",
    category: Primitives,
    summary: "Pulse placeholders.",
  },
  {
    id: "date-badge",
    name: "FormattedDateBadge",
    category: Primitives,
    summary: "Locale date badge.",
  },
  {
    id: "avatar-group",
    name: "AvatarGroup",
    category: Data,
    summary: "Stacked avatars.",
  },
  {
    id: "link-view",
    name: "LinkView",
    category: Actions,
    summary: "Semantic links.",
  },
  {
    id: "switch",
    name: "Switch",
    category: Inputs,
    summary: "Boolean switch.",
  },
  { id: "checkbox", name: "Checkbox", category: Inputs, summary: "Checkbox.", },
  {
    id: "radio",
    name: "RadioGroup",
    category: Inputs,
    summary: "Radio group.",
  },
  {
    id: "toggle-group",
    name: "ToggleGroup",
    category: Actions,
    summary: "Toggle chip toolbar.",
  },
  { id: "tabs", name: "Tabs", category: Navigation, summary: "Tabs bar.", },
  {
    id: "select",
    name: "SelectDropdown",
    category: Inputs,
    summary: "Select dropdown.",
  },
  {
    id: "combobox",
    name: "Combobox",
    category: Inputs,
    summary: "Combobox and tokens.",
  },
  {
    id: "field",
    name: "Field",
    category: Inputs,
    summary: "Validated text field.",
  },
  {
    id: "text-area",
    name: "TextArea",
    category: Inputs,
    summary: "Multi-line text.",
  },
  { id: "slider", name: "Slider", category: Inputs, summary: "Slider bar.", },
  {
    id: "search",
    name: "SearchField",
    category: Inputs,
    summary: "Search field.",
  },
  {
    id: "otp-input",
    name: "OtpInput",
    category: Inputs,
    summary: "OTP digits.",
  },
  {
    id: "date-picker",
    name: "DatePicker",
    category: Inputs,
    summary: "Date picker.",
  },
  {
    id: "time-field",
    name: "TimeField",
    category: Inputs,
    summary: "Time field.",
  },
  {
    id: "color-picker",
    name: "ColorPicker",
    category: Inputs,
    summary: "Color picker.",
  },
  {
    id: "secure-field",
    name: "SecureField",
    category: Inputs,
    summary: "Password field.",
  },
  {
    id: "number-input",
    name: "NumberInput",
    category: Inputs,
    summary: "Number input.",
  },
  {
    id: "progress",
    name: "ProgressBar",
    category: Data,
    summary: "Progress bar.",
  },
  {
    id: "progress-ring",
    name: "ProgressRing",
    category: Data,
    summary: "Progress ring.",
  },
  { id: "spinner", name: "Spinner", category: Data, summary: "Spinner.", },
  {
    id: "callout",
    name: "Callout",
    category: Data,
    summary: "Callout banner.",
  },
  { id: "toast", name: "ToastBanner", category: Overlays, summary: "Toast.", },
  {
    id: "empty-state",
    name: "EmptyState",
    category: Data,
    summary: "Empty state.",
  },
  { id: "status", name: "StatusDot", category: Data, summary: "Status dot.", },
  { id: "menu", name: "MenuPopup", category: Overlays, summary: "Menu.", },
  {
    id: "context-menu",
    name: "ContextMenu",
    category: Overlays,
    summary: "Context menu.",
  },
  { id: "popover", name: "Popover", category: Overlays, summary: "Popover.", },
  {
    id: "hover-card",
    name: "HoverCard",
    category: Overlays,
    summary: "Hover card.",
  },
  { id: "tooltip", name: "Tooltip", category: Overlays, summary: "Tooltip.", },
  { id: "modal", name: "ModalDialog", category: Overlays, summary: "Modal.", },
  {
    id: "command-palette",
    name: "CommandPalette",
    category: Actions,
    summary: "Command palette.",
  },
  {
    id: "shortcut-sheet",
    name: "ShortcutSheet",
    category: Overlays,
    summary: "Shortcut sheet.",
  },
  {
    id: "sheet-panel",
    name: "SheetPanel",
    category: Overlays,
    summary: "Sheet panel.",
  },
  {
    id: "alert-dialog",
    name: "AlertDialog",
    category: Overlays,
    summary: "Alert dialog.",
  },
  {
    id: "breadcrumb",
    name: "Breadcrumb",
    category: Navigation,
    summary: "Breadcrumb.",
  },
  {
    id: "pagination",
    name: "Pagination",
    category: Navigation,
    summary: "Pagination.",
  },
  {
    id: "accordion",
    name: "Accordion",
    category: Navigation,
    summary: "Accordion.",
  },
  {
    id: "collapsible",
    name: "Collapsible",
    category: Navigation,
    summary: "Collapsible.",
  },
  {
    id: "carousel",
    name: "Carousel",
    category: Navigation,
    summary: "Carousel.",
  },
  { id: "menubar", name: "Menubar", category: Actions, summary: "Menubar.", },
  {
    id: "title-bar",
    name: "TitleBar",
    category: Actions,
    summary: "Title bar.",
  },
  {
    id: "toolbar",
    name: "ToolbarHeader",
    category: Actions,
    summary: "Toolbar.",
  },
  {
    id: "sidebar-shell",
    name: "SidebarShell",
    category: Navigation,
    summary: "Sidebar shell.",
  },
  {
    id: "split-view",
    name: "SplitView",
    category: Navigation,
    summary: "Split view.",
  },
  {
    id: "lazy-grid",
    name: "LazyGrid",
    category: Primitives,
    summary: "Lazy grid.",
  },
  {
    id: "reorder",
    name: "Reorder",
    category: Primitives,
    summary: "Reorder list.",
  },
  {
    id: "aspect-ratio-box",
    name: "AspectRatioBox",
    category: Documents,
    summary: "Aspect ratio box.",
  },
  { id: "metric", name: "Metric", category: Data, summary: "Metric card.", },
  {
    id: "key-value-table",
    name: "KeyValueTable",
    category: Data,
    summary: "Key value table.",
  },
  {
    id: "data-table",
    name: "DataTable",
    category: Data,
    summary: "Data table.",
  },
  {
    id: "tree-view",
    name: "TreeView",
    category: Navigation,
    summary: "Tree view.",
  },
  {
    id: "object-inspector",
    name: "ObjectInspector",
    category: Data,
    summary: "Object inspector.",
  },
  {
    id: "drawing-canvas",
    name: "DrawingCanvas",
    category: Primitives,
    summary: "Drawing canvas.",
  },
  { id: "bars", name: "BarChart", category: Data, summary: "Bar chart.", },
  {
    id: "band-bar",
    name: "BandBarChart",
    category: Data,
    summary: "Band bar.",
  },
  {
    id: "line-area",
    name: "LineAreaChart",
    category: Data,
    summary: "Line and area.",
  },
  { id: "pie-chart", name: "PieChart", category: Data, summary: "Pie chart.", },
  {
    id: "stacked-frame",
    name: "StackedBar",
    category: Data,
    summary: "Stacked bar.",
  },
  {
    id: "code-view",
    name: "CodeView",
    category: Documents,
    summary: "Code view.",
  },
  { id: "diff-view", name: "DiffView", category: Data, summary: "Diff view.", },
  {
    id: "markdown-view",
    name: "MarkdownDocument",
    category: Documents,
    summary: "Markdown.",
  },
  {
    id: "math-formula",
    name: "MathFormulaView",
    category: Documents,
    summary: "Math formula.",
  },
  {
    id: "rich-text",
    name: "RichText",
    category: Documents,
    summary: "Rich text.",
  },
  {
    id: "rich-editor-viewport",
    name: "RichEditorViewport",
    category: Documents,
    summary: "Rich editor viewport.",
  },
  {
    id: "terminal-view",
    name: "TerminalView",
    category: Documents,
    summary: "Terminal.",
  },
  {
    id: "message",
    name: "Message",
    category: Documents,
    summary: "Chat message.",
  },
  {
    id: "composer",
    name: "Composer",
    category: Documents,
    summary: "Chat composer.",
  },
  {
    id: "emoji-picker",
    name: "EmojiPicker",
    category: Inputs,
    summary: "Emoji picker.",
  },
  {
    id: "lab-caps-probe",
    name: "Caps probe",
    category: Documents,
    summary: "System caps probe.",
  },
  {
    id: "lab-media-probe",
    name: "Media probe",
    category: Primitives,
    summary: "SVG and RGBA canvas.",
  },
  {
    id: "lab-form-spring-docs",
    name: "Form spring docs",
    category: Documents,
    summary: "Form and spring docs.",
  },
  {
    id: "lab-input-selection",
    name: "Input selection",
    category: Documents,
    summary: "Selection and submit.",
  },
  {
    id: "lab-task-filter",
    name: "Task filter",
    category: Documents,
    summary: "Task filter kit.",
  },
]

///|
pub fn catalog_entries() -> Array[Entry] {
  cached_catalog_entries.copy()
}

///|
pub fn find_entry(id : String) -> Entry? {
  for e in cached_catalog_entries {
    if e.id == id {
      return Some(e)
    }
  }
  None
}

///|
pub fn entries_for_ids(ids : Array[String]) -> Array[Entry] {
  let out : Array[Entry] = []
  for id in ids {
    match find_entry(id) {
      Some(e) => out.push(e)
      None => ()
    }
  }
  out
}

///|
pub fn count_in_category(cat : Category?) -> Int32 {
  match cat {
    None => cached_catalog_entries.length()
    Some(target) => {
      let mut count = 0
      for e in cached_catalog_entries {
        if e.category == target {
          count = count + 1
        }
      }
      count
    }
  }
}

///|
pub fn filter_entries(filter : Category?, query : String) -> Array[Entry] {
  let q = query.trim().to_owned().to_lower()
  let out : Array[Entry] = []
  for e in cached_catalog_entries {
    if q != "" {
      let hay = "\{e.id} \{e.name} \{category_name(e.category)} \{e.summary}".to_lower()
      if hay.contains(q) {
        out.push(e)
      }
    } else {
      match filter {
        None => out.push(e)
        Some(target) => if e.category == target { out.push(e) }
      }
    }
  }
  out
}

///|
/// Deep-page id aliases kept for verify routers (Photos/Chat/…).
pub fn deep_page_id_for_demo(demo_id : String) -> String? {
  match demo_id {
    "photos" => Some("stress-5200")
    "chat" => Some("chat-docs")
    "task-workbench" => Some("task-workbench")
    "button-matrix" => Some("button-matrix")
    "events-nesting" => Some("events-nesting")
    "list" => Some("lists-scale")
    "keyboard" => Some("keyboard-focus")
    "styles" => Some("styles-craft")
    "tailwind" => Some("tailwind-theme")
    "system" => Some("platform-caps")
    "animations" => Some("motion-springs")
    "gestures" => Some("motion-gestures")
    "physics" => Some("motion-presence")
    _ => None
  }
}

///|
/// Verify / composite arenas still addressed by deep page ids.
pub(all) struct DeepPage {
  id : String
  name : String
  group : TopGroup
  summary : String
  badge : String
}

///|
let cached_deep_pages : Array[DeepPage] = [
  {
    id: "stress-5200",
    name: "Photos",
    group: Apps,
    summary: "5,200-row async feed",
    badge: "5.2k",
  },
  {
    id: "task-workbench",
    name: "Task Workbench",
    group: Apps,
    summary: "Task workbench",
    badge: "",
  },
  {
    id: "chat-docs",
    name: "AI Chat",
    group: Apps,
    summary: "Chat + docs",
    badge: "",
  },
  {
    id: "button-matrix",
    name: "Button Matrix",
    group: Elements,
    summary: "Button matrix arena",
    badge: "6x",
  },
  {
    id: "events-nesting",
    name: "Events & Nesting",
    group: Elements,
    summary: "Events arena",
    badge: "7x",
  },
  {
    id: "keyboard-focus",
    name: "Keyboard",
    group: Platform,
    summary: "Keyboard focus arena",
    badge: "",
  },
  {
    id: "lists-scale",
    name: "Lists & Scale",
    group: Elements,
    summary: "List scale arena",
    badge: "1k",
  },
  {
    id: "styles-craft",
    name: "Styles",
    group: Styling,
    summary: "Styles craft",
    badge: "",
  },
  {
    id: "tailwind-theme",
    name: "Tailwind",
    group: Styling,
    summary: "Theme responsive",
    badge: "",
  },
  {
    id: "platform-caps",
    name: "System",
    group: Platform,
    summary: "Platform caps",
    badge: "",
  },
  {
    id: "motion-springs",
    name: "Animations",
    group: Motion,
    summary: "Spring presets",
    badge: "5x",
  },
  {
    id: "motion-presence",
    name: "Physics",
    group: Motion,
    summary: "Presence retire",
    badge: "",
  },
  {
    id: "motion-layout",
    name: "Layout FLIP",
    group: Motion,
    summary: "FLIP layout",
    badge: "FLIP",
  },
  {
    id: "motion-gestures",
    name: "Gestures",
    group: Motion,
    summary: "Gesture physics",
    badge: "drag",
  },
]

///|
pub fn all_deep_pages() -> Array[DeepPage] {
  cached_deep_pages.copy()
}

///|
pub fn find_deep_page(id : String) -> DeepPage? {
  for p in cached_deep_pages {
    if p.id == id {
      return Some(p)
    }
  }
  None
}

///|
pub fn deep_pages_in_group(group : TopGroup) -> Array[DeepPage] {
  let out : Array[DeepPage] = []
  for p in cached_deep_pages {
    if p.group == group {
      out.push(p)
    }
  }
  out
}

///|
pub fn filter_deep_pages(query : String) -> Array[DeepPage] {
  let q = query.trim().to_owned().to_lower()
  if q == "" {
    return []
  }
  let out : Array[DeepPage] = []
  for p in cached_deep_pages {
    let hay = "\{p.id} \{p.name} \{top_group_name(p.group)} \{p.summary}".to_lower()
    if hay.contains(q) {
      out.push(p)
    }
  }
  out
}