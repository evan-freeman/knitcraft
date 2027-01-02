(function (root) {
  "use strict";

  const YARDS_TO_METERS = 0.9144;

  const YARN_WEIGHTS = [
    { id: 0, name: "Lace", label: "0 • Lace", needleUS: "US 000–1", needleMM: "1.5–2.25 mm", gauge: "33–40 sts", uses: "Airy shawls, doilies, held-double mohair halos", defaultYds: 800, mult: 1.85 },
    { id: 1, name: "Fingering", label: "1 • Fingering", needleUS: "US 1–3", needleMM: "2.25–3.25 mm", gauge: "27–32 sts", uses: "Socks, lightweight shawls, fine garments", defaultYds: 420, mult: 1.55 },
    { id: 2, name: "Sport", label: "2 • Sport", needleUS: "US 3–5", needleMM: "3.25–3.75 mm", gauge: "23–26 sts", uses: "Baby clothes, summer tops, colorwork mittens", defaultYds: 310, mult: 1.32 },
    { id: 3, name: "DK", label: "3 • DK", needleUS: "US 5–7", needleMM: "3.75–4.5 mm", gauge: "21–24 sts", uses: "Versatile sweaters, hats, scarves, cardigans", defaultYds: 245, mult: 1.16 },
    { id: 4, name: "Worsted", label: "4 • Worsted", needleUS: "US 7–9", needleMM: "4.5–5.5 mm", gauge: "16–20 sts", uses: "Everyday sweaters, blankets, scarves, beanies", defaultYds: 200, mult: 1.00 },
    { id: 5, name: "Bulky", label: "5 • Bulky", needleUS: "US 9–11", needleMM: "5.5–8.0 mm", gauge: "12–15 sts", uses: "Cozy winter scarves, cables, sofa throws", defaultYds: 130, mult: 0.78 },
    { id: 6, name: "Super Bulky", label: "6 • Super Bulky", needleUS: "US 11–17", needleMM: "8.0–12.75 mm", gauge: "7–11 sts", uses: "Weekend hats, sculptural cowls, slippers", defaultYds: 85, mult: 0.56 },
    { id: 7, name: "Jumbo", label: "7 • Jumbo", needleUS: "US 17+", needleMM: "12.75+ mm", gauge: "6 sts or fewer", uses: "Arm-knit throws, baskets, floor poufs", defaultYds: 45, mult: 0.40 }
  ];

  const PROJECT_TYPE_ESTIMATES = [
    { id: "scarf", name: "Scarf", baseYds: 400 },
    { id: "beanie", name: "Beanie / Hat", baseYds: 180 },
    { id: "mittens", name: "Mittens (Pair)", baseYds: 220 },
    { id: "socks", name: "Socks (Pair)", baseYds: 320 },
    { id: "shawl", name: "Triangle Shawl", baseYds: 650 },
    { id: "babyBlanket", name: "Baby Blanket", baseYds: 1050 },
    { id: "adultSweater", name: "Adult Sweater", baseYds: 1250 },
    { id: "throwBlanket", name: "Throw Blanket", baseYds: 1900 }
  ];

  const GARMENT_SIZES = [
    { id: "small", name: "Small", mult: 0.85 },
    { id: "medium", name: "Medium", mult: 1.00 },
    { id: "large", name: "Large", mult: 1.18 },
    { id: "extraLarge", name: "XL", mult: 1.35 }
  ];

  const DEFAULT_NEEDLE_TABLE = [
    { id: "us-0", us: "US 0", mm: 2.0, uk: "UK 14" },
    { id: "us-1", us: "US 1", mm: 2.25, uk: "UK 13" },
    { id: "us-1.5", us: "US 1.5", mm: 2.5, uk: "UK 12" },
    { id: "us-2", us: "US 2", mm: 2.75, uk: "UK 12–11" },
    { id: "us-2.5", us: "US 2.5", mm: 3.0, uk: "UK 11" },
    { id: "us-3", us: "US 3", mm: 3.25, uk: "UK 10" },
    { id: "us-4", us: "US 4", mm: 3.5, uk: "UK 9–10" },
    { id: "us-5", us: "US 5", mm: 3.75, uk: "UK 9" },
    { id: "us-6", us: "US 6", mm: 4.0, uk: "UK 8" },
    { id: "us-7", us: "US 7", mm: 4.5, uk: "UK 7" },
    { id: "us-8", us: "US 8", mm: 5.0, uk: "UK 6" },
    { id: "us-9", us: "US 9", mm: 5.5, uk: "UK 5" },
    { id: "us-10", us: "US 10", mm: 6.0, uk: "UK 4" },
    { id: "us-10.5", us: "US 10.5", mm: 6.5, uk: "UK 3" },
    { id: "us-11", us: "US 11", mm: 8.0, uk: "UK 0" },
    { id: "us-13", us: "US 13", mm: 9.0, uk: "UK 00" },
    { id: "us-15", us: "US 15", mm: 10.0, uk: "UK 000" },
    { id: "us-17", us: "US 17", mm: 12.75, uk: "—" },
    { id: "us-19", us: "US 19", mm: 15.0, uk: "—" }
  ];

  function getWeight(weightId) {
    return YARN_WEIGHTS.find(w => w.id === Number(weightId)) || YARN_WEIGHTS[4];
  }

  function calculateGauge(input) {
    const sw = Number(input.swatchSize);
    const st = Number(input.stitchesPerSwatch);
    const rw = Number(input.rowsPerSwatch);
    const w = Number(input.targetWidth);
    const l = Number(input.targetLength);
    const m = Math.max(1, Number(input.stitchMultiple) || 1);

    if (
      !(sw > 0) || !Number.isFinite(sw) ||
      st < 0 || !Number.isFinite(st) ||
      rw < 0 || !Number.isFinite(rw) ||
      w < 0 || !Number.isFinite(w) ||
      l < 0 || !Number.isFinite(l)
    ) {
      return { stitchesPerUnit: 0, rowsPerUnit: 0, exactStitches: 0, recommendedCastOn: 0, recommendedRows: 0 };
    }

    const stitchesPerUnit = st / sw;
    const rowsPerUnit = rw / sw;
    const exactStitches = stitchesPerUnit * w;
    const recommendedCastOn = exactStitches <= 0 ? 0 : Math.max(m, Math.round(exactStitches / m) * m);
    const recommendedRows = rowsPerUnit > 0 && l > 0 ? Math.max(1, Math.round(rowsPerUnit * l)) : 0;

    return { stitchesPerUnit, rowsPerUnit, exactStitches, recommendedCastOn, recommendedRows };
  }

  function estimateYardage(input) {
    const pt = PROJECT_TYPE_ESTIMATES.find(p => p.id === input.projectType) || PROJECT_TYPE_ESTIMATES[1];
    const wt = getWeight(input.weight);
    const sz = GARMENT_SIZES.find(s => s.id === input.size) || GARMENT_SIZES[1];
    const includeBuffer = Boolean(input.includeTenPercentBuffer);
    const baseYards = pt.baseYds * wt.mult * sz.mult;
    const adjusted = includeBuffer ? baseYards * 1.10 : baseYards;
    const estimatedYards = Math.max(1, Math.round(adjusted));
    const estimatedMeters = Math.max(1, Math.round(estimatedYards * YARDS_TO_METERS));
    const safeYards = Math.max(1, Number(input.yardsPerSkein) || wt.defaultYds);
    const skeinsNeeded = Math.max(1, Math.ceil(estimatedYards / safeYards));

    return { estimatedYards, estimatedMeters, skeinsNeeded, includesBuffer: includeBuffer };
  }

  function calculateSubstitution(input) {
    const origSkeins = Number(input.originalSkeins);
    const origYds = Number(input.originalYardsPerSkein);
    const subYds = Number(input.substituteYardsPerSkein);
    if (!(origSkeins > 0) || !(origYds > 0) || !(subYds > 0)) {
      return { totalYardsNeeded: 0, substituteSkeinsNeeded: 0, leftoverYards: 0, weightMismatchWarning: null };
    }
    const totalYardsNeeded = Math.ceil(origSkeins * origYds);
    const substituteSkeinsNeeded = Math.ceil(totalYardsNeeded / subYds);
    const leftoverYards = Math.max(0, substituteSkeinsNeeded * subYds - totalYardsNeeded);
    const origW = getWeight(input.originalWeight);
    const subW = getWeight(input.substituteWeight);
    const diff = Math.abs(origW.id - subW.id);
    let weightMismatchWarning = null;
    if (diff === 1) {
      weightMismatchWarning = `Weight differs by 1 category (${origW.name} vs ${subW.name}). Knit a swatch to confirm gauge and drape.`;
    } else if (diff >= 2) {
      weightMismatchWarning = `Large weight mismatch (${origW.name} vs ${subW.name}). Stitch counts, drape, and needle size will change significantly.`;
    }
    return { totalYardsNeeded, substituteSkeinsNeeded, leftoverYards, weightMismatchWarning };
  }

  function closestNeedle(mm, table) {
    const rows = Array.isArray(table) && table.length ? table : DEFAULT_NEEDLE_TABLE;
    return rows.reduce((best, cur) => (Math.abs(cur.mm - mm) < Math.abs(best.mm - mm) ? cur : best), rows[0]);
  }

  function formatMM(mm) {
    if (mm % 1 === 0) return `${mm} mm`;
    if ((mm * 10) % 1 === 0) return `${mm.toFixed(1)} mm`;
    return `${mm.toFixed(2)} mm`;
  }

  const api = {
    YARN_WEIGHTS,
    PROJECT_TYPE_ESTIMATES,
    GARMENT_SIZES,
    DEFAULT_NEEDLE_TABLE,
    getWeight,
    calculateGauge,
    estimateYardage,
    calculateSubstitution,
    closestNeedle,
    formatMM
  };

  root.KnitCraftCalculators = api;
  if (typeof module !== "undefined" && module.exports) {
    module.exports = api;
  }
})(typeof globalThis !== "undefined" ? globalThis : window);
