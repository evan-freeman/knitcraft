(function () {
  "use strict";

  const calc = window.KnitCraftCalculators;
  const engine = window.KnitCraftCounterEngine;
  const store = window.KnitCraftStoreFactory.createStore(window.KNITCRAFT_SEED, engine);
  const art = window.KnitCraftCanvasArt;

  const STATUS_META = {
    planned: { label: "Planned", cls: "pill-slate", hex: "#4E6070" },
    inProgress: { label: "In Progress", cls: "pill-accent", hex: "#B85D43" },
    paused: { label: "Paused", cls: "pill-ochre", hex: "#C78D3B" },
    completed: { label: "Completed", cls: "pill-sage", hex: "#5E7A66" }
  };

  const NEEDLE_TYPES = [
    { id: "circular", name: "Circular Needles", short: "Circular" },
    { id: "straight", name: "Straight Needles", short: "Straight" },
    { id: "doublePointed", name: "Double-Pointed (DPN)", short: "DPN" },
    { id: "interchangeable", name: "Interchangeable Set", short: "Interchangeable" },
    { id: "crochetHook", name: "Crochet Hooks", short: "Hook" }
  ];

  const ui = {
    tab: "projects", // projects | stash | guides | tools
    viewport: "phone",
    projectFilter: "all",
    projectSearch: "",
    activeProjectId: null,
    stashSection: "yarns", // yarns | needles | shopping
    guideSection: "tutorials", // tutorials | stitches | abbreviations
    activeGuideId: null,
    guideChecklistMode: false,
    activePatternId: null,
    abbrSearch: "",
    toolTab: "counter", // counter | gauge | yardage | needles
    calc: {
      unit: "in", sts: 18, rows: 24, swatch: 4, width: 20, length: 60, multiple: 2,
      projType: "beanie", weight: 4, size: "medium", ydsPerSkein: 218, buffer: true,
      origSkeins: 4, origYds: 218, subYds: 190, origWeight: 4, subWeight: 4,
      sliderMM: 5.0
    },
    focusProjectId: null,
    timerRunning: false,
    timerHandle: null,
    sessionSeconds: 0,
    sessionRowsDelta: 0,
    wakeLockEnabled: true,
    wakeLockSentinel: null,
    backupMsg: "",
    backupErr: false
  };

  const esc = (s) => String(s ?? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");

  const fmtPrice = (n) => "$" + Number(n || 0).toFixed(2);
  const fmtSkeins = (n) => (Number(n) % 1 === 0 ? String(Number(n)) : Number(n).toFixed(1));

  function fmtDuration(seconds) {
    const s = Math.max(0, Math.round(seconds || 0));
    const h = Math.floor(s / 3600);
    const m = Math.floor((s % 3600) / 60);
    const rem = s % 60;
    if (h > 0) return `${h}h ${String(m).padStart(2, "0")}m`;
    return `${m}:${String(rem).padStart(2, "0")}`;
  }

  function minutesPerRowText(proj) {
    if (!(proj.totalTrackedSeconds > 0) || !(proj.trackedRowsLogged > 0)) return null;
    return `${((proj.totalTrackedSeconds / 60) / proj.trackedRowsLogged).toFixed(1)} min/row`;
  }

  function projectOverallProgress(p) {
    if (p.status === "completed") return 1;
    const rowRatio = p.counter.targetRows > 0 ? Math.min(1, p.counter.currentRow / p.counter.targetRows) : 0;
    if (!p.steps.length) return rowRatio;
    const done = p.steps.filter(s => s.isCompleted).length;
    return (done / p.steps.length) * 0.65 + rowRatio * 0.35;
  }

  let toastTimer = null;
  function showToast(msg) {
    const root = document.getElementById("toast-root");
    root.innerHTML = `<div class="toast">${esc(msg)}</div>`;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => { root.innerHTML = ""; }, 2600);
  }

  // =========================================================================
  // Wake Lock & Session Timer
  // =========================================================================
  async function syncWakeLock() {
    if (!ui.focusProjectId || !ui.wakeLockEnabled) {
      if (ui.wakeLockSentinel) {
        try { await ui.wakeLockSentinel.release(); } catch {}
        ui.wakeLockSentinel = null;
      }
      return;
    }
    if (navigator.wakeLock && typeof navigator.wakeLock.request === "function") {
      try {
        ui.wakeLockSentinel = await navigator.wakeLock.request("screen");
      } catch {
        ui.wakeLockSentinel = null;
      }
    }
  }

  function commitPendingSession() {
    if (!ui.focusProjectId) return;
    if (ui.sessionSeconds > 0 || ui.sessionRowsDelta > 0) {
      store.recordSessionTime(ui.focusProjectId, ui.sessionSeconds, ui.sessionRowsDelta);
      ui.sessionSeconds = 0;
      ui.sessionRowsDelta = 0;
    }
  }

  function stopTimer() {
    ui.timerRunning = false;
    if (ui.timerHandle) {
      clearInterval(ui.timerHandle);
      ui.timerHandle = null;
    }
    commitPendingSession();
  }

  // =========================================================================
  // Render Root
  // =========================================================================
  function render() {
    renderTabBar();
    const root = document.getElementById("app-root");
    if (ui.tab === "projects") {
      root.innerHTML = ui.activeProjectId ? renderProjectDetail(ui.activeProjectId) : renderProjectsTab();
    } else if (ui.tab === "stash") {
      root.innerHTML = renderStashTab();
    } else if (ui.tab === "guides") {
      if (ui.activeGuideId) root.innerHTML = renderGuideDetail(ui.activeGuideId);
      else if (ui.activePatternId) root.innerHTML = renderStitchDetail(ui.activePatternId);
      else root.innerHTML = renderGuidesTab();
    } else {
      root.innerHTML = renderToolsTab();
    }

    renderFocusOverlay();
    if (art && typeof art.drawAllCanvases === "function") {
      requestAnimationFrame(() => art.drawAllCanvases());
    }
  }

  function renderTabBar() {
    const badgeCount = store.unpurchasedCount();
    const tabs = [
      { id: "projects", label: "Projects", icon: "📋" },
      { id: "stash", label: "Stash", icon: "🧺", badge: badgeCount },
      { id: "guides", label: "Guides", icon: "📖" },
      { id: "tools", label: "Tools", icon: "📐" }
    ];
    document.getElementById("tab-bar").innerHTML = tabs.map(t => `
      <button type="button" class="tab-btn ${ui.tab === t.id ? "active" : ""}" onclick="KnitCraftApp.setTab('${t.id}')">
        <span class="icon">${t.icon}</span>
        <span>${t.label}</span>
        ${t.badge ? `<span class="tab-badge">${t.badge}</span>` : ""}
      </button>
    `).join("");
  }

  // =========================================================================
  // PROJECTS TAB
  // =========================================================================
  function renderProjectsTab() {
    const projects = store.snapshot.projects;
    const q = ui.projectSearch.trim().toLowerCase();
    const filtered = projects.filter(p => {
      const okStatus = ui.projectFilter === "all" || p.status === ui.projectFilter;
      const wt = calc.getWeight(p.yarnWeight).name.toLowerCase();
      const okQuery = !q || p.title.toLowerCase().includes(q) || p.subtitle.toLowerCase().includes(q) || wt.includes(q);
      return okStatus && okQuery;
    });

    const statuses = [
      { id: "all", label: `All (${projects.length})` },
      { id: "inProgress", label: `In Progress (${projects.filter(p => p.status === "inProgress").length})` },
      { id: "planned", label: `Planned (${projects.filter(p => p.status === "planned").length})` },
      { id: "paused", label: `Paused (${projects.filter(p => p.status === "paused").length})` },
      { id: "completed", label: `Completed (${projects.filter(p => p.status === "completed").length})` }
    ];

    return `
      <div class="stack">
        <div class="page-head">
          <h1 class="page-title">Projects</h1>
          <button type="button" class="btn btn-accent btn-sm" onclick="KnitCraftApp.openNewProjectModal()">+ New Project</button>
        </div>

        <div class="grid-3">
          <div class="stat-pill"><div class="label">Active</div><div class="val tabular">${store.activeProjectsCount()}</div></div>
          <div class="stat-pill"><div class="label">Rows Logged</div><div class="val tabular">${store.totalRowsLogged()}</div></div>
          <div class="stat-pill"><div class="label">Time Knit</div><div class="val tabular">${fmtDuration(store.totalTrackedSeconds())}</div></div>
        </div>

        <input type="search" placeholder="Search projects or yarn weight…" value="${esc(ui.projectSearch)}"
          oninput="KnitCraftApp.setProjectSearch(this.value)" aria-label="Search projects" />

        <div class="scroll-x">
          ${statuses.map(s => `<button type="button" class="chip-btn ${ui.projectFilter === s.id ? "active" : ""}" onclick="KnitCraftApp.setProjectFilter('${s.id}')">${esc(s.label)}</button>`).join("")}
        </div>

        <div class="projects-grid">
          ${filtered.length ? filtered.map(p => {
            const st = STATUS_META[p.status] || STATUS_META.planned;
            const pct = Math.round(projectOverallProgress(p) * 100);
            const wt = calc.getWeight(p.yarnWeight).label;
            const doneSteps = p.steps.filter(s => s.isCompleted).length;
            return `
              <button type="button" class="project-card" onclick="KnitCraftApp.openProject('${p.id}')">
                <div class="accent-rail" style="background:#${esc(p.accentHex)}"></div>
                <div class="stack-sm" style="flex:1;min-width:0;">
                  <div class="row-between" style="align-items:flex-start;">
                    <div style="min-width:0;">
                      <div class="serif" style="font-size:16px;font-weight:700;">${esc(p.title)}</div>
                      <div class="muted" style="font-size:12px;">${esc(p.subtitle)}</div>
                    </div>
                    <span class="pill ${st.cls}">${st.label}</span>
                  </div>
                  <div class="row-wrap">
                    <span class="pill pill-soft">${esc(wt)}</span>
                    <span class="pill pill-soft">${esc(p.needleSizeUS)}</span>
                    ${p.stitchChart ? `<span class="pill pill-plum">⊞ Chart</span>` : ""}
                    ${p.counter.linkedCounters.length ? `<span class="pill pill-sage">⛓ ${p.counter.linkedCounters.length} Linked</span>` : ""}
                    <span class="pill pill-accent tabular" style="margin-left:auto;">Row ${p.counter.currentRow}/${p.counter.targetRows}</span>
                  </div>
                  <div class="stack-sm" style="gap:4px;">
                    <div class="progress"><span style="width:${pct}%;background:#${esc(p.accentHex)}"></span></div>
                    <div class="row-between muted" style="font-size:11px;">
                      <span>${doneSteps} of ${p.steps.length} steps done</span>
                      <span class="tabular" style="font-weight:700;">${pct}%</span>
                    </div>
                  </div>
                </div>
              </button>
            `;
          }).join("") : `<div class="card muted" style="text-align:center;padding:30px;">No matching projects. Clear your filter or add a new project.</div>`}
        </div>
      </div>
    `;
  }

  function renderProjectDetail(id) {
    const p = store.getProject(id);
    if (!p) { ui.activeProjectId = null; return renderProjectsTab(); }

    const st = STATUS_META[p.status] || STATUS_META.planned;
    const pct = Math.round(projectOverallProgress(p) * 100);
    const activeReminders = engine.activeAlerts(p.counter.currentRow, p.counter);
    const pace = minutesPerRowText(p);

    return `
      <div class="stack">
        <div class="row-between">
          <button type="button" class="btn btn-sm" onclick="KnitCraftApp.closeProject()">← Projects</button>
          <div class="row">
            <button type="button" class="btn btn-sm btn-accent" onclick="KnitCraftApp.openFocus('${p.id}')">Focus Mode</button>
            <button type="button" class="btn btn-sm btn-danger" onclick="KnitCraftApp.deleteProject('${p.id}')">Delete</button>
          </div>
        </div>

        <!-- Header Card -->
        <div class="card stack">
          <div class="row-between" style="align-items:flex-start;">
            <div>
              <h2 class="serif" style="font-size:21px;">${esc(p.title)}</h2>
              <p class="muted" style="font-size:13px;margin-top:2px;">${esc(p.subtitle)}</p>
            </div>
            <select aria-label="Project status" style="width:auto;padding:5px 8px;font-size:12px;font-weight:700;"
              onchange="KnitCraftApp.setStatus('${p.id}', this.value)">
              ${Object.entries(STATUS_META).map(([k, v]) => `<option value="${k}" ${p.status === k ? "selected" : ""}>${v.label}</option>`).join("")}
            </select>
          </div>
          <div class="divider"></div>
          <div class="grid-2" style="font-size:12px;">
            <div><span class="section-label">Yarn Weight</span><div><strong>${esc(calc.getWeight(p.yarnWeight).label)}</strong></div></div>
            <div><span class="section-label">Needles</span><div><strong>${esc(p.needleSizeUS)} (${esc(p.needleSizeMM)})</strong></div></div>
            <div><span class="section-label">Skill Level</span><div><strong style="text-transform:capitalize;">${esc(p.difficulty)}</strong></div></div>
            <div><span class="section-label">Time Knit</span><div><strong>${p.totalTrackedSeconds > 0 ? esc(fmtDuration(p.totalTrackedSeconds) + (pace ? ` • ${pace}` : "")) : "Not started"}</strong></div></div>
          </div>
          <div class="stack-sm" style="gap:4px;">
            <div class="progress"><span style="width:${pct}%;background:#${esc(p.accentHex)}"></span></div>
            <div class="row-between" style="font-size:11px;">
              <span class="muted">Overall Progress</span>
              <span class="tabular" style="font-weight:700;color:#${esc(p.accentHex)}">${pct}%</span>
            </div>
          </div>
        </div>

        <!-- Row & Linked Counters Card -->
        <div class="card stack">
          <div class="row-between">
            <h3 class="card-title">Row & Linked Counters</h3>
            <div class="row">
              ${store.canUndo(p.id) ? `<button type="button" class="btn btn-sm btn-slate" onclick="KnitCraftApp.undoRow('${p.id}')">↩ Undo</button>` : ""}
              <button type="button" class="btn btn-sm" onclick="KnitCraftApp.resetProjectCounters('${p.id}')">Reset</button>
            </div>
          </div>

          ${activeReminders.length ? activeReminders.map(rem => `
            <div class="alert-banner">
              <span>🔔</span>
              <div>
                <div class="title">Row ${p.counter.currentRow} • ${esc(rem.title)}</div>
                <div class="msg">${esc(rem.message)}</div>
              </div>
            </div>
          `).join("") : ""}

          <div class="card-soft row-between">
            <div>
              <div class="section-label">Main Row</div>
              <div class="row" style="align-items:baseline;gap:6px;">
                <span class="big-row-num tabular">${p.counter.currentRow}</span>
                <span class="muted tabular">/ ${p.counter.targetRows}</span>
              </div>
              ${p.counter.stitchCount > 0 ? `<div class="muted" style="font-size:11px;">${p.counter.stitchCount} active sts</div>` : ""}
            </div>
            <div class="row" style="gap:10px;">
              <button type="button" class="circle-btn" ${p.counter.currentRow <= 0 ? "disabled" : ""} aria-label="Decrease row" onclick="KnitCraftApp.stepRow('${p.id}', -1)">−</button>
              <button type="button" class="circle-btn lg accent" aria-label="Increase row" onclick="KnitCraftApp.stepRow('${p.id}', 1)">+</button>
            </div>
          </div>

          <div class="stack-sm">
            <div class="row-between">
              <span class="section-label">Linked Counters</span>
              <button type="button" class="btn btn-sm" onclick="KnitCraftApp.openAddLinkedModal('${p.id}')">+ Add Counter</button>
            </div>
            ${p.counter.linkedCounters.length ? p.counter.linkedCounters.map(lc => `
              <div class="linked-row">
                <div class="row" style="min-width:0;flex:1;">
                  <span class="dot" style="background:#${esc(lc.tintHex)}"></span>
                  <div style="min-width:0;">
                    <div class="row" style="gap:6px;flex-wrap:wrap;">
                      <strong style="font-size:13px;">${esc(lc.name)}</strong>
                      <button type="button" class="pill ${lc.linkedToMainRow ? "pill-sage" : "pill-slate"}"
                        onclick="KnitCraftApp.toggleLinked('${p.id}','${lc.id}')">${lc.linkedToMainRow ? "Linked" : "Manual"}</button>
                    </div>
                    <div class="muted" style="font-size:11px;">
                      ${lc.startRow > 1 ? `from row ${lc.startRow} • ` : ""}${lc.cycleLength > 0 ? `${lc.completedCycles} done` : "free count"}${lc.alertOnWrap ? " • alert on wrap" : ""}
                    </div>
                  </div>
                </div>
                <div class="row" style="gap:6px;">
                  <button type="button" class="circle-btn" style="width:28px;height:28px;font-size:15px;" onclick="KnitCraftApp.stepLinked('${p.id}','${lc.id}',-1)">−</button>
                  <strong class="tabular" style="min-width:34px;text-align:center;font-size:13px;">${lc.cycleLength > 0 ? `${lc.currentValue}/${lc.cycleLength}` : lc.currentValue}</strong>
                  <button type="button" class="circle-btn" style="width:28px;height:28px;font-size:15px;background:#${esc(lc.tintHex)};color:#fff;border-color:transparent;" onclick="KnitCraftApp.stepLinked('${p.id}','${lc.id}',1)">+</button>
                  <button type="button" class="muted" aria-label="Delete linked counter" onclick="KnitCraftApp.deleteLinked('${p.id}','${lc.id}')" style="padding:2px 4px;font-size:13px;">✕</button>
                </div>
              </div>
            `).join("") : `<div class="muted" style="font-size:12px;">Track simultaneous rules (cable twists, motif repeats, raglan increases) here.</div>`}
          </div>

          <div class="divider"></div>

          <div class="stack-sm">
            <div class="row-between">
              <span class="section-label">Row Reminders</span>
              <button type="button" class="btn btn-sm" onclick="KnitCraftApp.openAddReminderModal('${p.id}')">+ Add Reminder</button>
            </div>
            ${p.counter.rowReminders.length ? p.counter.rowReminders.map(rem => {
              const rule = rem.triggerRow != null ? `Row ${rem.triggerRow}` : `Every ${rem.everyNRows}${rem.startRow > 1 ? ` from ${rem.startRow}` : ""}`;
              const active = activeReminders.some(a => a.title === rem.title && a.message === rem.message);
              return `
                <div class="linked-row" style="${active ? "background:var(--ochre-soft);border-color:rgba(199,141,59,0.45);" : ""}">
                  <div>
                    <div class="row-wrap" style="gap:6px;">
                      <span style="font-size:12px;font-weight:700;">${active ? "🔔 " : ""}${esc(rem.title)}</span>
                      <span class="pill ${active ? "pill-ochre" : "pill-slate"}">${esc(rule)}</span>
                    </div>
                    <div class="muted" style="font-size:11px;">${esc(rem.message)}</div>
                  </div>
                  <button type="button" class="muted" onclick="KnitCraftApp.deleteReminder('${p.id}','${rem.id}')" style="padding:2px 4px;">✕</button>
                </div>
              `;
            }).join("") : `<div class="muted" style="font-size:12px;">Schedule callouts for shaping rows, color joins, or cable twists.</div>`}
          </div>
        </div>

        <!-- Interactive Stitch / Colorwork Chart -->
        ${p.stitchChart ? renderStitchChartCard(p) : ""}

        <!-- Steps Card -->
        <div class="card stack-sm">
          <div class="row-between">
            <h3 class="card-title">Pattern Steps</h3>
            <button type="button" class="btn btn-sm" onclick="KnitCraftApp.openAddStepModal('${p.id}')">+ Add Step</button>
          </div>
          ${p.steps.sort((a, b) => a.order - b.order).map(s => `
            <div class="card-soft row" style="align-items:flex-start;${s.isCompleted ? "opacity:0.62;" : ""}">
              <button type="button" onclick="KnitCraftApp.toggleStep('${p.id}','${s.id}')" style="font-size:18px;line-height:1.1;" aria-label="Toggle step">${s.isCompleted ? "✅" : "○"}</button>
              <div style="flex:1;min-width:0;">
                <div class="row-between">
                  <strong style="font-size:13px;${s.isCompleted ? "text-decoration:line-through;" : ""}">${s.order}. ${esc(s.sectionTitle)}</strong>
                  ${s.rowHint ? `<span class="pill pill-soft">${esc(s.rowHint)}</span>` : ""}
                </div>
                <div style="font-size:12px;margin-top:2px;">${esc(s.instruction)}</div>
                ${s.abbreviationsUsed && s.abbreviationsUsed.length ? `
                  <div class="row-wrap" style="margin-top:6px;">
                    ${s.abbreviationsUsed.map(code => `<button type="button" class="pill pill-plum" onclick="KnitCraftApp.openAbbrModal('${esc(code)}')">${esc(code)}</button>`).join("")}
                  </div>
                ` : ""}
              </div>
              <button type="button" class="muted" style="font-size:12px;" onclick="KnitCraftApp.deleteStep('${p.id}','${s.id}')">✕</button>
            </div>
          `).join("")}
        </div>

        <!-- Materials & Stash Check -->
        <div class="card stack-sm">
          <h3 class="card-title">Materials & Stash Check</h3>
          ${p.materials.map(mat => {
            const isYarn = mat.category === "yarn";
            const owned = isYarn ? store.stashAvailable(mat) : 0;
            const enough = owned >= Number(mat.quantityNeeded);
            return `
              <div class="row-between" style="padding:4px 0;">
                <div class="row">
                  ${mat.colorwayHex ? `<span class="swatch-badge" style="width:26px;height:26px;background:#${esc(mat.colorwayHex)};"></span>` : `<span class="pill pill-accent" style="width:26px;height:26px;justify-content:center;">${mat.category === "needles" ? "📏" : "✂"}</span>`}
                  <div>
                    <div style="font-size:13px;font-weight:600;">${esc(mat.name)}</div>
                    <div class="muted" style="font-size:11px;">${mat.quantityNeeded} ${esc(mat.unitLabel)}${mat.colorwayName ? ` • ${esc(mat.colorwayName)}` : ""}</div>
                  </div>
                </div>
                ${isYarn ? `<span class="pill ${enough ? "pill-sage" : "pill-ochre"}">${enough ? "In Stash" : `${fmtSkeins(owned)}/${mat.quantityNeeded}`}</span>` : ""}
              </div>
            `;
          }).join("")}
          <button type="button" class="btn btn-sage btn-block" onclick="KnitCraftApp.addMissingMaterials('${p.id}')">Add Missing Materials to Shopping List</button>
        </div>

        <!-- Gauge & Notes -->
        <div class="card stack-sm">
          <h3 class="card-title">Gauge, Size & Notes</h3>
          <div class="grid-2" style="font-size:12px;">
            <div><span class="section-label">Target Gauge</span><div>${esc(p.gaugeSummary)}</div></div>
            <div><span class="section-label">Finished Size</span><div>${esc(p.finishedDimensions)}</div></div>
          </div>
          <label class="field-label" style="margin-top:6px;">Notes</label>
          <textarea oninput="KnitCraftApp.updateNotes('${p.id}', this.value)">${esc(p.notes)}</textarea>
        </div>
      </div>
    `;
  }

  function renderStitchChartCard(p) {
    const chart = p.stitchChart;
    const cs = engine.chartState(chart.mode, chart.startRow, chart.rows.length, p.counter.currentRow);
    const legendMap = new Map(chart.legend.map(l => [l.code, l]));

    const rowsHTML = [];
    for (let i = chart.rows.length - 1; i >= 0; i--) {
      const rNum = i + 1;
      const isCur = cs.isActive && cs.activeRowIndex === i;
      const isDone = cs.isActive && i < cs.activeRowIndex;
      const isRS = chart.mode === "inTheRound" ? true : (rNum % 2 === 1);
      const cells = chart.rows[i].map(code => {
        const entry = legendMap.get(code);
        const bg = entry ? `#${entry.hex}` : "#DDD4C8";
        const fg = entry && entry.isLightText ? "#FFFFFF" : "#231F1B";
        const sym = entry ? entry.symbol : "";
        return `<span class="chart-cell" style="background:${bg};color:${fg};">${esc(sym)}</span>`;
      }).join("");
      rowsHTML.push(`
        <div class="chart-row ${isCur ? "active" : (isDone ? "done" : "")}">
          <span class="chart-rnum">${rNum}</span>
          ${cells}
          <span class="chart-dir">${isCur ? cs.arrowSymbol : (isRS ? "RS" : "WS")}</span>
        </div>
      `);
    }

    return `
      <div class="card stack-sm">
        <div class="row-between" style="align-items:flex-start;">
          <div>
            <h3 class="card-title">⊞ ${esc(chart.title)}</h3>
            <div class="muted" style="font-size:11px;">${chart.mode === "inTheRound" ? "Worked in the round • always RS" : "Worked flat • RS odd / WS even"}</div>
          </div>
          <span class="pill ${cs.isActive ? "pill-accent" : "pill-slate"} tabular">
            ${cs.isActive ? `Rpt ${cs.repeatNumber} • Row ${cs.activeRowNumber}/${chart.rows.length}` : `Starts row ${chart.startRow}`}
          </span>
        </div>

        <div class="alert-banner" style="background:${cs.isRightSide ? "var(--accent-soft)" : "var(--slate-soft)"};border-color:transparent;padding:7px 10px;">
          <strong style="font-size:14px;">${cs.arrowSymbol}</strong>
          <span style="font-size:12px;font-weight:700;">${cs.isActive ? `Active: Row ${cs.activeRowNumber} — ${cs.directionLabel}` : `Row ${p.counter.currentRow} is before chart start (row ${chart.startRow})`}</span>
        </div>

        <div class="chart-scroll">
          <div class="chart-grid">${rowsHTML.join("")}</div>
        </div>

        <div class="row-wrap" style="gap:10px;">
          ${chart.legend.map(l => `
            <div class="row" style="gap:5px;font-size:11px;">
              <span class="swatch-mini" style="background:#${esc(l.hex)};color:${l.isLightText ? "#fff" : "#231F1B"};">${esc(l.symbol)}</span>
              <span class="muted">${esc(l.label)}</span>
            </div>
          `).join("")}
        </div>

        <div class="grid-2">
          <button type="button" class="btn btn-block" ${p.counter.currentRow <= 0 ? "disabled" : ""} onclick="KnitCraftApp.stepRow('${p.id}', -1)">−1 Row</button>
          <button type="button" class="btn btn-accent btn-block" onclick="KnitCraftApp.stepRow('${p.id}', 1)">+1 Row</button>
        </div>
      </div>
    `;
  }

  // =========================================================================
  // FOCUS MODE OVERLAY (Timer, Undo, Wake Lock, Keyboard Shortcuts, Chart Strip)
  // =========================================================================
  function renderFocusOverlay() {
    const root = document.getElementById("focus-root");
    if (!ui.focusProjectId) { root.innerHTML = ""; return; }
    const p = store.getProject(ui.focusProjectId);
    if (!p) { root.innerHTML = ""; return; }

    const nextStep = p.steps.slice().sort((a, b) => a.order - b.order).find(s => !s.isCompleted);
    const activeReminders = engine.activeAlerts(p.counter.currentRow, p.counter);
    const banner = store.lastAlertBanner || (activeReminders[0] ? `${activeReminders[0].title}: ${activeReminders[0].message}` : null);
    const pace = minutesPerRowText(p);

    let chartStripHTML = "";
    if (p.stitchChart) {
      const ch = p.stitchChart;
      const cs = engine.chartState(ch.mode, ch.startRow, ch.rows.length, p.counter.currentRow);
      const legendMap = new Map(ch.legend.map(l => [l.code, l]));
      const cells = ch.rows[cs.activeRowIndex].map(code => {
        const entry = legendMap.get(code);
        return `<span class="chart-cell" style="background:#${entry ? entry.hex : "DDD4C8"};color:${entry && entry.isLightText ? "#fff" : "#231F1B"};">${esc(entry ? entry.symbol : "")}</span>`;
      }).join("");
      chartStripHTML = `
        <div class="card-soft stack-sm" style="gap:6px;">
          <div class="row-between">
            <span class="section-label" style="color:${cs.isActive ? (cs.isRightSide ? "var(--accent)" : "var(--slate)") : "var(--muted)"};">
              ${cs.isActive ? `Chart Row ${cs.activeRowNumber}/${ch.rows.length} • ${cs.arrowSymbol} ${cs.isRightSide ? "RS" : "WS"}` : `Chart starts row ${ch.startRow}`}
            </span>
            ${cs.isActive ? `<span class="muted tabular" style="font-size:11px;">Rpt ${cs.repeatNumber}</span>` : ""}
          </div>
          <div class="chart-scroll"><div class="row" style="gap:3px;">${cells}</div></div>
        </div>
      `;
    }

    root.innerHTML = `
      <div class="focus-overlay" role="dialog" aria-modal="true" aria-label="Focus Counter">
        <div class="focus-inner">
          <div class="row-between">
            <button type="button" class="btn btn-sm btn-danger" onclick="KnitCraftApp.resetProjectCounters('${p.id}')">Reset</button>
            <strong style="font-size:14px;">${esc(p.title)}</strong>
            <button type="button" class="btn btn-sm btn-accent" onclick="KnitCraftApp.closeFocus()">Done</button>
          </div>

          <div class="card row-between" style="padding:10px 12px;">
            <div>
              <div class="mono" style="font-size:18px;font-weight:800;" id="focus-timer-readout">${fmtDuration(ui.sessionSeconds)}</div>
              <div class="muted" style="font-size:11px;">Total: ${fmtDuration((p.totalTrackedSeconds || 0) + ui.sessionSeconds)}${pace ? ` • ${pace}` : ""}</div>
            </div>
            <button type="button" class="btn btn-sm ${ui.timerRunning ? "pill-ochre" : "btn-sage"}" onclick="KnitCraftApp.toggleTimer()">
              ${ui.timerRunning ? "⏸ Pause" : "▶ Start"}
            </button>
          </div>

          ${banner ? `<div class="alert-banner"><span>🔔</span><div class="title">${esc(banner)}</div></div>` : ""}

          ${nextStep ? `
            <div class="card-soft stack-sm" style="gap:3px;">
              <span class="section-label" style="color:var(--accent);">Current Step • ${esc(nextStep.sectionTitle)}</span>
              <div style="font-size:13px;">${esc(nextStep.instruction)}</div>
            </div>
          ` : ""}

          ${chartStripHTML}

          <div style="text-align:center;padding:6px 0;">
            <div class="section-label" style="letter-spacing:0.16em;">ROW</div>
            <div class="focus-row-num tabular">${p.counter.currentRow}</div>
            <div class="muted" style="font-size:13px;">of ${p.counter.targetRows} target rows</div>
            <div class="progress" style="margin-top:8px;"><span style="width:${Math.min(100, (p.counter.currentRow / Math.max(1, p.counter.targetRows)) * 100)}%;background:#${esc(p.accentHex)}"></span></div>
          </div>

          <button type="button" class="focus-big-btn" style="background:#${esc(p.accentHex)};" onclick="KnitCraftApp.stepFocusRow(1)">
            <span class="plus">+</span>
            <span>Next Row</span>
          </button>

          <div class="grid-2">
            <button type="button" class="btn btn-block" ${p.counter.currentRow <= 0 ? "disabled" : ""} onclick="KnitCraftApp.stepFocusRow(-1)">−1 Row</button>
            <button type="button" class="btn btn-slate btn-block" ${store.canUndo(p.id) ? "" : "disabled"} onclick="KnitCraftApp.undoRow('${p.id}')">↩ Undo</button>
          </div>

          ${p.counter.linkedCounters.length ? `
            <div class="stack-sm">
              <span class="section-label">Linked Counters</span>
              ${p.counter.linkedCounters.map(lc => `
                <div class="linked-row">
                  <div class="row">
                    <span class="dot" style="background:#${esc(lc.tintHex)}"></span>
                    <div>
                      <div style="font-size:12px;font-weight:700;">${esc(lc.name)}</div>
                      <div class="muted tabular" style="font-size:11px;">${lc.cycleLength > 0 ? `${lc.currentValue}/${lc.cycleLength} • ${lc.completedCycles} done` : lc.currentValue}</div>
                    </div>
                  </div>
                  <div class="row">
                    ${lc.linkedToMainRow ? `<span class="pill pill-sage">Linked</span>` : ""}
                    <button type="button" class="circle-btn" style="width:30px;height:30px;font-size:16px;background:#${esc(lc.tintHex)};color:#fff;border-color:transparent;" onclick="KnitCraftApp.stepLinked('${p.id}','${lc.id}',1)">+</button>
                  </div>
                </div>
              `).join("")}
            </div>
          ` : ""}

          <label class="card row-between" style="cursor:pointer;padding:10px 14px;">
            <span style="font-size:13px;font-weight:600;">☀ Keep Screen Awake</span>
            <input type="checkbox" style="width:auto;" ${ui.wakeLockEnabled ? "checked" : ""} onchange="KnitCraftApp.toggleWakeLock(this.checked)" />
          </label>

          <div class="kbd-hint">
            Shortcuts: <span class="kbd">Space</span> / <span class="kbd">↑</span> +1 &nbsp; <span class="kbd">↓</span> −1 &nbsp; <span class="kbd">Z</span> Undo &nbsp; <span class="kbd">Esc</span> Close
          </div>
        </div>
      </div>
    `;
  }

  // =========================================================================
  // STASH TAB (Yarn Stash / Needles / Shopping List)
  // =========================================================================
  function renderStashTab() {
    const seg = `
      <div class="segmented cols-3">
        <button type="button" class="${ui.stashSection === "yarns" ? "active" : ""}" onclick="KnitCraftApp.setStashSection('yarns')">Yarn Stash</button>
        <button type="button" class="${ui.stashSection === "needles" ? "active" : ""}" onclick="KnitCraftApp.setStashSection('needles')">Needles</button>
        <button type="button" class="${ui.stashSection === "shopping" ? "active" : ""}" onclick="KnitCraftApp.setStashSection('shopping')">Shopping${store.unpurchasedCount() ? ` (${store.unpurchasedCount()})` : ""}</button>
      </div>
    `;

    let body = "";
    if (ui.stashSection === "yarns") {
      body = `
        <div class="grid-2">
          <div class="stat-pill"><div class="label">Total Skeins</div><div class="val tabular" style="color:var(--accent);">${fmtSkeins(store.totalStashSkeins())}</div></div>
          <div class="stat-pill"><div class="label">Total Yardage</div><div class="val tabular" style="color:var(--sage);">${store.totalStashYards()} yds</div></div>
        </div>
        ${store.snapshot.stashYarns.map(y => {
          const yds = Math.round(y.skeinsOwned * y.yardsPerSkein);
          const m = Math.round(yds * 0.9144);
          return `
            <div class="card stack-sm">
              <div class="row" style="align-items:flex-start;">
                <span class="swatch-badge" style="background:#${esc(y.colorwayHex)};"></span>
                <div style="flex:1;min-width:0;">
                  <div style="font-weight:700;">${esc(y.name)}</div>
                  <div class="muted" style="font-size:12px;">${esc(y.brand)} • ${esc(y.colorwayName)}</div>
                  <div class="muted" style="font-size:11px;">${esc(calc.getWeight(y.yarnWeight).label)} • Lot ${esc(y.dyeLot || "—")} • ${esc(y.storageLocation)}</div>
                </div>
                <button type="button" class="muted" onclick="KnitCraftApp.deleteStashYarn('${y.id}')">✕</button>
              </div>
              <div class="row-between">
                <span style="font-size:12px;font-weight:600;color:var(--sage);">${yds} yds (${m} m)</span>
                <div class="row" style="gap:6px;">
                  <button type="button" class="circle-btn" style="width:28px;height:28px;font-size:15px;" onclick="KnitCraftApp.adjustStash('${y.id}', -0.5)">−</button>
                  <strong class="tabular" style="min-width:44px;text-align:center;">${fmtSkeins(y.skeinsOwned)} sk</strong>
                  <button type="button" class="circle-btn accent" style="width:28px;height:28px;font-size:15px;" onclick="KnitCraftApp.adjustStash('${y.id}', 0.5)">+</button>
                </div>
              </div>
            </div>
          `;
        }).join("")}
      `;
    } else if (ui.stashSection === "needles") {
      body = NEEDLE_TYPES.map(nt => {
        const items = store.snapshot.needles.filter(n => n.type === nt.id);
        if (!items.length) return "";
        return `
          <div class="stack-sm">
            <span class="section-label">${esc(nt.name)}</span>
            ${items.map(n => `
              <div class="card row-between">
                <div>
                  <strong>${esc(n.sizeUS)} (${calc.formatMM(n.sizeMM)})</strong>
                  <div class="muted" style="font-size:12px;">${esc(n.material)}${n.cableLengthInches ? ` • ${n.cableLengthInches}" cable` : ""}${n.brand ? ` • ${esc(n.brand)}` : ""}</div>
                  ${n.inUseProjectTitle ? `<span class="pill pill-ochre" style="margin-top:4px;">In use: ${esc(n.inUseProjectTitle)}</span>` : ""}
                </div>
                <button type="button" class="muted" onclick="KnitCraftApp.deleteNeedle('${n.id}')">✕</button>
              </div>
            `).join("")}
          </div>
        `;
      }).join("") || `<div class="card muted" style="text-align:center;">No needles logged yet.</div>`;
    } else {
      const purchased = store.purchasedCount();
      body = `
        <div class="card row-between">
          <div><div class="section-label">Estimated Total</div><div class="val tabular" style="font-size:20px;font-weight:800;">${fmtPrice(store.shoppingSubtotal())}</div></div>
          <button type="button" class="btn btn-sage btn-sm" ${purchased ? "" : "disabled"} onclick="KnitCraftApp.movePurchased()">Move Purchased (${purchased})</button>
        </div>
        ${store.snapshot.shoppingList.length ? store.snapshot.shoppingList.map(item => `
          <div class="card row-between" style="align-items:flex-start;">
            <div class="row" style="align-items:flex-start;flex:1;min-width:0;">
              <button type="button" onclick="KnitCraftApp.toggleShop('${item.id}')" style="font-size:18px;line-height:1.1;">${item.isPurchased ? "✅" : "○"}</button>
              <div style="min-width:0;">
                <div style="font-weight:700;${item.isPurchased ? "text-decoration:line-through;opacity:0.6;" : ""}">${esc(item.name)}</div>
                <div class="muted" style="font-size:11px;">${esc(item.category)}${item.colorwayName ? ` • ${esc(item.colorwayName)}` : ""} • ${fmtPrice(item.estimatedUnitPrice * item.quantity)}</div>
                ${item.notes ? `<div class="muted" style="font-size:11px;">${esc(item.notes)}</div>` : ""}
              </div>
            </div>
            <div class="row" style="gap:4px;">
              <button type="button" class="circle-btn" style="width:26px;height:26px;font-size:14px;" onclick="KnitCraftApp.adjustShopQty('${item.id}', -1)">−</button>
              <strong class="tabular" style="min-width:20px;text-align:center;">${item.quantity}</strong>
              <button type="button" class="circle-btn" style="width:26px;height:26px;font-size:14px;" onclick="KnitCraftApp.adjustShopQty('${item.id}', 1)">+</button>
              <button type="button" class="muted" style="margin-left:4px;" onclick="KnitCraftApp.deleteShop('${item.id}')">✕</button>
            </div>
          </div>
        `).join("") : `<div class="card muted" style="text-align:center;padding:24px;">Shopping list clear! Add missing materials from any project.</div>`}
      `;
    }

    const addLabel = ui.stashSection === "yarns" ? "+ Add Yarn" : (ui.stashSection === "needles" ? "+ Add Needle" : "+ Add Item");
    return `
      <div class="stack">
        <div class="page-head">
          <h1 class="page-title">Stash</h1>
          <button type="button" class="btn btn-accent btn-sm" onclick="KnitCraftApp.openStashAddModal()">${addLabel}</button>
        </div>
        ${seg}
        ${body}
      </div>
    `;
  }

  // =========================================================================
  // GUIDES TAB
  // =========================================================================
  function renderGuidesTab() {
    const seg = `
      <div class="segmented cols-3">
        <button type="button" class="${ui.guideSection === "tutorials" ? "active" : ""}" onclick="KnitCraftApp.setGuideSection('tutorials')">Tutorials</button>
        <button type="button" class="${ui.guideSection === "stitches" ? "active" : ""}" onclick="KnitCraftApp.setGuideSection('stitches')">Stitches</button>
        <button type="button" class="${ui.guideSection === "abbreviations" ? "active" : ""}" onclick="KnitCraftApp.setGuideSection('abbreviations')">Abbreviations</button>
      </div>
    `;

    let body = "";
    if (ui.guideSection === "tutorials") {
      body = store.guides.map(g => {
        const pct = Math.round(store.guideProgress(g) * 100);
        return `
          <button type="button" class="card row" style="width:100%;text-align:left;align-items:stretch;" onclick="KnitCraftApp.openGuide('${g.id}')">
            <canvas class="stitch-canvas" data-stitch="${esc(g.visualStyle)}" data-hex="${esc(g.accentHex)}" style="width:82px;height:82px;flex-shrink:0;"></canvas>
            <div class="stack-sm" style="flex:1;min-width:0;gap:5px;">
              <div class="row-between">
                <span class="pill pill-sage" style="text-transform:uppercase;font-size:10px;">${esc(g.skillLevel)}</span>
                <span class="muted" style="font-size:11px;">${g.estimatedMinutes} min</span>
              </div>
              <div style="font-weight:700;font-size:14px;">${esc(g.title)}</div>
              <div class="muted" style="font-size:12px;">${esc(g.subtitle)}</div>
              <div class="row" style="gap:6px;">
                <div class="progress" style="flex:1;"><span style="width:${pct}%;background:#${esc(g.accentHex)};"></span></div>
                <span class="muted tabular" style="font-size:11px;font-weight:700;">${pct}%</span>
              </div>
            </div>
          </button>
        `;
      }).join("");
    } else if (ui.guideSection === "stitches") {
      body = `<div class="grid-2">${store.stitchPatterns.map(sp => `
        <button type="button" class="card stack-sm" style="text-align:left;" onclick="KnitCraftApp.openStitch('${sp.id}')">
          <canvas class="stitch-canvas" data-stitch="${esc(sp.visualStyle)}" data-hex="${esc(sp.accentHex)}" style="height:86px;"></canvas>
          <div style="font-weight:700;font-size:13px;">${esc(sp.name)}</div>
          <div class="muted" style="font-size:11px;">${esc(sp.stitchMultiple)}</div>
          <div class="row-between">
            <span class="pill pill-soft" style="text-transform:capitalize;">${esc(sp.skillLevel)}</span>
            ${sp.isReversible ? `<span style="font-size:10px;color:var(--sage);font-weight:700;">Reversible</span>` : ""}
          </div>
        </button>
      `).join("")}</div>`;
    } else {
      const q = ui.abbrSearch.trim().toLowerCase();
      const filtered = store.abbreviations.filter(a => !q || a.code.toLowerCase().includes(q) || a.fullName.toLowerCase().includes(q) || a.explanation.toLowerCase().includes(q));
      body = `
        <input type="search" placeholder="Search abbreviation (e.g., k2tog, C4F)…" value="${esc(ui.abbrSearch)}" oninput="KnitCraftApp.setAbbrSearch(this.value)" />
        <div class="card stack-sm">
          ${filtered.map(a => `
            <div class="row" style="align-items:flex-start;padding:4px 0;border-bottom:1px solid var(--border);">
              <span class="pill pill-plum mono" style="min-width:58px;justify-content:center;">${esc(a.code)}</span>
              <div>
                <div style="font-weight:700;font-size:13px;">${esc(a.fullName)}</div>
                <div class="muted" style="font-size:12px;">${esc(a.explanation)}</div>
              </div>
            </div>
          `).join("")}
        </div>
      `;
    }

    return `<div class="stack"><div class="page-head"><h1 class="page-title">Guides</h1></div>${seg}${body}</div>`;
  }

  function renderGuideDetail(id) {
    const g = store.getGuide(id);
    if (!g) { ui.activeGuideId = null; return renderGuidesTab(); }
    const pct = Math.round(store.guideProgress(g) * 100);
    return `
      <div class="stack">
        <div class="row-between">
          <button type="button" class="btn btn-sm" onclick="KnitCraftApp.closeGuide()">← Guides</button>
          <button type="button" class="btn btn-sm" onclick="KnitCraftApp.resetGuide('${g.id}')">Reset Progress</button>
        </div>
        <canvas class="stitch-canvas" data-stitch="${esc(g.visualStyle)}" data-hex="${esc(g.accentHex)}" style="height:120px;"></canvas>
        <div class="card stack-sm">
          <h2 class="serif" style="font-size:20px;">${esc(g.title)}</h2>
          <p class="muted" style="font-size:13px;">${esc(g.subtitle)}</p>
          <div class="row" style="gap:8px;">
            <div class="progress" style="flex:1;"><span style="width:${pct}%;background:#${esc(g.accentHex)};"></span></div>
            <strong class="tabular" style="font-size:12px;">${pct}%</strong>
          </div>
        </div>
        <div class="card stack-sm">
          <h3 class="card-title">Step-by-Step Checklist</h3>
          ${g.steps.map(s => {
            const done = store.snapshot.completedGuideStepIDs.includes(s.id);
            return `
              <div class="card-soft row" style="align-items:flex-start;${done ? "opacity:0.65;" : ""}">
                <button type="button" onclick="KnitCraftApp.toggleGuideStep('${s.id}')" style="font-size:18px;">${done ? "✅" : "○"}</button>
                <div>
                  <strong style="font-size:13px;">${s.stepNumber}. ${esc(s.title)}</strong>
                  <div style="font-size:12px;">${esc(s.instruction)}</div>
                  ${s.tip ? `<div class="pill pill-ochre" style="margin-top:5px;white-space:normal;">Tip: ${esc(s.tip)}</div>` : ""}
                </div>
              </div>
            `;
          }).join("")}
        </div>
        <div class="card stack-sm">
          <h3 class="card-title">Common Mistakes</h3>
          ${g.commonMistakes.map(m => `<div style="font-size:12px;" class="muted">• ${esc(m)}</div>`).join("")}
        </div>
      </div>
    `;
  }

  function renderStitchDetail(id) {
    const sp = store.getStitchPattern(id);
    if (!sp) { ui.activePatternId = null; return renderGuidesTab(); }
    return `
      <div class="stack">
        <div><button type="button" class="btn btn-sm" onclick="KnitCraftApp.closeGuide()">← Guides</button></div>
        <canvas class="stitch-canvas" data-stitch="${esc(sp.visualStyle)}" data-hex="${esc(sp.accentHex)}" style="height:130px;"></canvas>
        <div class="card stack-sm">
          <h2 class="serif" style="font-size:20px;">${esc(sp.name)}</h2>
          <p class="muted" style="font-size:13px;">${esc(sp.description)}</p>
          <div class="row-wrap">
            <span class="pill pill-soft">${esc(sp.stitchMultiple)}</span>
            <span class="pill pill-accent">${sp.rowRepeatCount}-row repeat</span>
            ${sp.isReversible ? `<span class="pill pill-sage">Reversible</span>` : ""}
          </div>
        </div>
        <div class="card stack-sm">
          <h3 class="card-title">Row-by-Row Instructions</h3>
          ${sp.rowInstructions.map((line, i) => `<div style="font-size:13px;"><strong>${i + 1}.</strong> ${esc(line)}</div>`).join("")}
        </div>
      </div>
    `;
  }

  // =========================================================================
  // TOOLS TAB (Quick Counter / Gauge / Yardage+Sub / Needles + Backup JSON)
  // =========================================================================
  function renderToolsTab() {
    const seg = `
      <div class="segmented cols-4">
        <button type="button" class="${ui.toolTab === "counter" ? "active" : ""}" onclick="KnitCraftApp.setToolTab('counter')">Counter</button>
        <button type="button" class="${ui.toolTab === "gauge" ? "active" : ""}" onclick="KnitCraftApp.setToolTab('gauge')">Gauge</button>
        <button type="button" class="${ui.toolTab === "yardage" ? "active" : ""}" onclick="KnitCraftApp.setToolTab('yardage')">Yardage</button>
        <button type="button" class="${ui.toolTab === "needles" ? "active" : ""}" onclick="KnitCraftApp.setToolTab('needles')">Needles</button>
      </div>
    `;

    let body = "";
    if (ui.toolTab === "counter") {
      const qc = store.snapshot.quickCounter;
      const pct = Math.min(100, (qc.currentRow / Math.max(1, qc.targetRows)) * 100);
      body = `
        <div class="card stack">
          <div class="row-between">
            <h3 class="card-title">Quick Swatch Counter</h3>
            <div class="row">
              ${store.canUndoQuick ? `<button type="button" class="btn btn-sm btn-slate" onclick="KnitCraftApp.undoQuick()">↩ Undo</button>` : ""}
              <button type="button" class="btn btn-sm btn-danger" onclick="KnitCraftApp.resetQuick()">Reset</button>
            </div>
          </div>
          <div style="text-align:center;">
            <div class="section-label" style="letter-spacing:0.12em;">Swatch / Scratch Row</div>
            <div class="focus-row-num tabular" style="font-size:66px;">${qc.currentRow}</div>
            <div class="muted" style="font-size:12px;">of ${qc.targetRows} target rows</div>
            <div class="progress" style="margin-top:8px;"><span style="width:${pct}%;background:var(--accent);"></span></div>
          </div>
          <button type="button" class="focus-big-btn" style="height:82px;background:var(--accent);border-radius:18px;" onclick="KnitCraftApp.stepQuick(1)">
            <span>+ Next Row</span>
          </button>
          <div class="grid-2">
            <button type="button" class="btn btn-block" ${qc.currentRow <= 0 ? "disabled" : ""} onclick="KnitCraftApp.stepQuick(-1)">−1 Row</button>
            <button type="button" class="btn btn-sage btn-block" onclick="KnitCraftApp.stepQuickRepeat(1)">Repeat: ${qc.repeatCount} / ${qc.repeatCycleLength || "∞"}</button>
          </div>
          <div class="muted" style="font-size:11px;text-align:center;">Independent of projects — ideal for gauge swatches, sleeves, or quick repeats.</div>
        </div>
      `;
    } else if (ui.toolTab === "gauge") {
      const c = ui.calc;
      const g = calc.calculateGauge({
        stitchesPerSwatch: c.sts, rowsPerSwatch: c.rows, swatchSize: c.swatch,
        targetWidth: c.width, targetLength: c.length, stitchMultiple: c.multiple
      });
      body = `
        <div class="card stack">
          <div class="row-between">
            <h3 class="card-title">Gauge & Cast-On Calculator</h3>
            <div class="seg-mini">
              <button type="button" class="${c.unit === "in" ? "active" : ""}" onclick="KnitCraftApp.setCalcUnit('in')">in</button>
              <button type="button" class="${c.unit === "cm" ? "active" : ""}" onclick="KnitCraftApp.setCalcUnit('cm')">cm</button>
            </div>
          </div>
          <div class="grid-2">
            <div><label class="field-label">Stitches in Swatch</label><input type="number" value="${c.sts}" oninput="KnitCraftApp.setCalc('sts', this.value)" /></div>
            <div><label class="field-label">Rows in Swatch</label><input type="number" value="${c.rows}" oninput="KnitCraftApp.setCalc('rows', this.value)" /></div>
            <div><label class="field-label">Swatch Size (${c.unit})</label><input type="number" value="${c.swatch}" oninput="KnitCraftApp.setCalc('swatch', this.value)" /></div>
            <div><label class="field-label">Target Width (${c.unit})</label><input type="number" value="${c.width}" oninput="KnitCraftApp.setCalc('width', this.value)" /></div>
            <div><label class="field-label">Target Length (${c.unit})</label><input type="number" value="${c.length}" oninput="KnitCraftApp.setCalc('length', this.value)" /></div>
            <div><label class="field-label">Stitch Multiple</label><input type="number" min="1" value="${c.multiple}" oninput="KnitCraftApp.setCalc('multiple', this.value)" /></div>
          </div>
          <div class="grid-2">
            <div class="metric-tile"><div class="m-label">Cast On</div><div class="m-val tabular" style="color:var(--accent);">${g.recommendedCastOn} sts</div><div class="m-sub">exact ${g.exactStitches.toFixed(1)} sts</div></div>
            <div class="metric-tile"><div class="m-label">Total Rows</div><div class="m-val tabular" style="color:var(--sage);">${g.recommendedRows} rows</div><div class="m-sub">${g.stitchesPerUnit.toFixed(2)} sts / ${c.unit}</div></div>
          </div>
        </div>
      `;
    } else if (ui.toolTab === "yardage") {
      const c = ui.calc;
      const y = calc.estimateYardage({ projectType: c.projType, weight: c.weight, size: c.size, yardsPerSkein: c.ydsPerSkein, includeTenPercentBuffer: c.buffer });
      const s = calc.calculateSubstitution({ originalSkeins: c.origSkeins, originalYardsPerSkein: c.origYds, substituteYardsPerSkein: c.subYds, originalWeight: c.origWeight, substituteWeight: c.subWeight });
      body = `
        <div class="card stack">
          <h3 class="card-title">Yardage & Skein Estimator</h3>
          <div class="grid-2">
            <div><label class="field-label">Project Type</label>
              <select onchange="KnitCraftApp.setCalc('projType', this.value)">${calc.PROJECT_TYPE_ESTIMATES.map(pt => `<option value="${pt.id}" ${c.projType === pt.id ? "selected" : ""}>${pt.name}</option>`).join("")}</select>
            </div>
            <div><label class="field-label">Size</label>
              <select onchange="KnitCraftApp.setCalc('size', this.value)">${calc.GARMENT_SIZES.map(sz => `<option value="${sz.id}" ${c.size === sz.id ? "selected" : ""}>${sz.name}</option>`).join("")}</select>
            </div>
            <div><label class="field-label">Yarn Weight</label>
              <select onchange="KnitCraftApp.setCalc('weight', Number(this.value))">${calc.YARN_WEIGHTS.map(w => `<option value="${w.id}" ${Number(c.weight) === w.id ? "selected" : ""}>${w.label}</option>`).join("")}</select>
            </div>
            <div><label class="field-label">Yards / Skein</label><input type="number" value="${c.ydsPerSkein}" oninput="KnitCraftApp.setCalc('ydsPerSkein', this.value)" /></div>
          </div>
          <div>
            <label class="field-label">Quick-Fill Yarn Preset</label>
            <select onchange="KnitCraftApp.pickPresetForCalc(this.value)">
              <option value="">Select preset…</option>
              ${store.yarnPresets.map(pr => `<option value="${pr.id}">${esc(pr.name)} (${pr.yardagePerSkein} yds)</option>`).join("")}
            </select>
          </div>
          <label class="row" style="font-size:12px;cursor:pointer;">
            <input type="checkbox" style="width:auto;" ${c.buffer ? "checked" : ""} onchange="KnitCraftApp.setCalc('buffer', this.checked)" />
            <span>Include 10% safety buffer (swatch & tails)</span>
          </label>
          <div class="grid-2">
            <div class="metric-tile"><div class="m-label">Buy Skeins</div><div class="m-val tabular" style="color:var(--accent);">${y.skeinsNeeded} skein${y.skeinsNeeded === 1 ? "" : "s"}</div><div class="m-sub">${c.buffer ? "with 10% buffer" : "exact estimate"}</div></div>
            <div class="metric-tile"><div class="m-label">Est. Length</div><div class="m-val tabular" style="color:var(--sage);">${y.estimatedYards} yds</div><div class="m-sub">≈ ${y.estimatedMeters} m</div></div>
          </div>
        </div>

        <div class="card stack">
          <h3 class="card-title">Yarn Substitution Calculator</h3>
          <div class="grid-2">
            <div><label class="field-label">Orig. Skeins</label><input type="number" step="0.5" value="${c.origSkeins}" oninput="KnitCraftApp.setCalc('origSkeins', this.value)" /></div>
            <div><label class="field-label">Orig. Yds/Skein</label><input type="number" value="${c.origYds}" oninput="KnitCraftApp.setCalc('origYds', this.value)" /></div>
            <div><label class="field-label">Orig. Weight</label>
              <select onchange="KnitCraftApp.setCalc('origWeight', Number(this.value))">${calc.YARN_WEIGHTS.map(w => `<option value="${w.id}" ${Number(c.origWeight) === w.id ? "selected" : ""}>${w.name}</option>`).join("")}</select>
            </div>
            <div><label class="field-label">Sub. Yds/Skein</label><input type="number" value="${c.subYds}" oninput="KnitCraftApp.setCalc('subYds', this.value)" /></div>
          </div>
          <div><label class="field-label">Substitute Weight</label>
            <select onchange="KnitCraftApp.setCalc('subWeight', Number(this.value))">${calc.YARN_WEIGHTS.map(w => `<option value="${w.id}" ${Number(c.subWeight) === w.id ? "selected" : ""}>${w.name}</option>`).join("")}</select>
          </div>
          <div class="grid-2">
            <div class="metric-tile"><div class="m-label">Substitute Needed</div><div class="m-val tabular" style="color:var(--accent);">${s.substituteSkeinsNeeded} skeins</div><div class="m-sub">${s.totalYardsNeeded} yds required</div></div>
            <div class="metric-tile"><div class="m-label">Leftover</div><div class="m-val tabular" style="color:var(--plum);">${s.leftoverYards} yds</div><div class="m-sub">spare for swatches</div></div>
          </div>
          ${s.weightMismatchWarning ? `<div class="alert-banner"><span>⚠️</span><div class="msg">${esc(s.weightMismatchWarning)}</div></div>` : ""}
        </div>
      `;
    } else {
      const needle = calc.closestNeedle(Number(ui.calc.sliderMM), store.needleConversions);
      body = `
        <div class="card stack">
          <h3 class="card-title">Needle Size Converter</h3>
          <div class="grid-3">
            <div class="metric-tile"><div class="m-label">US Size</div><div class="m-val tabular" style="color:var(--accent);">${esc(needle.us)}</div></div>
            <div class="metric-tile"><div class="m-label">Metric</div><div class="m-val tabular" style="color:var(--sage);">${calc.formatMM(needle.mm)}</div></div>
            <div class="metric-tile"><div class="m-label">UK Size</div><div class="m-val tabular" style="color:var(--slate);">${esc(needle.uk)}</div></div>
          </div>
          <input type="range" min="2" max="15" step="0.25" value="${ui.calc.sliderMM}" oninput="KnitCraftApp.setCalc('sliderMM', Number(this.value))" />
        </div>
        <div class="card stack-sm">
          <h3 class="card-title">CYC Yarn Weight Chart (0–7)</h3>
          ${calc.YARN_WEIGHTS.map(w => `
            <div style="padding:6px 0;border-bottom:1px solid var(--border);">
              <div class="row-between">
                <strong style="color:var(--accent);font-size:13px;">${esc(w.label)}</strong>
                <span style="font-size:12px;font-weight:600;">${esc(w.needleUS)} • ${esc(w.needleMM)}</span>
              </div>
              <div class="muted" style="font-size:11px;">Gauge: ${esc(w.gauge)} / 4 in — ${esc(w.uses)}</div>
            </div>
          `).join("")}
        </div>
      `;
    }

    const backupCard = `
      <div class="card stack-sm">
        <h3 class="card-title">Portable Backup (Web ↔ iOS)</h3>
        <div class="muted" style="font-size:12px;">Export your projects, linked counters, stash, needles, and quick counter as schema v2 JSON and open it directly in the native iOS app.</div>
        <div class="grid-2">
          <button type="button" class="btn btn-sage btn-block" onclick="KnitCraftApp.exportBackupFile()">Export JSON</button>
          <label class="btn btn-block" style="cursor:pointer;">
            Import JSON
            <input type="file" accept=".json,application/json" class="hidden" onchange="KnitCraftApp.importBackupFile(this)" />
          </label>
        </div>
        <div class="row-between">
          <button type="button" class="btn btn-sm" onclick="KnitCraftApp.openCopyPasteBackupModal()">Copy / Paste JSON</button>
          <button type="button" class="btn btn-sm btn-danger" onclick="KnitCraftApp.resetDemoData()">Reset Demo Data</button>
        </div>
        ${ui.backupMsg ? `<div style="font-size:12px;font-weight:600;color:${ui.backupErr ? "var(--danger)" : "var(--sage)"};">${esc(ui.backupMsg)}</div>` : ""}
      </div>
    `;

    return `<div class="stack"><div class="page-head"><h1 class="page-title">Tools</h1></div>${seg}${body}${backupCard}</div>`;
  }

  // =========================================================================
  // MODALS
  // =========================================================================
  function openModal(html) {
    document.getElementById("modal-root").innerHTML = `
      <div class="modal-backdrop" onclick="if(event.target===this) KnitCraftApp.closeModal()">
        <div class="modal-sheet stack">${html}</div>
      </div>
    `;
  }

  function closeModal() {
    document.getElementById("modal-root").innerHTML = "";
  }

  // =========================================================================
  // PUBLIC CONTROLLER
  // =========================================================================
  window.KnitCraftApp = {
    setTab(t) { ui.tab = t; ui.activeProjectId = null; ui.activeGuideId = null; ui.activePatternId = null; render(); },
    setViewport(mode) {
      ui.viewport = mode;
      const frame = document.getElementById("app-frame");
      const tabBar = document.getElementById("tab-bar");
      frame.className = mode === "wide" ? "frame-wide" : "frame-phone";
      tabBar.className = `tab-bar ${mode === "wide" ? "frame-wide" : "frame-phone"}`;
      document.getElementById("view-phone-btn").classList.toggle("active", mode === "phone");
      document.getElementById("view-wide-btn").classList.toggle("active", mode === "wide");
      if (art) requestAnimationFrame(() => art.drawAllCanvases());
    },
    toggleTheme() {
      const root = document.documentElement;
      const next = root.getAttribute("data-theme") === "dark" ? "light" : "dark";
      root.setAttribute("data-theme", next);
      try { localStorage.setItem("knitcraft_preview_theme", next); } catch {}
      document.getElementById("theme-toggle-btn").textContent = next === "dark" ? "Light" : "Dark";
    },

    // Projects
    setProjectFilter(f) { ui.projectFilter = f; render(); },
    setProjectSearch(v) { ui.projectSearch = v; render(); },
    openProject(id) { ui.activeProjectId = id; render(); },
    closeProject() { ui.activeProjectId = null; render(); },
    setStatus(id, status) { store.updateProjectStatus(id, status); render(); },
    updateNotes(id, val) { store.updateProjectNotes(id, val); },
    deleteProject(id) { store.deleteProject(id); ui.activeProjectId = null; showToast("Project deleted"); render(); },
    stepRow(id, delta) {
      const alerts = store.incrementRow(id, delta);
      const wrap = alerts.find(a => a.isWrapAlert);
      if (wrap) showToast(`${wrap.title}: ${wrap.message}`);
      render();
    },
    undoRow(id) { store.undoLast(id); showToast("Undid last counter change"); render(); },
    resetProjectCounters(id) { store.resetCounters(id); showToast("Counters reset"); render(); },
    toggleLinked(pid, cid) { store.toggleLinkedCounterLink(pid, cid); render(); },
    stepLinked(pid, cid, delta) {
      const didWrap = store.incrementLinkedCounter(pid, cid, delta);
      if (didWrap) showToast(store.lastAlertBanner || "Counter cycle completed!");
      render();
    },
    deleteLinked(pid, cid) { store.deleteLinkedCounter(pid, cid); render(); },
    deleteReminder(pid, rid) { store.deleteRowReminder(pid, rid); render(); },
    toggleStep(pid, sid) { store.toggleProjectStep(pid, sid); render(); },
    deleteStep(pid, sid) { store.deleteProjectStep(pid, sid); render(); },
    addMissingMaterials(pid) {
      const n = store.addMissingMaterials(pid);
      showToast(n > 0 ? `Added ${n} missing item${n === 1 ? "" : "s"} to Shopping List` : "All yarn & needles already in stash!");
      render();
    },

    // Focus Mode
    openFocus(id) {
      ui.focusProjectId = id;
      ui.sessionSeconds = 0;
      ui.sessionRowsDelta = 0;
      syncWakeLock();
      render();
    },
    closeFocus() {
      stopTimer();
      ui.focusProjectId = null;
      syncWakeLock();
      render();
    },
    stepFocusRow(delta) {
      if (!ui.focusProjectId) return;
      if (delta > 0) ui.sessionRowsDelta += delta;
      else ui.sessionRowsDelta = Math.max(0, ui.sessionRowsDelta + delta);
      this.stepRow(ui.focusProjectId, delta);
    },
    toggleTimer() {
      if (ui.timerRunning) {
        stopTimer();
      } else {
        ui.timerRunning = true;
        ui.timerHandle = setInterval(() => {
          ui.sessionSeconds += 1;
          const el = document.getElementById("focus-timer-readout");
          if (el) el.textContent = fmtDuration(ui.sessionSeconds);
        }, 1000);
      }
      render();
    },
    toggleWakeLock(checked) { ui.wakeLockEnabled = checked; syncWakeLock(); },

    // Project Modals
    openNewProjectModal() {
      openModal(`
        <h3 class="card-title">New Project</h3>
        <div><label class="field-label">Title</label><input id="np-title" placeholder="Cozy Garter Cowl" /></div>
        <div><label class="field-label">Description</label><input id="np-sub" placeholder="Soft weekend knit" /></div>
        <div class="grid-2">
          <div><label class="field-label">Yarn Weight</label>
            <select id="np-wt">${calc.YARN_WEIGHTS.map(w => `<option value="${w.id}" ${w.id === 4 ? "selected" : ""}>${w.label}</option>`).join("")}</select>
          </div>
          <div><label class="field-label">Target Rows</label><input id="np-rows" type="number" value="80" /></div>
        </div>
        <div class="grid-2">
          <button type="button" class="btn btn-block" onclick="KnitCraftApp.closeModal()">Cancel</button>
          <button type="button" class="btn btn-accent btn-block" onclick="KnitCraftApp.saveNewProject()">Save</button>
        </div>
      `);
    },
    saveNewProject() {
      const title = document.getElementById("np-title").value.trim();
      if (!title) return;
      store.addProject({
        title,
        subtitle: document.getElementById("np-sub").value.trim(),
        yarnWeight: Number(document.getElementById("np-wt").value),
        targetRows: Number(document.getElementById("np-rows").value) || 80
      });
      closeModal();
      showToast("Project created");
      render();
    },
    openAddLinkedModal(pid) {
      openModal(`
        <h3 class="card-title">New Linked Counter</h3>
        <div><label class="field-label">Name</label><input id="lc-name" placeholder="e.g., Sleeve Decrease" /></div>
        <div class="grid-2">
          <div><label class="field-label">Cycle Length (0=free)</label><input id="lc-cycle" type="number" value="6" min="0" /></div>
          <div><label class="field-label">Start Row</label><input id="lc-start" type="number" value="1" min="1" /></div>
        </div>
        <div><label class="field-label">Alert on Wrap (optional)</label><input id="lc-alert" placeholder="Decrease 1 st at each edge" /></div>
        <label class="row" style="font-size:12px;"><input id="lc-link" type="checkbox" style="width:auto;" checked /> Link to main row counter</label>
        <div class="grid-2">
          <button type="button" class="btn btn-block" onclick="KnitCraftApp.closeModal()">Cancel</button>
          <button type="button" class="btn btn-accent btn-block" onclick="KnitCraftApp.saveLinked('${pid}')">Add</button>
        </div>
      `);
    },
    saveLinked(pid) {
      const name = document.getElementById("lc-name").value.trim();
      if (!name) return;
      store.addLinkedCounter(pid, {
        name,
        cycleLength: Number(document.getElementById("lc-cycle").value) || 0,
        startRow: Number(document.getElementById("lc-start").value) || 1,
        autoWrap: true,
        linkedToMainRow: document.getElementById("lc-link").checked,
        alertOnWrap: document.getElementById("lc-alert").value.trim() || null,
        tintHex: "5E7A66"
      });
      closeModal(); render();
    },
    openAddReminderModal(pid) {
      const p = store.getProject(pid);
      openModal(`
        <h3 class="card-title">New Row Reminder</h3>
        <div><label class="field-label">Title</label><input id="rm-title" placeholder="Twist Cable" /></div>
        <div><label class="field-label">Message</label><input id="rm-msg" placeholder="Work C4F across center panel" /></div>
        <div class="grid-2">
          <div><label class="field-label">Specific Row</label><input id="rm-row" type="number" value="${(p ? p.counter.currentRow : 0) + 2}" /></div>
          <div><label class="field-label">OR Every N Rows</label><input id="rm-every" type="number" placeholder="blank = exact" /></div>
        </div>
        <div class="grid-2">
          <button type="button" class="btn btn-block" onclick="KnitCraftApp.closeModal()">Cancel</button>
          <button type="button" class="btn btn-accent btn-block" onclick="KnitCraftApp.saveReminder('${pid}')">Add</button>
        </div>
      `);
    },
    saveReminder(pid) {
      const title = document.getElementById("rm-title").value.trim();
      const message = document.getElementById("rm-msg").value.trim();
      if (!title || !message) return;
      const everyVal = document.getElementById("rm-every").value.trim();
      store.addRowReminder(pid, {
        title, message,
        triggerRow: everyVal ? null : Number(document.getElementById("rm-row").value),
        everyNRows: everyVal ? Number(everyVal) : null,
        startRow: 1
      });
      closeModal(); render();
    },
    openAddStepModal(pid) {
      openModal(`
        <h3 class="card-title">Add Pattern Step</h3>
        <div><label class="field-label">Section Title</label><input id="st-title" placeholder="Cuff Ribbing" /></div>
        <div><label class="field-label">Row Hint</label><input id="st-hint" placeholder="Rows 1–12" /></div>
        <div><label class="field-label">Instruction</label><textarea id="st-inst" placeholder="Work k1, p1 ribbing..."></textarea></div>
        <div class="grid-2">
          <button type="button" class="btn btn-block" onclick="KnitCraftApp.closeModal()">Cancel</button>
          <button type="button" class="btn btn-accent btn-block" onclick="KnitCraftApp.saveStep('${pid}')">Save</button>
        </div>
      `);
    },
    saveStep(pid) {
      const title = document.getElementById("st-title").value.trim();
      const inst = document.getElementById("st-inst").value.trim();
      if (!title || !inst) return;
      store.addProjectStep(pid, title, inst, document.getElementById("st-hint").value.trim());
      closeModal(); render();
    },
    openAbbrModal(code) {
      const a = store.getAbbreviation(code);
      if (!a) return;
      openModal(`
        <div class="row-between"><span class="pill pill-plum mono" style="font-size:15px;">${esc(a.code)}</span><span class="pill pill-soft">${esc(a.category)}</span></div>
        <h3 class="card-title">${esc(a.fullName)}</h3>
        <div class="muted">${esc(a.explanation)}</div>
        <button type="button" class="btn btn-accent btn-block" onclick="KnitCraftApp.closeModal()">Got it</button>
      `);
    },

    // Stash
    setStashSection(s) { ui.stashSection = s; render(); },
    adjustStash(id, delta) { store.adjustStashSkeins(id, delta); render(); },
    deleteStashYarn(id) { store.deleteStashYarn(id); render(); },
    deleteNeedle(id) { store.deleteNeedle(id); render(); },
    toggleShop(id) { store.toggleShoppingPurchased(id); render(); },
    adjustShopQty(id, delta) { store.adjustShoppingQty(id, delta); render(); },
    deleteShop(id) { store.deleteShoppingItem(id); render(); },
    movePurchased() { const n = store.movePurchasedToInventory(); showToast(`Moved ${n} purchased item${n === 1 ? "" : "s"} to inventory`); render(); },
    openStashAddModal() {
      if (ui.stashSection === "yarns") {
        openModal(`
          <h3 class="card-title">Add Yarn to Stash</h3>
          <div><label class="field-label">Quick-Fill Preset</label>
            <select onchange="KnitCraftApp.applyYarnPreset(this.value)">
              <option value="">Custom yarn…</option>
              ${store.yarnPresets.map(p => `<option value="${p.id}">${esc(p.name)} (${esc(calc.getWeight(p.yarnWeight).label)})</option>`).join("")}
            </select>
          </div>
          <div><label class="field-label">Name</label><input id="sy-name" placeholder="Merino Worsted" /></div>
          <div class="grid-2">
            <div><label class="field-label">Brand</label><input id="sy-brand" placeholder="Loom & Meadow" /></div>
            <div><label class="field-label">Colorway</label><input id="sy-color" value="Terracotta" /></div>
            <div><label class="field-label">Skeins</label><input id="sy-skeins" type="number" step="0.5" value="2" /></div>
            <div><label class="field-label">Yds / Skein</label><input id="sy-yds" type="number" value="218" /></div>
          </div>
          <div class="grid-2">
            <button type="button" class="btn btn-block" onclick="KnitCraftApp.closeModal()">Cancel</button>
            <button type="button" class="btn btn-accent btn-block" onclick="KnitCraftApp.saveStashYarn()">Save</button>
          </div>
        `);
      } else if (ui.stashSection === "needles") {
        openModal(`
          <h3 class="card-title">Add Needle / Hook</h3>
          <div class="grid-2">
            <div><label class="field-label">Type</label><select id="nd-type">${NEEDLE_TYPES.map(t => `<option value="${t.id}">${t.short}</option>`).join("")}</select></div>
            <div><label class="field-label">Size</label><select id="nd-mm">${store.needleConversions.map(n => `<option value="${n.mm}" ${n.mm === 5 ? "selected" : ""}>${n.us} (${calc.formatMM(n.mm)})</option>`).join("")}</select></div>
          </div>
          <div class="grid-2">
            <div><label class="field-label">Material</label><input id="nd-mat" value="Bamboo" /></div>
            <div><label class="field-label">Cable (in)</label><input id="nd-cable" type="number" placeholder="24" /></div>
          </div>
          <div class="grid-2">
            <button type="button" class="btn btn-block" onclick="KnitCraftApp.closeModal()">Cancel</button>
            <button type="button" class="btn btn-accent btn-block" onclick="KnitCraftApp.saveNeedle()">Save</button>
          </div>
        `);
      } else {
        openModal(`
          <h3 class="card-title">Add Shopping Item</h3>
          <div><label class="field-label">Name</label><input id="sh-name" placeholder="Locking Stitch Markers" /></div>
          <div class="grid-2">
            <div><label class="field-label">Category</label><select id="sh-cat"><option value="yarn">Yarn</option><option value="needles">Needles</option><option value="notions">Notions</option></select></div>
            <div><label class="field-label">Quantity</label><input id="sh-qty" type="number" min="1" value="1" /></div>
          </div>
          <div><label class="field-label">Est. Unit Price ($)</label><input id="sh-price" type="number" step="0.5" value="14" /></div>
          <div class="grid-2">
            <button type="button" class="btn btn-block" onclick="KnitCraftApp.closeModal()">Cancel</button>
            <button type="button" class="btn btn-accent btn-block" onclick="KnitCraftApp.saveShopItem()">Add</button>
          </div>
        `);
      }
    },
    applyYarnPreset(id) {
      const p = store.getYarnPreset(id);
      if (!p) return;
      document.getElementById("sy-name").value = p.name;
      document.getElementById("sy-brand").value = p.brand;
      document.getElementById("sy-yds").value = p.yardagePerSkein;
      if (p.colorways[0]) document.getElementById("sy-color").value = p.colorways[0].name;
    },
    saveStashYarn() {
      const name = document.getElementById("sy-name").value.trim();
      if (!name) return;
      store.addStashYarn({
        name,
        brand: document.getElementById("sy-brand").value.trim(),
        colorwayName: document.getElementById("sy-color").value.trim() || "Custom",
        colorwayHex: "B85D43",
        skeinsOwned: Number(document.getElementById("sy-skeins").value) || 1,
        yardsPerSkein: Number(document.getElementById("sy-yds").value) || 200
      });
      closeModal(); render();
    },
    saveNeedle() {
      const mm = Number(document.getElementById("nd-mm").value);
      const entry = calc.closestNeedle(mm, store.needleConversions);
      store.addNeedle({
        type: document.getElementById("nd-type").value,
        sizeUS: entry.us, sizeMM: entry.mm,
        material: document.getElementById("nd-mat").value.trim() || "Standard",
        cableLengthInches: document.getElementById("nd-cable").value || null
      });
      closeModal(); render();
    },
    saveShopItem() {
      const name = document.getElementById("sh-name").value.trim();
      if (!name) return;
      store.addShoppingItem({
        name,
        category: document.getElementById("sh-cat").value,
        quantity: Number(document.getElementById("sh-qty").value) || 1,
        estimatedUnitPrice: Number(document.getElementById("sh-price").value) || 0
      });
      closeModal(); render();
    },

    // Guides
    setGuideSection(s) { ui.guideSection = s; render(); },
    setAbbrSearch(v) { ui.abbrSearch = v; render(); },
    openGuide(id) { ui.activeGuideId = id; ui.activePatternId = null; render(); },
    openStitch(id) { ui.activePatternId = id; ui.activeGuideId = null; render(); },
    closeGuide() { ui.activeGuideId = null; ui.activePatternId = null; render(); },
    toggleGuideStep(sid) { store.toggleGuideStep(sid); render(); },
    resetGuide(gid) { const g = store.getGuide(gid); if (g) store.resetGuideProgress(g); render(); },

    // Tools & Quick Counter
    setToolTab(t) { ui.toolTab = t; render(); },
    stepQuick(d) { store.incrementQuick(d); render(); },
    stepQuickRepeat(d) { store.incrementQuickRepeat(d); render(); },
    undoQuick() { store.undoQuick(); render(); },
    resetQuick() { store.resetQuick(); showToast("Quick counter reset"); render(); },
    setCalcUnit(u) { ui.calc.unit = u; ui.calc.swatch = u === "in" ? 4 : 10; render(); },
    setCalc(k, v) { ui.calc[k] = v; render(); },
    pickPresetForCalc(id) {
      const p = store.getYarnPreset(id);
      if (!p) return;
      ui.calc.weight = p.yarnWeight;
      ui.calc.ydsPerSkein = p.yardagePerSkein;
      render();
    },

    // Portable JSON Backup
    exportBackupFile() {
      const json = store.exportSnapshotJSON();
      const blob = new Blob([json], { type: "application/json" });
      const url = URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download = "knitcraft-backup.json";
      document.body.appendChild(a);
      a.click();
      a.remove();
      URL.revokeObjectURL(url);
      ui.backupMsg = "Exported knitcraft-backup.json (schema v2).";
      ui.backupErr = false;
      render();
    },
    importBackupFile(input) {
      const file = input.files && input.files[0];
      if (!file) return;
      const reader = new FileReader();
      reader.onload = () => {
        try {
          store.importSnapshotJSON(String(reader.result));
          ui.backupMsg = "Backup imported! Projects & stash updated.";
          ui.backupErr = false;
        } catch (err) {
          ui.backupMsg = "Import failed: " + err.message;
          ui.backupErr = true;
        }
        input.value = "";
        render();
      };
      reader.readAsText(file);
    },
    openCopyPasteBackupModal() {
      openModal(`
        <h3 class="card-title">Backup JSON (Schema v2)</h3>
        <div class="muted" style="font-size:12px;">Copy this JSON into the iOS app or paste JSON exported from iPhone below.</div>
        <textarea id="bp-text" class="mono" style="min-height:180px;font-size:11px;">${esc(store.exportSnapshotJSON())}</textarea>
        <div class="grid-2">
          <button type="button" class="btn btn-block" onclick="KnitCraftApp.copyBackupText()">Copy All</button>
          <button type="button" class="btn btn-accent btn-block" onclick="KnitCraftApp.importBackupText()">Import Pasted</button>
        </div>
        <button type="button" class="btn btn-block" onclick="KnitCraftApp.closeModal()">Close</button>
      `);
    },
    copyBackupText() {
      const el = document.getElementById("bp-text");
      if (navigator.clipboard) navigator.clipboard.writeText(el.value).catch(() => {});
      ui.backupMsg = "Copied JSON to clipboard.";
      ui.backupErr = false;
      closeModal(); render();
    },
    importBackupText() {
      try {
        store.importSnapshotJSON(document.getElementById("bp-text").value);
        ui.backupMsg = "Imported pasted JSON backup.";
        ui.backupErr = false;
      } catch (err) {
        ui.backupMsg = "Invalid backup JSON: " + err.message;
        ui.backupErr = true;
      }
      closeModal(); render();
    },
    resetDemoData() {
      store.resetToDemoData();
      ui.activeProjectId = null;
      ui.backupMsg = "Restored starter demo data.";
      ui.backupErr = false;
      showToast("Restored starter demo data");
      render();
    },
    closeModal
  };

  // Keyboard shortcuts for Focus Mode
  document.addEventListener("keydown", (e) => {
    if (!ui.focusProjectId) return;
    if (e.target && (e.target.tagName === "INPUT" || e.target.tagName === "TEXTAREA")) return;
    if (e.code === "Space" || e.code === "ArrowUp") {
      e.preventDefault();
      window.KnitCraftApp.stepFocusRow(1);
    } else if (e.code === "ArrowDown") {
      e.preventDefault();
      window.KnitCraftApp.stepFocusRow(-1);
    } else if (e.key === "z" || e.key === "Z") {
      e.preventDefault();
      window.KnitCraftApp.undoRow(ui.focusProjectId);
    } else if (e.code === "Escape") {
      e.preventDefault();
      window.KnitCraftApp.closeFocus();
    }
  });

  // Restore saved theme
  (function initTheme() {
    let t = "light";
    try {
      const saved = localStorage.getItem("knitcraft_preview_theme");
      if (saved === "dark" || saved === "light") t = saved;
      else if (window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches) t = "dark";
    } catch {}
    document.documentElement.setAttribute("data-theme", t);
    const btn = document.getElementById("theme-toggle-btn");
    if (btn) btn.textContent = t === "dark" ? "Light" : "Dark";
  })();

  window.addEventListener("resize", () => {
    if (art) requestAnimationFrame(() => art.drawAllCanvases());
  });

  render();
})();
