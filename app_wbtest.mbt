///|
test "catalog covers all 16 scenes across 6 categories with filtering and wraparound" {
  let all = catalog_entries()
  assert_eq(all.length(), 16)
  assert_eq(all_categories().length(), 6)
  assert_eq(catalog_by_category().length(), 6)
  assert_eq(count_in_category(None), 16)

  let expected_ids = [
    "launcher", "hero", "cards", "kit", "motions", "music", "library", "stats", "note",
    "tasks", "notifications", "settings", "im", "cafe", "gallery", "ipod-nano",
  ]
  for id in expected_ids {
    assert_true(catalog_entry(id) is Some(_))
  }

  let messaging = filter_entries(Some(Messaging), "")
  assert_eq(messaging.length(), 2)
  let search_ipod = filter_entries(None, "ipod")
  assert_eq(search_ipod.length(), 1)
  assert_eq(search_ipod[0].id, "ipod-nano")

  assert_eq(neighbor_scene("launcher", -1).unwrap().id, "ipod-nano")
  assert_eq(neighbor_scene("ipod-nano", 1).unwrap().id, "launcher")
}

///|
test "Effect UI navigation mounts all 16 scenes, routes Prev/Next, and returns to catalog" {
  let engine = @effect_ui.TestEngine::new()
  let rt = engine.mount(workbench_comp())

  assert_eq(
    engine.text_of(engine.find_by_test_id("wb-title").unwrap()),
    "Pocket Workbench",
  )
  assert_true(engine.find_by_test_id("wb-card-launcher") is Some(_))

  assert_true(engine.input("wb-search", "cafe"))
  assert_true(engine.find_by_test_id("wb-card-cafe") is Some(_))
  assert_true(engine.find_by_test_id("wb-card-hero") is None)

  assert_true(engine.click("wb-card-cafe"))
  assert_eq(
    engine.text_of(engine.find_by_test_id("wb-scene-title").unwrap()),
    "Café",
  )
  assert_true(engine.find_by_test_id("scene-cafe") is Some(_))

  assert_true(engine.click("wb-next-btn"))
  assert_true(rt.current_model().route == Scene("music"))
  assert_true(engine.click("wb-prev-btn"))
  assert_true(rt.current_model().route == Scene("cafe"))
  assert_true(engine.click("wb-back-btn"))
  assert_true(rt.current_model().route == Catalog)

  for entry in catalog_entries() {
    rt.dispatch(OpenScene(entry.id))
    assert_true(rt.current_model().route == Scene(entry.id))
    assert_true(engine.find_by_test_id("scene-" + entry.id) is Some(_))
  }
  rt.unmount()
}

///|
test "IM store, drafts, failed send retry, typing, reactions, and history load" {
  let mut im = initial_im_state()
  assert_eq(im.convos.length(), 4)
  assert_eq(im.convos[2].unread, 1)

  im = update_im(ImOpenConvo("nova"), im)
  assert_eq(im.active_id, Some("nova"))
  assert_eq(im.convos[2].unread, 0)

  im = update_im(ImSetDraft("hello nova"), im)
  assert_eq(im.convos[2].draft, "hello nova")
  im = update_im(ImBackToList, im)
  im = update_im(ImOpenConvo("nova"), im)
  assert_eq(im.convos[2].draft, "hello nova")

  im = update_im(ImSend(true), im)
  let failed_id = im.convos[2].msgs[im.convos[2].msgs.length() - 1].id
  assert_eq(im.convos[2].msgs[im.convos[2].msgs.length() - 1].state, "failed")
  im = update_im(ImRetry(failed_id), im)
  assert_eq(im.convos[2].msgs[im.convos[2].msgs.length() - 1].state, "sent")

  im = update_im(ImToggleTyping, im)
  assert_eq(im.convos[2].typing, Some("NOVA"))
  im = update_im(ImReact(failed_id, "❤"), im)
  assert_eq(im.convos[2].msgs[im.convos[2].msgs.length() - 1].reaction, "❤")

  im = update_im(ImOpenConvo("maya"), im)
  let before_maya = im.convos[0].msgs.length()
  im = update_im(ImLoadOlder, im)
  assert_eq(im.convos[0].msgs.length(), before_maya + 1)
  assert_eq(im.convos[0].has_more, false)
}

