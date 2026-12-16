///|
/// Pocket Workbench pure `native+js` MoonBit TEA Program + CoLayer/Native entry.

///|
pub(all) enum WorkbenchMsg {
  SelectAll
  SelectCategory(SceneCategory)
  SetQuery(String)
  OpenScene(String)
  BackToCatalog
  StepNeighbor(Int32)
  ToggleTheme
  CoreMsg(CoreSceneMsg)
  WorkMsg(WorkSceneMsg)
  RichMsg(RichSceneMsg)
}

///|
pub(all) struct WorkbenchModel {
  route : WorkbenchRoute
  filter : SceneCategory?
  query : String
  dark_mode : Bool
  core_launcher : LauncherState
  core_hero : HeroState
  core_cards : CardsState
  core_kit : KitSceneState
  core_motions : MotionsState
  core_music : MusicState
  work_library : LibraryState
  work_stats : StatsState
  work_note : NoteState
  work_tasks : TasksState
  work_notifications : NotificationsState
  work_settings : SettingsState
  rich_im : ImState
  rich_cafe : CafeState
  rich_gallery : GalleryState
  rich_nano : IpodNanoState
}

///|
pub fn initial_workbench_model() -> WorkbenchModel {
  {
    route: Catalog,
    filter: None,
    query: "",
    dark_mode: true,
    core_launcher: initial_launcher_state(),
    core_hero: initial_hero_state(),
    core_cards: initial_cards_state(),
    core_kit: initial_kit_state(),
    core_motions: initial_motions_state(),
    core_music: initial_music_state(),
    work_library: initial_library_state(),
    work_stats: initial_stats_state(),
    work_note: initial_note_state(),
    work_tasks: initial_tasks_state(),
    work_notifications: initial_notifications_state(),
    work_settings: initial_settings_state(),
    rich_im: initial_im_state(),
    rich_cafe: initial_cafe_state(),
    rich_gallery: initial_gallery_state(),
    rich_nano: initial_ipod_nano_state(),
  }
}

///|
pub fn update_workbench(
  ctx : @effect_ui.UpdateCtx[
    Unit,
    WorkbenchModel,
    WorkbenchMsg,
    @effect_ui.NoEnv,
  ],
  msg : WorkbenchMsg,
) -> @effect_ui.UpdateStep[WorkbenchModel, WorkbenchMsg, @effect_ui.NoEnv] {
  let model = ctx.model()
  match msg {
    SelectAll => ctx.set({ ..model, filter: None, query: "", })
    SelectCategory(cat) => ctx.set({ ..model, filter: Some(cat), query: "", })
    SetQuery(q) => ctx.set({ ..model, query: q, })
    OpenScene(id) =>
      match catalog_entry(id) {
        Some(_) => ctx.set({ ..model, route: Scene(id), })
        None => ctx.set(model)
      }
    BackToCatalog => ctx.set({ ..model, route: Catalog, })
    StepNeighbor(delta) =>
      match model.route {
        Catalog => ctx.set(model)
        Scene(cur_id) =>
          match neighbor_scene(cur_id, delta) {
            Some(next) => ctx.set({ ..model, route: Scene(next.id), })
            None => ctx.set(model)
          }
      }
    ToggleTheme => ctx.set({ ..model, dark_mode: !model.dark_mode, })
    CoreMsg(m) =>
      ctx.set({
        ..model,
        core_launcher: update_launcher(m, model.core_launcher),
        core_hero: update_hero(m, model.core_hero),
        core_cards: update_cards(m, model.core_cards),
        core_kit: update_kit_scene(m, model.core_kit),
        core_motions: update_motions(m, model.core_motions),
        core_music: update_music(m, model.core_music),
      })
    WorkMsg(m) =>
      ctx.set({
        ..model,
        work_library: update_library(m, model.work_library),
        work_stats: update_stats(m, model.work_stats),
        work_note: update_note(m, model.work_note),
        work_tasks: update_tasks(m, model.work_tasks),
        work_notifications: update_notifications(m, model.work_notifications),
        work_settings: update_settings(m, model.work_settings),
      })
    RichMsg(m) =>
      ctx.set({
        ..model,
        rich_im: update_im(m, model.rich_im),
        rich_cafe: update_cafe(m, model.rich_cafe),
        rich_gallery: update_gallery(m, model.rich_gallery),
        rich_nano: update_ipod_nano(m, model.rich_nano),
      })
  }
}

