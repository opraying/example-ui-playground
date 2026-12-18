# UI kit ↔ playground coverage

Living specification of `holt/components`, `holt/components/macos`, and Wave 10 deep verification coverage in `example-ui-playground`.
`example-ui-playground` runs as a pure `native+js` MoonBit TEA application (`catalog.mbt`, `hud.mbt`, `demos.mbt`, `demos_pro.mbt`, `demos_lab.mbt`, `demos_verify_events.mbt`, `demos_verify_engine.mbt`, `l10n.mbt`, `app.mbt`) over `holt/view`, `holt/base/state`, `holt/components`, `holt/components/macos`, `holt/style`, `holt/form`, `holt/motion`, `holt/nav/router`, `holt/style/theme`, `holt/chart`, `holt/core`, `holt/icons`, `verx/capabilities`, and `verx/capabilities/fs`.

```bash
moon test --deny-warn example-ui-playground --target native
moon test --deny-warn example-ui-playground --target js
./toolchain/scripts/verx build example-ui-playground --platform macos
./toolchain/scripts/verx render example-ui-playground --frames 4 --json
example-ui-playground/.build/out/macos/HoltUiPlayground.app/Contents/MacOS/HoltUiPlayground --headless --soak 30
example-ui-playground/.build/out/macos/HoltUiPlayground.app/Contents/MacOS/HoltUiPlayground --headless --stress --soak 30
```

## Snapshot (`Wave 13 Motion Showcase + Wave 10 Flagship Gallery + Phase 8 Pro`)

| Inventory Metric | Count |
| :--- | ---: |
| Five top-level navigation groups (`Apps`, `Elements`, `Styling`, `Platform`, `Motion`) | 5 |
| Deep verification & Motion Showcase pages (`demos_verify_events.mbt` + `demos_verify_engine.mbt` + `demos_motion.mbt`) | 14 |
| Kit catalog entries mounted in `example-ui-playground/catalog.mbt` | 98 |
| Total interactive items (98 Kit specimens + 14 deep verification & Motion Showcase pages) | 112 |
| Kit categories covered (`Button`, `Display`, `Choice`, `Input`, `Feedback`, `Overlay`, `Navigation`, `Layout`, `Data`, `Charts`, `Editor`, `Chat`, `Lab`) | 13 |
| Live DesignSystem presets switchable in footer `SettingsMenu` (`Default`, `Shadcn`, `8-bit`) | 3 |
| Floating `pointer-events-none` Perf & Reactive HUD (`hud.mbt`) | 1 |
| Unwired `holt/components` or Motion gaps | 0 |

## Kit additions (E4c / §6.6) — `kit_additions_demo.mbt`

| Sidebar page | Specimen IDs | Kit APIs | Notes |
| :--- | :--- | :--- | :--- |
| Elements · Actions › Toolbar | `kit-toolbar` (+ `toolbar`, `title-bar`) | `toolbar` (`leading` / `title` / `trailing`, `placement=Bottom` as a status bar) | `toolbar_header` kept as the second card |
| Elements · Data › List rows | `list-section` | `list_section`, `list_row` (`detail`, `subtitle`, `chevron`, `disabled`, `selected`, `compact`) | |
| Elements · Data › Meter & Rating | `meter`, `rating`, `page-indicator` | `meter` (`low` / `high` / `optimum` tones), `rating` (+ `read_only`), `page_indicator` | Rating / dots are controlled: model `rating_val` / `dots_page` |
| Elements · Primitives › Pull to refresh | `pull-to-refresh` | `pull_to_refresh` (`refreshing`, `title`, `on_refresh`) | Refresh / Finish buttons drive model `ptr_refreshing` |
| Elements · Inputs › Token input | `token-input` | `token_input` (`on_add` / `on_remove`) | |

`key-value-table` (formerly mislabelled `meter`) still renders `key_value_table`.

## Wave 10 Deep Verification Pages (`example-ui-playground/catalog.mbt`)

