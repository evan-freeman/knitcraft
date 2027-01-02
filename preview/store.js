(function (root) {
  "use strict";

  const STORAGE_KEY = "knitcraft_preview_v2";
  const MAX_UNDO = 25;

  function clone(v) {
    return JSON.parse(JSON.stringify(v));
  }

  function isoNowUTC() {
    return new Date().toISOString().replace(/\.\d{3}Z$/, "Z");
  }

  function makeUUID() {
    if (root.crypto && typeof root.crypto.randomUUID === "function") {
      return root.crypto.randomUUID().toLowerCase();
    }
    return "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx".replace(/[xy]/g, (c) => {
      const r = (Math.random() * 16) | 0;
      const v = c === "x" ? r : (r & 0x3) | 0x8;
      return v.toString(16);
    });
  }

  function createStore(seedBundle, counterEngine, persistence) {
    const engine = counterEngine || root.KnitCraftCounterEngine;
    const seed = seedBundle || root.KNITCRAFT_SEED;
    const storage = persistence || (typeof localStorage !== "undefined" ? {
      load() {
        try { return localStorage.getItem(STORAGE_KEY); } catch { return null; }
      },
      save(text) {
        try { localStorage.setItem(STORAGE_KEY, text); } catch {}
      }
    } : {
      load() { return null; },
      save() {}
    });

    const undoStacks = new Map();
    let quickUndoStack = [];
    let lastAlertBanner = null;

    function buildSeedSnapshot() {
      return {
        schemaVersion: 2,
        projects: clone(seed.projects),
        stashYarns: clone(seed.stashYarns),
        needles: clone(seed.needles),
        shoppingList: clone(seed.shoppingList),
        completedGuideStepIDs: [],
        quickCounter: clone(seed.quickCounter || {
          currentRow: 0, targetRows: 40, repeatCount: 0, repeatCycleLength: 4,
          autoWrapRepeat: true, stitchCount: 20, linkedCounters: [], rowReminders: []
        })
      };
    }

    function normalizeSnapshot(raw) {
      if (!raw || typeof raw !== "object") {
        throw new Error("Backup JSON must be an object.");
      }
      if (raw.schemaVersion !== 2) {
        throw new Error(`Unsupported schemaVersion ${raw.schemaVersion}; expected 2.`);
      }
      if (!Array.isArray(raw.projects) || !Array.isArray(raw.stashYarns) || !Array.isArray(raw.needles) || !Array.isArray(raw.shoppingList)) {
        throw new Error("Backup JSON is missing required arrays.");
      }
      return {
        schemaVersion: 2,
        projects: clone(raw.projects),
        stashYarns: clone(raw.stashYarns),
        needles: clone(raw.needles),
        shoppingList: clone(raw.shoppingList),
        completedGuideStepIDs: Array.isArray(raw.completedGuideStepIDs) ? clone(raw.completedGuideStepIDs) : [],
        quickCounter: raw.quickCounter ? clone(raw.quickCounter) : clone(seed.quickCounter)
      };
    }

    let snapshot;
    const savedRaw = storage.load();
    if (savedRaw) {
      try {
        snapshot = normalizeSnapshot(JSON.parse(savedRaw));
      } catch {
        snapshot = buildSeedSnapshot();
      }
    } else {
      snapshot = buildSeedSnapshot();
    }

    function persist() {
      storage.save(JSON.stringify(snapshot));
    }

    function pushUndo(projectID, counterState) {
      const stack = undoStacks.get(projectID) || [];
      stack.push(clone(counterState));
      if (stack.length > MAX_UNDO) stack.shift();
      undoStacks.set(projectID, stack);
    }

    function getProject(id) {
      return snapshot.projects.find(p => p.id === id) || null;
    }

    function stashAvailable(material) {
      return snapshot.stashYarns
        .filter(item => {
          if (material.yarnPresetID && item.yarnPresetID === material.yarnPresetID) return true;
          return item.name.toLowerCase() === String(material.name || "").toLowerCase();
        })
        .reduce((sum, item) => sum + (Number(item.skeinsOwned) || 0), 0);
    }

    function hasNeedleMM(mm) {
      return snapshot.needles.some(n => Math.abs((Number(n.sizeMM) || 0) - mm) < 0.05);
    }

    function parseFirstNum(txt) {
      const m = String(txt || "").match(/\d+(\.\d+)?/);
      return m ? parseFloat(m[0]) : null;
    }

    return {
      get snapshot() { return snapshot; },
      get yarnPresets() { return seed.yarnPresets || []; },
      get guides() { return seed.guides || []; },
      get stitchPatterns() { return seed.stitchPatterns || []; },
      get abbreviations() { return seed.abbreviations || []; },
      get needleConversions() { return seed.needleConversions || []; },
      get lastAlertBanner() { return lastAlertBanner; },

      getProject,
      getGuide: (id) => (seed.guides || []).find(g => g.id === id) || null,
      getStitchPattern: (id) => (seed.stitchPatterns || []).find(s => s.id === id) || null,
      getAbbreviation: (code) => (seed.abbreviations || []).find(a => a.code.toLowerCase() === String(code || "").toLowerCase()) || null,
      getYarnPreset: (id) => (seed.yarnPresets || []).find(p => p.id === id) || null,
      stashAvailable,

      totalRowsLogged: () => snapshot.projects.reduce((s, p) => s + (Number(p.counter.currentRow) || 0), 0),
      totalTrackedSeconds: () => snapshot.projects.reduce((s, p) => s + (Number(p.totalTrackedSeconds) || 0), 0),
      activeProjectsCount: () => snapshot.projects.filter(p => p.status === "inProgress").length,
      totalStashSkeins: () => snapshot.stashYarns.reduce((s, y) => s + (Number(y.skeinsOwned) || 0), 0),
      totalStashYards: () => snapshot.stashYarns.reduce((s, y) => s + Math.round((Number(y.skeinsOwned) || 0) * (Number(y.yardsPerSkein) || 0)), 0),
      shoppingSubtotal: () => snapshot.shoppingList.reduce((s, i) => s + (Number(i.quantity) || 0) * (Number(i.estimatedUnitPrice) || 0), 0),
      purchasedCount: () => snapshot.shoppingList.filter(i => i.isPurchased).length,
      unpurchasedCount: () => snapshot.shoppingList.filter(i => !i.isPurchased).length,

      canUndo(projectID) {
        const stack = undoStacks.get(projectID);
        return Boolean(stack && stack.length > 0);
      },

      undoLast(projectID) {
        const proj = getProject(projectID);
        const stack = undoStacks.get(projectID);
        if (!proj || !stack || !stack.length) return false;
        proj.counter = stack.pop();
        proj.updatedAt = isoNowUTC();
        lastAlertBanner = null;
        persist();
        return true;
      },

      incrementRow(projectID, delta) {
        const proj = getProject(projectID);
        if (!proj) return [];
        pushUndo(projectID, proj.counter);
        const res = engine.advanceMainRow(proj.counter, delta);
        proj.counter = res.counter;
        proj.updatedAt = isoNowUTC();
        if (res.wrapAlerts.length) {
          const w = res.wrapAlerts[res.wrapAlerts.length - 1];
          lastAlertBanner = `${w.title}: ${w.message}`;
        } else if (res.activeReminders.length) {
          const r = res.activeReminders[0];
          lastAlertBanner = `${r.title}: ${r.message}`;
        } else {
          lastAlertBanner = null;
        }
        persist();
        return [...res.wrapAlerts, ...res.activeReminders];
      },

      updateProjectStatus(projectID, status) {
        const proj = getProject(projectID);
        if (!proj) return;
        proj.status = status;
        proj.updatedAt = isoNowUTC();
        persist();
      },

      updateProjectNotes(projectID, notes) {
        const proj = getProject(projectID);
        if (!proj) return;
        proj.notes = notes;
        proj.updatedAt = isoNowUTC();
        persist();
      },

      addProject(projectData) {
        const now = isoNowUTC();
        const proj = {
          id: makeUUID(),
          title: projectData.title,
          subtitle: projectData.subtitle || "Custom knitting project",
          status: projectData.status || "planned",
          difficulty: projectData.difficulty || "beginner",
          estimatedHours: Number(projectData.estimatedHours) || 8,
          yarnWeight: Number(projectData.yarnWeight ?? 4),
          needleSizeUS: projectData.needleSizeUS || "US 8",
          needleSizeMM: projectData.needleSizeMM || "5.0 mm",
          gaugeSummary: projectData.gaugeSummary || "18 sts x 24 rows = 4 in",
          finishedDimensions: projectData.finishedDimensions || "One size",
          materials: projectData.materials || [],
          steps: projectData.steps || [
            { id: makeUUID(), order: 1, sectionTitle: "Cast On", instruction: "Cast on stitches loosely.", rowHint: "Setup", abbreviationsUsed: ["CO"], isCompleted: false },
            { id: makeUUID(), order: 2, sectionTitle: "Body", instruction: "Work pattern to target length.", rowHint: "Main", abbreviationsUsed: ["k", "p"], isCompleted: false },
            { id: makeUUID(), order: 3, sectionTitle: "Bind Off", instruction: "Bind off loosely and weave in tails.", rowHint: "Finish", abbreviationsUsed: ["BO"], isCompleted: false }
          ],
          counter: {
            currentRow: 0,
            targetRows: Math.max(1, Number(projectData.targetRows) || 80),
            repeatCount: 0,
            repeatCycleLength: Math.max(0, Number(projectData.repeatCycleLength) || 4),
            autoWrapRepeat: true,
            stitchCount: Math.max(0, Number(projectData.stitchCount) || 40),
            linkedCounters: [],
            rowReminders: []
          },
          stitchChart: null,
          totalTrackedSeconds: 0,
          trackedRowsLogged: 0,
          notes: projectData.notes || "",
          accentHex: projectData.accentHex || "B85D43",
          createdAt: now,
          updatedAt: now,
          isCustom: true
        };
        snapshot.projects.unshift(proj);
        persist();
        return proj;
      },

      deleteProject(projectID) {
        snapshot.projects = snapshot.projects.filter(p => p.id !== projectID);
        undoStacks.delete(projectID);
        persist();
      },

      resetCounters(projectID) {
        const proj = getProject(projectID);
        if (!proj) return;
        pushUndo(projectID, proj.counter);
        proj.counter.currentRow = 0;
        proj.counter.repeatCount = 0;
        for (const lc of proj.counter.linkedCounters) {
          lc.currentValue = 0;
          lc.completedCycles = 0;
        }
        proj.updatedAt = isoNowUTC();
        lastAlertBanner = null;
        persist();
      },

      addLinkedCounter(projectID, lcData) {
        const proj = getProject(projectID);
        if (!proj) return;
        proj.counter.linkedCounters.push({
          id: makeUUID(),
          name: lcData.name,
          currentValue: 0,
          cycleLength: Math.max(0, Number(lcData.cycleLength) || 0),
          completedCycles: 0,
          autoWrap: Boolean(lcData.autoWrap),
          linkedToMainRow: Boolean(lcData.linkedToMainRow),
          startRow: Math.max(1, Number(lcData.startRow) || 1),
          alertOnWrap: lcData.alertOnWrap || null,
          tintHex: lcData.tintHex || "5E7A66"
        });
        proj.updatedAt = isoNowUTC();
        persist();
      },

      incrementLinkedCounter(projectID, counterID, delta) {
        const proj = getProject(projectID);
        if (!proj) return false;
        const idx = proj.counter.linkedCounters.findIndex(c => c.id === counterID);
        if (idx < 0) return false;
        pushUndo(projectID, proj.counter);
        const res = engine.incrementLinkedCounter(proj.counter.linkedCounters[idx], delta);
        proj.counter.linkedCounters[idx] = res.counter;
        if (res.didWrap && res.counter.alertOnWrap) {
          lastAlertBanner = `${res.counter.name}: ${res.counter.alertOnWrap}`;
        }
        proj.updatedAt = isoNowUTC();
        persist();
        return res.didWrap;
      },

      toggleLinkedCounterLink(projectID, counterID) {
        const proj = getProject(projectID);
        if (!proj) return;
        const lc = proj.counter.linkedCounters.find(c => c.id === counterID);
        if (!lc) return;
        lc.linkedToMainRow = !lc.linkedToMainRow;
        proj.updatedAt = isoNowUTC();
        persist();
      },

      deleteLinkedCounter(projectID, counterID) {
        const proj = getProject(projectID);
        if (!proj) return;
        proj.counter.linkedCounters = proj.counter.linkedCounters.filter(c => c.id !== counterID);
        proj.updatedAt = isoNowUTC();
        persist();
      },

      addRowReminder(projectID, remData) {
        const proj = getProject(projectID);
        if (!proj) return;
        proj.counter.rowReminders.push({
          id: makeUUID(),
          title: remData.title,
          message: remData.message,
          triggerRow: remData.triggerRow != null ? Math.max(1, Number(remData.triggerRow)) : null,
          everyNRows: remData.everyNRows != null ? Math.max(2, Number(remData.everyNRows)) : null,
          startRow: Math.max(1, Number(remData.startRow) || 1)
        });
        proj.updatedAt = isoNowUTC();
        persist();
      },

      deleteRowReminder(projectID, remID) {
        const proj = getProject(projectID);
        if (!proj) return;
        proj.counter.rowReminders = proj.counter.rowReminders.filter(r => r.id !== remID);
        proj.updatedAt = isoNowUTC();
        persist();
      },

      toggleProjectStep(projectID, stepID) {
        const proj = getProject(projectID);
        if (!proj) return;
        const step = proj.steps.find(s => s.id === stepID);
        if (!step) return;
        step.isCompleted = !step.isCompleted;
        proj.updatedAt = isoNowUTC();
        persist();
      },

      addProjectStep(projectID, title, instruction, rowHint) {
        const proj = getProject(projectID);
        if (!proj) return;
        const maxOrder = proj.steps.reduce((m, s) => Math.max(m, s.order), 0);
        proj.steps.push({
          id: makeUUID(),
          order: maxOrder + 1,
          sectionTitle: title,
          instruction,
          rowHint: rowHint || null,
          abbreviationsUsed: [],
          isCompleted: false
        });
        proj.updatedAt = isoNowUTC();
        persist();
      },

      deleteProjectStep(projectID, stepID) {
        const proj = getProject(projectID);
        if (!proj) return;
        proj.steps = proj.steps.filter(s => s.id !== stepID);
        proj.steps.forEach((s, i) => { s.order = i + 1; });
        proj.updatedAt = isoNowUTC();
        persist();
      },

      recordSessionTime(projectID, seconds, rowsDelta) {
        const proj = getProject(projectID);
        if (!proj) return;
        proj.totalTrackedSeconds = (Number(proj.totalTrackedSeconds) || 0) + Math.max(0, Math.round(seconds || 0));
        proj.trackedRowsLogged = (Number(proj.trackedRowsLogged) || 0) + Math.max(0, Math.round(rowsDelta || 0));
        proj.updatedAt = isoNowUTC();
        persist();
      },

      addMissingMaterials(projectID) {
        const proj = getProject(projectID);
        if (!proj) return 0;
        let added = 0;
        for (const mat of proj.materials) {
          if (mat.category === "yarn") {
            const owned = stashAvailable(mat);
            const missing = Math.ceil(Math.max(0, Number(mat.quantityNeeded) - owned));
            if (missing <= 0) continue;
            const existing = snapshot.shoppingList.find(s =>
              !s.isPurchased && s.category === "yarn" &&
              s.name.toLowerCase() === mat.name.toLowerCase() &&
              (s.colorwayName || "").toLowerCase() === (mat.colorwayName || "").toLowerCase()
            );
            if (existing) {
              existing.quantity = Math.max(existing.quantity, missing);
            } else {
              const preset = mat.yarnPresetID ? (seed.yarnPresets || []).find(p => p.id === mat.yarnPresetID) : null;
              snapshot.shoppingList.unshift({
                id: makeUUID(),
                yarnPresetID: mat.yarnPresetID || null,
                name: mat.name,
                brand: preset ? preset.brand : "",
                category: "yarn",
                colorwayName: mat.colorwayName || null,
                colorwayHex: mat.colorwayHex || null,
                quantity: missing,
                estimatedUnitPrice: 14.00,
                isPurchased: false,
                notes: `Needed for ${proj.title}`,
                yarnWeight: preset ? preset.yarnWeight : proj.yarnWeight,
                yardsPerSkein: preset ? preset.yardagePerSkein : 200,
                gramsPerSkein: preset ? preset.gramsPerSkein : 100,
                fiberContent: preset ? preset.fiberContent : null,
                needleSizeUS: null,
                needleSizeMM: null,
                needleType: null
              });
            }
            added++;
          } else if (mat.category === "needles") {
            const mm = parseFirstNum(proj.needleSizeMM);
            if (mm != null && hasNeedleMM(mm)) continue;
            if (!snapshot.shoppingList.some(s => !s.isPurchased && s.name.toLowerCase() === mat.name.toLowerCase())) {
              snapshot.shoppingList.unshift({
                id: makeUUID(),
                yarnPresetID: null,
                name: mat.name,
                brand: "",
                category: "needles",
                colorwayName: null,
                colorwayHex: null,
                quantity: mat.quantityNeeded,
                estimatedUnitPrice: 0,
                isPurchased: false,
                notes: `Needed for ${proj.title}`,
                yarnWeight: null,
                yardsPerSkein: null,
                gramsPerSkein: null,
                fiberContent: null,
                needleSizeUS: proj.needleSizeUS,
                needleSizeMM: mm,
                needleType: "circular"
              });
              added++;
            }
          } else if (!snapshot.shoppingList.some(s => !s.isPurchased && s.name.toLowerCase() === mat.name.toLowerCase())) {
            snapshot.shoppingList.unshift({
              id: makeUUID(),
              yarnPresetID: null,
              name: mat.name,
              brand: "",
              category: mat.category,
              colorwayName: null,
              colorwayHex: null,
              quantity: mat.quantityNeeded,
              estimatedUnitPrice: 0,
              isPurchased: false,
              notes: `Needed for ${proj.title}`,
              yarnWeight: null,
              yardsPerSkein: null,
              gramsPerSkein: null,
              fiberContent: null,
              needleSizeUS: null,
              needleSizeMM: null,
              needleType: null
            });
            added++;
          }
        }
        if (added > 0) persist();
        return added;
      },

      addStashYarn(itemData) {
        const existing = snapshot.stashYarns.find(s => {
          if (itemData.yarnPresetID && s.yarnPresetID === itemData.yarnPresetID) {
            return s.colorwayName.toLowerCase() === itemData.colorwayName.toLowerCase();
          }
          return s.name.toLowerCase() === itemData.name.toLowerCase() &&
            s.colorwayName.toLowerCase() === itemData.colorwayName.toLowerCase();
        });
        if (existing) {
          existing.skeinsOwned = Math.round((existing.skeinsOwned + Math.max(0.5, Number(itemData.skeinsOwned) || 1)) * 10) / 10;
          if (itemData.dyeLot) existing.dyeLot = itemData.dyeLot;
          if (itemData.storageLocation) existing.storageLocation = itemData.storageLocation;
        } else {
          snapshot.stashYarns.unshift({
            id: makeUUID(),
            yarnPresetID: itemData.yarnPresetID || null,
            name: itemData.name,
            brand: itemData.brand || "Independent Dyer",
            yarnWeight: Number(itemData.yarnWeight ?? 4),
            fiberContent: itemData.fiberContent || "Wool",
            colorwayName: itemData.colorwayName || "Custom",
            colorwayHex: itemData.colorwayHex || "B85D43",
            dyeLot: itemData.dyeLot || "",
            skeinsOwned: Math.max(0.5, Number(itemData.skeinsOwned) || 1),
            yardsPerSkein: Math.max(1, Number(itemData.yardsPerSkein) || 200),
            gramsPerSkein: Math.max(1, Number(itemData.gramsPerSkein) || 100),
            storageLocation: itemData.storageLocation || "Main Basket",
            notes: itemData.notes || ""
          });
        }
        persist();
      },

      adjustStashSkeins(id, delta) {
        const item = snapshot.stashYarns.find(s => s.id === id);
        if (!item) return;
        item.skeinsOwned = Math.round(Math.max(0, item.skeinsOwned + delta) * 10) / 10;
        persist();
      },

      deleteStashYarn(id) {
        snapshot.stashYarns = snapshot.stashYarns.filter(s => s.id !== id);
        persist();
      },

      addNeedle(needleData) {
        snapshot.needles.unshift({
          id: makeUUID(),
          type: needleData.type,
          sizeUS: needleData.sizeUS,
          sizeMM: Number(needleData.sizeMM),
          cableLengthInches: needleData.cableLengthInches ? Number(needleData.cableLengthInches) : null,
          material: needleData.material || "Standard",
          brand: needleData.brand || "",
          inUseProjectTitle: needleData.inUseProjectTitle || null,
          notes: needleData.notes || ""
        });
        persist();
      },

      deleteNeedle(id) {
        snapshot.needles = snapshot.needles.filter(n => n.id !== id);
        persist();
      },

      addShoppingItem(itemData) {
        snapshot.shoppingList.unshift({
          id: makeUUID(),
          yarnPresetID: null,
          name: itemData.name,
          brand: itemData.brand || "",
          category: itemData.category || "yarn",
          colorwayName: itemData.colorwayName || null,
          colorwayHex: itemData.category === "yarn" ? (itemData.colorwayHex || "B85D43") : null,
          quantity: Math.max(1, Number(itemData.quantity) || 1),
          estimatedUnitPrice: Math.max(0, Number(itemData.estimatedUnitPrice) || 0),
          isPurchased: false,
          notes: itemData.notes || "",
          yarnWeight: itemData.category === "yarn" ? 4 : null,
          yardsPerSkein: itemData.category === "yarn" ? 200 : null,
          gramsPerSkein: itemData.category === "yarn" ? 100 : null,
          fiberContent: null,
          needleSizeUS: null,
          needleSizeMM: null,
          needleType: null
        });
        persist();
      },

      toggleShoppingPurchased(id) {
        const item = snapshot.shoppingList.find(s => s.id === id);
        if (!item) return;
        item.isPurchased = !item.isPurchased;
        persist();
      },

      adjustShoppingQty(id, delta) {
        const item = snapshot.shoppingList.find(s => s.id === id);
        if (!item) return;
        item.quantity = Math.max(1, item.quantity + delta);
        persist();
      },

      deleteShoppingItem(id) {
        snapshot.shoppingList = snapshot.shoppingList.filter(s => s.id !== id);
        persist();
      },

      movePurchasedToInventory() {
        const purchased = snapshot.shoppingList.filter(s => s.isPurchased);
        if (!purchased.length) return 0;
        let moved = 0;
        for (const item of purchased) {
          if (item.category === "yarn") {
            this.addStashYarn({
              yarnPresetID: item.yarnPresetID,
              name: item.name,
              brand: item.brand,
              yarnWeight: item.yarnWeight ?? 4,
              fiberContent: item.fiberContent || "Mixed Fiber",
              colorwayName: item.colorwayName || "Natural",
              colorwayHex: item.colorwayHex || "B85D43",
              dyeLot: "New Purchase",
              skeinsOwned: item.quantity,
              yardsPerSkein: item.yardsPerSkein || 200,
              gramsPerSkein: item.gramsPerSkein || 100,
              storageLocation: "Main Basket",
              notes: item.notes
            });
            moved++;
          } else if (item.category === "needles" || item.category === "hooks") {
            this.addNeedle({
              type: item.needleType || (item.category === "hooks" ? "crochetHook" : "circular"),
              sizeUS: item.needleSizeUS || "US 8",
              sizeMM: item.needleSizeMM || 5.0,
              material: "Standard",
              brand: item.brand,
              notes: item.notes
            });
            moved++;
          } else {
            moved++;
          }
        }
        snapshot.shoppingList = snapshot.shoppingList.filter(s => !s.isPurchased);
        persist();
        return moved;
      },

      toggleGuideStep(stepID) {
        const idx = snapshot.completedGuideStepIDs.indexOf(stepID);
        if (idx >= 0) snapshot.completedGuideStepIDs.splice(idx, 1);
        else snapshot.completedGuideStepIDs.push(stepID);
        persist();
      },

      guideProgress(guide) {
        if (!guide || !guide.steps.length) return 0;
        const done = guide.steps.filter(s => snapshot.completedGuideStepIDs.includes(s.id)).length;
        return done / guide.steps.length;
      },

      resetGuideProgress(guide) {
        const ids = new Set(guide.steps.map(s => s.id));
        snapshot.completedGuideStepIDs = snapshot.completedGuideStepIDs.filter(id => !ids.has(id));
        persist();
      },

      // Standalone Quick Counter
      get canUndoQuick() { return quickUndoStack.length > 0; },

      incrementQuick(delta) {
        quickUndoStack.push(clone(snapshot.quickCounter));
        if (quickUndoStack.length > MAX_UNDO) quickUndoStack.shift();
        snapshot.quickCounter.currentRow = Math.max(0, (Number(snapshot.quickCounter.currentRow) || 0) + delta);
        persist();
      },

      incrementQuickRepeat(delta) {
        quickUndoStack.push(clone(snapshot.quickCounter));
        if (quickUndoStack.length > MAX_UNDO) quickUndoStack.shift();
        const qc = snapshot.quickCounter;
        const cycle = Math.max(0, Number(qc.repeatCycleLength) || 0);
        if (qc.autoWrapRepeat && cycle > 0) {
          qc.repeatCount = (((Number(qc.repeatCount) || 0) + delta) % cycle + cycle) % cycle;
        } else {
          qc.repeatCount = Math.max(0, (Number(qc.repeatCount) || 0) + delta);
        }
        persist();
      },

      undoQuick() {
        if (!quickUndoStack.length) return;
        snapshot.quickCounter = quickUndoStack.pop();
        persist();
      },

      resetQuick() {
        quickUndoStack.push(clone(snapshot.quickCounter));
        snapshot.quickCounter.currentRow = 0;
        snapshot.quickCounter.repeatCount = 0;
        persist();
      },

      // Portable JSON Backup
      exportSnapshotJSON() {
        return JSON.stringify(snapshot, null, 2);
      },

      importSnapshotJSON(jsonString) {
        const parsed = JSON.parse(jsonString);
        snapshot = normalizeSnapshot(parsed);
        undoStacks.clear();
        quickUndoStack = [];
        lastAlertBanner = null;
        persist();
        return snapshot;
      },

      resetToDemoData() {
        snapshot = buildSeedSnapshot();
        undoStacks.clear();
        quickUndoStack = [];
        lastAlertBanner = null;
        persist();
      }
    };
  }

  const api = { createStore, isoNowUTC };
  root.KnitCraftStoreFactory = api;
  if (typeof module !== "undefined" && module.exports) {
    module.exports = api;
  }
})(typeof globalThis !== "undefined" ? globalThis : window);
