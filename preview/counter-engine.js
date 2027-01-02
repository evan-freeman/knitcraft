(function (root) {
  "use strict";

  function clone(value) {
    return JSON.parse(JSON.stringify(value));
  }

  function activeAlerts(row, counter) {
    if (!(row >= 1)) return [];
    const reminders = (counter && Array.isArray(counter.rowReminders)) ? counter.rowReminders : [];
    const alerts = [];
    for (const rem of reminders) {
      if (rem.triggerRow != null && Number(rem.triggerRow) === row) {
        alerts.push({ row, title: rem.title, message: rem.message, isWrapAlert: false });
      } else if (
        rem.everyNRows != null &&
        Number(rem.everyNRows) > 0 &&
        row >= (Number(rem.startRow) || 1) &&
        (row - (Number(rem.startRow) || 1)) % Number(rem.everyNRows) === 0
      ) {
        alerts.push({ row, title: rem.title, message: rem.message, isWrapAlert: false });
      }
    }
    return alerts;
  }

  function advanceMainRow(initial, delta) {
    const counter = clone(initial);
    if (!Array.isArray(counter.linkedCounters)) counter.linkedCounters = [];
    if (!Array.isArray(counter.rowReminders)) counter.rowReminders = [];

    const oldRow = Number(counter.currentRow) || 0;
    const newRow = Math.max(0, oldRow + Number(delta || 0));
    counter.currentRow = newRow;

    const wrapAlerts = [];

    if (newRow > oldRow) {
      for (let row = oldRow + 1; row <= newRow; row++) {
        for (const lc of counter.linkedCounters) {
          if (!lc.linkedToMainRow) continue;
          const startRow = Math.max(1, Number(lc.startRow) || 1);
          if (row < startRow) continue;

          const cycle = Math.max(0, Number(lc.cycleLength) || 0);
          if (lc.autoWrap && cycle > 0) {
            const nextVal = (Number(lc.currentValue) || 0) + 1;
            if (nextVal >= cycle) {
              lc.currentValue = 0;
              lc.completedCycles = (Number(lc.completedCycles) || 0) + 1;
              const msg = typeof lc.alertOnWrap === "string" ? lc.alertOnWrap.trim() : "";
              if (msg) {
                wrapAlerts.push({ row, title: lc.name, message: msg, isWrapAlert: true });
              }
            } else {
              lc.currentValue = nextVal;
            }
          } else {
            lc.currentValue = (Number(lc.currentValue) || 0) + 1;
          }
        }
      }
    } else if (newRow < oldRow) {
      for (let row = oldRow; row >= newRow + 1; row--) {
        for (const lc of counter.linkedCounters) {
          if (!lc.linkedToMainRow) continue;
          const startRow = Math.max(1, Number(lc.startRow) || 1);
          if (row < startRow) continue;

          const cycle = Math.max(0, Number(lc.cycleLength) || 0);
          if (lc.autoWrap && cycle > 0) {
            if ((Number(lc.currentValue) || 0) > 0) {
              lc.currentValue -= 1;
            } else if ((Number(lc.completedCycles) || 0) > 0) {
              lc.completedCycles -= 1;
              lc.currentValue = cycle - 1;
            }
          } else {
            lc.currentValue = Math.max(0, (Number(lc.currentValue) || 0) - 1);
          }
        }
      }
    }

    const activeReminders = activeAlerts(newRow, counter);
    return { counter, wrapAlerts, activeReminders };
  }

  function incrementLinkedCounter(initial, delta) {
    const lc = clone(initial);
    let didWrap = false;
    const cycle = Math.max(0, Number(lc.cycleLength) || 0);
    const steps = Number(delta || 0);

    if (steps > 0) {
      for (let i = 0; i < steps; i++) {
        if (lc.autoWrap && cycle > 0) {
          const next = (Number(lc.currentValue) || 0) + 1;
          if (next >= cycle) {
            lc.currentValue = 0;
            lc.completedCycles = (Number(lc.completedCycles) || 0) + 1;
            didWrap = true;
          } else {
            lc.currentValue = next;
          }
        } else {
          lc.currentValue = (Number(lc.currentValue) || 0) + 1;
        }
      }
    } else if (steps < 0) {
      for (let i = 0; i < -steps; i++) {
        if (lc.autoWrap && cycle > 0) {
          if ((Number(lc.currentValue) || 0) > 0) {
            lc.currentValue -= 1;
          } else if ((Number(lc.completedCycles) || 0) > 0) {
            lc.completedCycles -= 1;
            lc.currentValue = cycle - 1;
          }
        } else {
          lc.currentValue = Math.max(0, (Number(lc.currentValue) || 0) - 1);
        }
      }
    }

    return { counter: lc, didWrap };
  }

  function chartState(mode, startRow, rowCount, projectRow) {
    if (!(rowCount > 0)) {
      return {
        isActive: false,
        activeRowIndex: 0,
        activeRowNumber: 1,
        repeatNumber: 0,
        isRightSide: true,
        directionLabel: "Empty chart",
        arrowSymbol: "←"
      };
    }

    if (projectRow < startRow) {
      return {
        isActive: false,
        activeRowIndex: 0,
        activeRowNumber: 1,
        repeatNumber: 0,
        isRightSide: true,
        directionLabel: `Starts row ${startRow}`,
        arrowSymbol: "←"
      };
    }

    const offset = projectRow - startRow;
    const activeRowIndex = offset % rowCount;
    const activeRowNumber = activeRowIndex + 1;
    const repeatNumber = Math.floor(offset / rowCount) + 1;
    const isRightSide = mode === "inTheRound" ? true : (activeRowNumber % 2 === 1);
    const directionLabel = isRightSide ? "RS (read R → L)" : "WS (read L → R)";
    const arrowSymbol = isRightSide ? "←" : "→";

    return {
      isActive: true,
      activeRowIndex,
      activeRowNumber,
      repeatNumber,
      isRightSide,
      directionLabel,
      arrowSymbol
    };
  }

  const api = {
    advanceMainRow,
    incrementLinkedCounter,
    activeAlerts,
    chartState
  };

  root.KnitCraftCounterEngine = api;
  if (typeof module !== "undefined" && module.exports) {
    module.exports = api;
  }
})(typeof globalThis !== "undefined" ? globalThis : window);