///|
test "Cafe simulation, iPod nano, Note, Tasks, Stats, Notifications, Settings, and core scenes" {
  let mut cafe = initial_cafe_state()
  cafe = update_cafe(CafeAddDrink(0), cafe)
  cafe = update_cafe(CafeAddDrink(1), cafe)
  cafe = update_cafe(CafeSelectTable(3), cafe)
  assert_eq(cafe_total_cents(cafe), 750)
  cafe = update_cafe(CafePlaceOrder, cafe)
  assert_true(cafe.phase == Placing)
  cafe = update_cafe(CafeConfirmOrder, cafe)
  assert_true(cafe.phase == Confirmed)
  assert_eq(cafe.receipt_no, 1042)
  assert_eq(cafe.eta_min, 6)
  cafe = update_cafe(CafeResetOrder, cafe)
  assert_true(cafe.phase == Menu)
  assert_eq(cafe.orders_placed, 1)

  let mut nano = initial_ipod_nano_state()
  nano = update_ipod_nano(NanoSelect, nano)
  assert_true(nano.screen == Music)
  nano = update_ipod_nano(NanoWheel(3), nano)
  nano = update_ipod_nano(NanoSelect, nano)
  assert_true(nano.screen == Songs)
  nano = update_ipod_nano(NanoWheel(1), nano)
  nano = update_ipod_nano(NanoSelect, nano)
  assert_true(nano.screen == NowPlaying)
  assert_eq(nano.track_index, 1)
  assert_eq(nano.playing, true)
  nano = update_ipod_nano(NanoTick(24000), nano)
  assert_eq(nano.track_index, 2)
  nano = update_ipod_nano(NanoBack, nano)
  assert_true(nano.screen == Songs)
  assert_eq(format_nano_time(65999), "1:05")

  let mut note = initial_note_state()
  assert_true(note_count_matches(note.doc, "MoonBit") >= 1)
  note = update_note(NoteReplaceAll, note)
  assert_eq(note_count_matches(note.doc, "MoonBit"), 0)
  note = update_note(NoteUndo, note)
  assert_true(note_count_matches(note.doc, "MoonBit") >= 1)
  note = update_note(NoteRedo, note)
  assert_eq(note_count_matches(note.doc, "MoonBit"), 0)

  let mut tasks = initial_tasks_state()
  assert_eq(tasks_remaining(tasks.todos), 2)
  tasks = update_tasks(TasksAddDraft, tasks)
  assert_eq(tasks_remaining(tasks.todos), 3)
  tasks = update_tasks(TasksClearDone, tasks)
  assert_eq(tasks.todos.length(), 3)

  let mut notif = initial_notifications_state()
  assert_eq(notif.items.length(), 4)
  notif = update_notifications(NotifDismiss("update"), notif)
  assert_eq(notif.items.length(), 3)
  notif = update_notifications(NotifRestoreAll, notif)
  assert_eq(notif.items.length(), 4)

  let mut settings = initial_settings_state()
  settings = update_settings(SettingsCycleBrightness, settings)
  assert_eq(settings.brightness, 4)
  settings = update_settings(SettingsPickTheme("emerald"), settings)
  assert_eq(settings.theme_name, "emerald")

  let mut stats = initial_stats_state()
  stats = update_stats(StatsSetTab(1), stats)
  assert_eq(stats.tab, 1)

  let mut lib = initial_library_state()
  lib = update_library(LibraryOpen(0), lib)
  assert_true(lib.screen == Loading)
  lib = update_library(LibraryAdvanceLoad, lib)
  lib = update_library(LibraryAdvanceLoad, lib)
  assert_true(lib.screen == Detail)

  let mut kit = initial_kit_state()
  kit = update_kit_scene(KitSetDraft("hi kit"), kit)
  kit = update_kit_scene(KitSendChat, kit)
  assert_eq(kit.threads[0].messages.length(), 7)

  let mut music = initial_music_state()
  music = update_music(MusicStepTrack(1), music)
  assert_eq(music.track_idx, 1)

  let mut gallery = initial_gallery_state()
  gallery = update_gallery(GalleryCycleShader, gallery)
  assert_eq(gallery.shader_idx, 1)

  let mut launcher = initial_launcher_state()
  launcher = update_launcher(LauncherMove(1), launcher)
  launcher = update_launcher(LauncherLaunch, launcher)
  assert_eq(launcher.launched_output, "cursor-main")
}

///|
test "NativeSession mounts pocket-workbench on ui-host without errors" {
  @theme.reset_app_theme()
  let mock = @testing.MockNativeHost::new(viewport_w=1180.0, viewport_h=760.0)
  let session = @testing.NativeSession::mount_view(mock.host_ops(), fn() {
    app()
  })
  ignore(session.step_frame(16.0))
  assert_true(mock.snapshot_json().stringify().contains("Pocket Workbench"))
  session.close()
}