///|
fn render_scene_content(
  id : String,
  model : WorkbenchModel,
  dispatch : (WorkbenchMsg) -> Unit,
) -> @view.ViewNode[WorkbenchMsg, @view.NoEnv] {
  let d_core = fn(m : CoreSceneMsg) { dispatch(CoreMsg(m)) }
  let d_work = fn(m : WorkSceneMsg) { dispatch(WorkMsg(m)) }
  let d_rich = fn(m : RichSceneMsg) { dispatch(RichMsg(m)) }
  match id {
    "launcher" =>
      view_launcher(model.core_launcher, d_core).map(fn(m) { CoreMsg(m) })
    "hero" => view_hero(model.core_hero, d_core).map(fn(m) { CoreMsg(m) })
    "cards" => view_cards(model.core_cards, d_core).map(fn(m) { CoreMsg(m) })
    "kit" => view_kit_scene(model.core_kit, d_core).map(fn(m) { CoreMsg(m) })
    "motions" =>
      view_motions(model.core_motions, d_core).map(fn(m) { CoreMsg(m) })
    "music" => view_music(model.core_music, d_core).map(fn(m) { CoreMsg(m) })
    "library" =>
      view_library(model.work_library, d_work).map(fn(m) { WorkMsg(m) })
    "stats" => view_stats(model.work_stats, d_work).map(fn(m) { WorkMsg(m) })
    "note" => view_note(model.work_note, d_work).map(fn(m) { WorkMsg(m) })
    "tasks" => view_tasks(model.work_tasks, d_work).map(fn(m) { WorkMsg(m) })
    "notifications" =>
      view_notifications(model.work_notifications, d_work).map(fn(m) {
        WorkMsg(m)
      })
    "settings" =>
      view_settings(model.work_settings, d_work).map(fn(m) { WorkMsg(m) })
    "im" => view_im(model.rich_im, d_rich).map(fn(m) { RichMsg(m) })
    "cafe" => view_cafe(model.rich_cafe, d_rich).map(fn(m) { RichMsg(m) })
    "gallery" =>
      view_gallery(model.rich_gallery, d_rich).map(fn(m) { RichMsg(m) })
    "ipod-nano" =>
      view_ipod_nano(model.rich_nano, d_rich).map(fn(m) { RichMsg(m) })
    _ => @view.label("Unknown scene: \{id}", class="text-sm text-rose-400")
  }
}

///|
let wb_msg_key : @view.SlotKey[WorkbenchMsg] = @view.SlotKey::new()

///|
fn view_catalog(
  model : WorkbenchModel,
  pal : @theme.SemanticPalette,
  dispatch : (WorkbenchMsg) -> Unit,
) -> @view.ViewNode[WorkbenchMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=wb_msg_key, fn(ctx) {
    let query_empty = model.query.trim().length() == 0
    let nav_chips : Array[@view.ViewNode[WorkbenchMsg, @view.NoEnv]] = [
      @components.chip(
        ctx,
        "All (\{count_in_category(None)})",
        selected=query_empty && model.filter is None,
        on_press=fn() { dispatch(SelectAll) },
        testid="wb-nav-All",
      ),
    ]
    for cat in all_categories() {
      let cname = category_name(cat)
      let c = cat
      let is_sel = query_empty && model.filter == Some(cat)
      nav_chips.push(
        @components.chip(
          ctx,
          "\{cname} (\{count_in_category(Some(cat))})",
          selected=is_sel,
          on_press=fn() { dispatch(SelectCategory(c)) },
          testid="wb-nav-\{cname}",
        ),
      )
    }

    let visible = filter_entries(model.filter, model.query)
    let cards : Array[@view.ViewNode[WorkbenchMsg, @view.NoEnv]] = []
    let panel_bg = "bg-[\{@components.hex6(pal.panel)}]"
    let label_fg = "text-[\{@components.hex6(pal.label)}]"
    let muted_fg = "text-[\{@components.hex6(pal.muted)}]"
    for entry in visible {
      let eid = entry.id
      cards.push(
        @view.box(
          testid="wb-card-\{eid}",
          class="w-60 rounded-xl p-3 gap-1 \{panel_bg}",
          on_press=OpenScene(eid),
          [
            @view.hstack(class="w-full items-center justify-between", [
              @view.label(entry.title, class="text-sm font-bold \{label_fg}"),
              @components.badge(
                ctx,
                label=category_name(entry.category),
                tone="info",
              ),
            ]),
            @view.label(entry.summary, class="text-xs \{muted_fg}"),
            @view.label(
              "\{entry.width}x\{entry.height} · Open scene",
              class="text-xs text-sky-400",
            ),
          ],
        ),
      )
    }

    let grid_node = if cards.length() == 0 {
      @view.label(
        "No scenes match your filter.",
        class="text-sm text-slate-400",
        testid="wb-empty",
      )
    } else {
      @view.hstack(class="flex-wrap gap-3", cards)
    }

    @view.vstack(
      testid="wb-root",
      class="w-full h-full flex-col bg-[\{@components.hex6(pal.canvas)}]",
      [
        @view.hstack(
          class="h-12 w-full px-4 items-center gap-3 bg-[\{@components.hex6(pal.surface)}]",
          [
            @view.label(
              "Pocket Workbench",
              class="text-sm font-bold \{label_fg}",
              testid="wb-title",
            ),
            @view.text_field(
              value=model.query,
              placeholder="Search 16 pocket scenes...",
              class="flex-1 h-8 px-3 rounded-md bg-slate-800 text-white text-xs",
              on_edit=fn(v) { SetQuery(v) },
              testid="wb-search",
            ),
            @view.label(
              "\{visible.length()} / 16 scenes",
              class="text-xs text-slate-400",
              testid="wb-count",
            ),
            @components.button(
              ctx,
              if model.dark_mode {
                "Light"
              } else {
                "Dark"
              },
              size="sm",
              variant="secondary",
              on_press_msg=ToggleTheme,
              msg_key=wb_msg_key,
              testid="wb-theme-btn",
            ),
          ],
        ),
        @components.divider(),
        @view.hstack(
          class="w-full px-4 py-2 gap-2 flex-wrap \{panel_bg}",
          nav_chips,
        ),
        @components.divider(),
        @view.scroll(class="flex-1 p-4 gap-3", [
          @view.label(
            "POCKET WORKBENCH · PURE NATIVE+JS MOONBIT",
            class="text-xs text-sky-400 font-bold",
          ),
          grid_node,
        ]),
      ],
    )
  })
}