| Top Group | Deep Page IDs | Verification Coverage (`demos_verify_events.mbt` / `demos_verify_engine.mbt`) |
| :--- | :--- | :--- |
| Apps (3) | `stress-5200`, `task-workbench`, `chat-docs` | Embedded 5,200-row async image+text VirtualList (`stress.mbt`), filterable Task Workbench + Form validation, composite Chat thread + RichEditor/Markdown docs |
| Elements · Primitives (4) | `button-matrix`, `events-nesting`, `keyboard-focus`, `lists-scale` | 6-state button matrix + anti-reentrancy + Styled vs `native=true` + truncation/a11y; 3-layer bubbling/`stop_propagation`, `pointer-events` (`auto`/`none`/`box-none`), `overflow-hidden` clip guard, `hitFlags`, 8-level nesting + width slider, 4-layer OverlayStack, `aboveNatives`; shortcut combos, capture vs parent bubbling, Tab order, native Input ownership, `SelectionShape`/3-tier copy; 1,000-row `ProjectedList` + O(1) keyed selection ($\le 2$ row evals), `LazyGrid` + `ReorderController`, 50-item `lazy_input` preview/materialize arena |
| Styling (2) | `styles-craft`, `tailwind-theme` | Anti-blur 4 iron laws (1px hairline, 10 seamless dual-edge columns, `shadowPath`, 1px offscreen moat), Baked Glass 9-slice cards, 11-cell Conformance preview; zero-layout `ColorOnlyThemePass` vs `LocalePass` with focus & state retention + responsive breakpoint readout |
| Platform (2) | `platform-caps`, `apple-platform` | `sys_info`, KV/Secret/Clipboard, `FileSandbox`, hidden-tab 24px image downgrade simulation, safe-state interactive `Media & WebView` cards (`@view.video` / `@view.webview`), inline SVG + RGBA Canvas, `ReadyGate(300ms / 1500ms)`, `NativeSplit` toggle, plus Apple Platform Lab (`apple_platform.mbt`: Actions, Appearance, Privacy, Observe, Defaults, Host sandbox/DB counter, knob clamp, i18n `en`/`zh-Hans`/`zh-TW`/`ja`) |
| Motion (4) | `motion-springs`, `motion-presence`, `motion-layout`, `motion-gestures` | 5 restrained spring presets (`snappy`/`bouncy`/`gentle`/`smooth`/`interactive`) + `play_in_ms` periodic spring + live `reduce_motion` toggle; `Fade`/`Grow`/`Pop`/`Slide` enter/exit & `retire` protection with rapid-toggle zero-zombie verification; FLIP layout reorder, expand/collapse & Tab indicator slide with mid-flight `presentation_frame` handoff; interactive drag arena with spring rebound, velocity handoff & `@motion.pressable_motion` |

## In the Gallery (`example-ui-playground/catalog.mbt`)

