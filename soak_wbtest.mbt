///|
/// Strict 30-cycle catalog/scene/theme-switching soak gates for `example-pocket-workbench`,
/// verifying zero linear leak in `topology.slots`, `live_nodes`, and unowned reactive signals.

///|
fn count_workbench_unowned_live_signals() -> Int32 {
  let mut count = 0
  for info in @view.Graph::default_graph().topology().snapshot() {
    if !info.disposed && info.kind == Signal && info.owner < 0 {
      count += 1
    }
  }
  count
}

///|
test "example-pocket-workbench 30-cycle catalog, scene, and theme soak has zero slot or node leaks" {
  @theme.reset_app_theme()
  let mock = @testing.MockNativeHost::new(viewport_w=1180.0, viewport_h=760.0)
  let session = @testing.NativeSession::mount_view(mock.host_ops(), fn() {
    app()
  })
  let mut t = 0.0
  fn step() -> Unit {
    t = t + 16.0
    ignore(session.step_frame(t))
  }
  fn click(tid : String) -> Unit {
    t = t + 16.0
    match mock.node_by_testid(tid) {
      Some(id) => mock.click(id)
      None => ()
    }
    ignore(session.step_frame(t))
  }
  fn run_cycle() -> Unit {
    click("wb-nav-Messaging")
    click("wb-card-cafe")
    click("wb-next-btn")
    click("wb-prev-btn")
    click("wb-back-btn")
    click("wb-theme-btn")
    click("wb-theme-btn")
    click("wb-nav-All")
    step()
    step()
  }

  // Initial settle + 2 warmup cycles matching macOS `--headless --soak 30`.
  step()
  step()
  run_cycle()
  run_cycle()

  let base_topo_slots = @view.Graph::default_graph().topology().slots().0
  let base_unowned = count_workbench_unowned_live_signals()
  let base_live_nodes = mock.live_node_count()

  for _ in 0..<30 {
    run_cycle()
  }

  let final_topo_slots = @view.Graph::default_graph().topology().slots().0
  let final_live_nodes = mock.live_node_count()
  assert_eq(final_topo_slots, base_topo_slots)
  assert_eq(final_live_nodes, base_live_nodes)
  assert_eq(count_workbench_unowned_live_signals(), base_unowned)

  session.close()
  @theme.reset_app_theme()
}

///|
test "example-pocket-workbench all-16-scenes multi-pass soak has zero slot or node leaks" {
  @theme.reset_app_theme()
  let mock = @testing.MockNativeHost::new(viewport_w=1180.0, viewport_h=760.0)
  let session = @testing.NativeSession::mount_view(mock.host_ops(), fn() {
    app()
  })
  let mut t = 0.0
  fn step() -> Unit {
    t = t + 16.0
    ignore(session.step_frame(t))
  }
  fn click(tid : String) -> Unit {
    t = t + 16.0
    match mock.node_by_testid(tid) {
      Some(id) => mock.click(id)
      None => ()
    }
    ignore(session.step_frame(t))
  }
  fn visit_all_scenes() -> Unit {
    click("wb-card-launcher")
    for _ in 0..<16 {
      click("wb-next-btn")
    }
    click("wb-back-btn")
    step()
  }

  step()
  // Warmup pass mounts every scene once.
  visit_all_scenes()
  let base_topo_slots = @view.Graph::default_graph().topology().slots().0
  let base_unowned = count_workbench_unowned_live_signals()
  let base_live_nodes = mock.live_node_count()

  // 3 full passes across all 16 scenes (48 scene transitions) must retain 0 extra slots or nodes.
  for _ in 0..<3 {
    visit_all_scenes()
  }

  let final_topo_slots = @view.Graph::default_graph().topology().slots().0
  let final_live_nodes = mock.live_node_count()
  assert_eq(final_topo_slots, base_topo_slots)
  assert_eq(final_live_nodes, base_live_nodes)
  assert_eq(count_workbench_unowned_live_signals(), base_unowned)

  session.close()
  @theme.reset_app_theme()
}