///|
fn view_scene_stage(
  scene_id : String,
  model : WorkbenchModel,
  pal : @theme.SemanticPalette,
  dispatch : (WorkbenchMsg) -> Unit,
) -> @view.ViewNode[WorkbenchMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=wb_msg_key, fn(ctx) {
    let entry = catalog_entry(scene_id)
    let title = match entry {
      Some(e) => e.title
      None => scene_id
    }
    let dims = match entry {
      Some(e) => "\{e.width}x\{e.height}"
      None => "480x272"
    }
    let framed = match entry {
      Some(e) => e.fit == Frame
      None => true
    }
    let stage_content = render_scene_content(scene_id, model, dispatch)
    let stage_box = if framed {
      let w = match entry {
        Some(e) => e.width.to_double()
        None => 480.0
      }
      let h = match entry {
        Some(e) => e.height.to_double()
        None => 272.0
      }
      @view.vstack(class="flex-1 w-full items-center justify-center", [
        @view.vstack(class="rounded-xl overflow-hidden", width=w, height=h, [
          stage_content,
        ]),
      ])
    } else {
      @view.vstack(class="flex-1 w-full h-full overflow-hidden", [stage_content])
    }

    @view.vstack(
      testid="wb-stage-root",
      class="w-full h-full flex-col bg-[\{@components.hex6(pal.canvas)}]",
      [
        @view.hstack(
          class="h-11 w-full px-3 items-center justify-between bg-[\{@components.hex6(pal.surface)}]",
          [
            @view.hstack(class="gap-2 items-center", [
              @components.button(
                ctx,
                "Catalog",
                size="sm",
                variant="secondary",
                on_press_msg=BackToCatalog,
                msg_key=wb_msg_key,
                testid="wb-back-btn",
              ),
              @components.button(
                ctx,
                "Prev",
                size="sm",
                variant="ghost",
                on_press_msg=StepNeighbor(-1),
                msg_key=wb_msg_key,
                testid="wb-prev-btn",
              ),
              @components.button(
                ctx,
                "Next",
                size="sm",
                variant="ghost",
                on_press_msg=StepNeighbor(1),
                msg_key=wb_msg_key,
                testid="wb-next-btn",
              ),
            ]),
            @view.hstack(class="gap-2 items-center", [
              @view.label(
                title,
                class="text-sm font-bold text-[\{@components.hex6(pal.label)}]",
                testid="wb-scene-title",
              ),
              @components.badge(ctx, label=dims, tone="neutral"),
            ]),
          ],
        ),
        @components.divider(),
        stage_box,
      ],
    )
  })
}

///|
pub fn view_workbench(
  model : WorkbenchModel,
  dispatch : (WorkbenchMsg) -> Unit,
) -> @view.ViewNode[WorkbenchMsg, @view.NoEnv] {
  let scheme : @theme.ResolvedScheme = if model.dark_mode {
    Dark
  } else {
    Light
  }
  let pal = @theme.resolve_palette(Apple, scheme)
  match model.route {
    Catalog => view_catalog(model, pal, dispatch)
    Scene(id) => view_scene_stage(id, model, pal, dispatch)
  }
}

///|
pub fn workbench_comp() -> @effect_ui.UiComp[
  Unit,
  WorkbenchModel,
  WorkbenchMsg,
  @effect_ui.NoEnv,
] {
  let dispatch_ref : Ref[((WorkbenchMsg) -> Unit)?] = { val: None, }
  @effect_ui.unit_component(
    "PocketWorkbench",
    shares=[@components.app_kit_env_share()],
    init=fn(ctx) { ctx.set(initial_workbench_model()) },
    update=update_workbench,
    view=fn(_ctx, model) {
      view_workbench(model, fn(msg) {
        match dispatch_ref.val {
          Some(d) => d(msg)
          None => ()
        }
      })
    },
    subscriptions=fn(_) {
      [
        @effect_ui.sub_sync("wb-dispatch", fn(d) {
          dispatch_ref.val = Some(d)
          fn() { dispatch_ref.val = None }
        }),
      ]
    },
  )
}

///|
pub fn app() -> @view.ViewNode[Unit, @view.NoEnv] {
  @effect_ui.ViewCtx::make(()).child(workbench_comp(), ())
}