| Category | Specimen IDs | `holt/components` & `holt/components/macos` APIs Wired (`demos.mbt` / `demos_pro.mbt`) |
| :--- | :--- | :--- |
| Button (7) | `button`, `macos-glass`, `icon-button`, `copy-button`, `chip`, `stepper`, `segmented` | `@kit.button` (`"primary"`/`"secondary"`/`"outline"`/`"ghost"`/`"destructive"`), `@macos.glass_panel`, `@kit.switch_control(native=true)`, `@kit.checkbox(native=true)`, `@kit.slider_bar(native=true)`, `@kit.progress_bar(native=true)`, `@kit.icon_by_name`, `@kit.chip`, `@kit.stepper_control`, `@kit.segmented_control` |
| Display (11) | `label`, `badge`, `avatar`, `icon`, `kbd`, `card`, `separator`, `skeleton`, `date-badge`, `avatar-group`, `link-view` | `@kit.badge`, `@kit.avatar`, `@kit.avatar_group`, `@kit.link_view`, `@kit.icon_view`, `@kit.icon_by_name`, `@kit.card`, `@kit.divider`, `@kit.formatted_date_badge` |
| Choice (7) | `switch`, `checkbox`, `radio`, `toggle-group`, `tabs`, `select`, `combobox` | `@kit.switch_control`, `@kit.checkbox`, `@kit.radio_group`, `@kit.toggle_group`, `@kit.tabs_bar`, `@kit.select_dropdown`, `@kit.combobox`, `@kit.token_field` |
| Input (10) | `field`, `text-area`, `slider`, `search`, `otp-input`, `date-picker`, `time-field`, `color-picker`, `secure-field`, `number-input` | `@kit.form_text_input`, `@kit.text_area`, `@kit.slider_bar`, `@kit.otp_input`, `@kit.date_picker`, `@kit.calendar_grid`, `@kit.time_field`, `@kit.color_picker`, `@kit.secure_field`, `@kit.number_input` |
| Feedback (7) | `progress`, `progress-ring`, `spinner`, `callout`, `toast`, `empty-state`, `status` | `@kit.progress_bar`, `@kit.progress_ring`, `@kit.spinner`, `@kit.callout`, `@kit.toast_banner`, `@kit.empty_state`, `@kit.badge` |
| Overlay (10) | `menu`, `context-menu`, `popover`, `hover-card`, `tooltip`, `modal`, `command-palette`, `shortcut-sheet`, `sheet-panel`, `alert-dialog` | `@kit.menu_popup`, `@kit.context_menu`, `@kit.popover`, `@kit.hover_card`, `@kit.tooltip`, `@kit.modal_dialog`, `@kit.command_palette`, `@kit.shortcut_sheet`, `@kit.sheet_panel`, `@kit.alert_dialog` |
| Navigation (6) | `breadcrumb`, `pagination`, `accordion`, `collapsible`, `carousel`, `menubar` | `@kit.breadcrumb_bar`, `@kit.pagination`, `@kit.accordion_item`, `@kit.collapsible`, `@kit.carousel`, `@kit.menubar` |
| Layout (7) | `title-bar`, `toolbar`, `sidebar-shell`, `split-view`, `lazy-grid`, `reorder`, `aspect-ratio-box` | `@kit.title_bar`, `@kit.toolbar_header`, `@kit.sidebar_shell`, `@kit.split_view`, `@kit.dock_area`, `@kit.lazy_grid`, `@kit.reorderable_list`, `@kit.aspect_ratio_box` |
| Data (6) | `metric`, `meter`, `data-table`, `tree-view`, `object-inspector`, `drawing-canvas` | `@kit.metric_card`, `@kit.stat_card`, `@kit.key_value_table`, `@kit.data_table`, `@kit.tree_view`, `@kit.object_inspector`, `@kit.drawing_canvas` |
| Charts (5) | `bars`, `band-bar`, `line-area`, `pie-chart`, `stacked-frame` | `@kit.bar_chart`, `@kit.band_bar_chart`, `@kit.line_chart`, `@kit.area_chart`, `@kit.pie_chart`, `@kit.stacked_bar`, `@kit.frame_timeline` |
| Editor (7) | `code-view`, `diff-view`, `markdown-view`, `math-formula`, `rich-text`, `rich-editor-viewport`, `terminal-view` | `@kit.code_view`, `@kit.diff_view`, `@kit.markdown_document`, `@kit.math_formula_view`, `@kit.rich_text_view`, `@kit.rich_editor_view`, `@kit.rich_editor_viewport`, `@kit.terminal_view` |
| Chat (3) | `message`, `composer`, `emoji-picker` | `@kit.callout`, `@kit.button`, `@app.input`, `@kit.emoji_picker` |
| Lab (5) | `lab-caps-probe`, `lab-media-probe`, `lab-form-spring-docs`, `lab-input-selection`, `lab-task-filter` | `@caps.{sys_info, kv_*, secret_*, clipboard_*}`, `@sandbox.FileSandbox`, `@view.{image, canvas, input, on_selection, show}`, `@form.{Form, Field}`, `@motion.MotionValue`, `@components.{text_input_field, markdown_document}` |

All Wave-3 `holt/components` widgets (`rich_editor_viewport` and `object_inspector`) and all system/media/form/spring/selection/task/HTTP/caps Lab specimens are wired in `example-ui-playground`.
