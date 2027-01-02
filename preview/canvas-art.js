(function (root) {
  "use strict";

  function drawAllCanvases() {
    document.querySelectorAll("canvas[data-stitch]").forEach((canvas) => {
      const style = canvas.getAttribute("data-stitch");
      const hex = "#" + (canvas.getAttribute("data-hex") || "B85D43").replace("#", "");
      drawStitch(canvas, style, hex);
    });
  }

  function drawStitch(canvas, style, accent) {
    const dpr = window.devicePixelRatio || 1;
    const rect = canvas.getBoundingClientRect();
    const w = Math.max(60, rect.width || canvas.width || 120);
    const h = Math.max(50, rect.height || canvas.height || 80);
    canvas.width = Math.round(w * dpr);
    canvas.height = Math.round(h * dpr);
    const ctx = canvas.getContext("2d");
    ctx.scale(dpr, dpr);

    // Subtle tinted backing
    ctx.fillStyle = hexToRgba(accent, 0.14);
    ctx.fillRect(0, 0, w, h);

    ctx.strokeStyle = accent;
    ctx.fillStyle = accent;
    ctx.lineCap = "round";
    ctx.lineJoin = "round";

    switch (style) {
      case "garter": {
        ctx.lineWidth = 2.2;
        for (let y = 12; y < h - 4; y += 13) {
          for (let x = 6; x < w - 4; x += 14) {
            ctx.beginPath();
            ctx.arc(x + 5, y, 5, Math.PI * 0.15, Math.PI * 0.85, false);
            ctx.stroke();
          }
        }
        break;
      }
      case "stockinette": {
        ctx.lineWidth = 2.0;
        for (let y = 10; y < h - 4; y += 14) {
          for (let x = 8; x < w - 4; x += 13) {
            ctx.beginPath();
            ctx.moveTo(x - 4, y - 4);
            ctx.lineTo(x, y + 5);
            ctx.lineTo(x + 4, y - 4);
            ctx.stroke();
          }
        }
        break;
      }
      case "ribbing": {
        for (let x = 8; x < w - 4; x += 18) {
          ctx.fillStyle = hexToRgba(accent, 0.72);
          ctx.fillRect(x, 6, 8, h - 12);
          ctx.fillStyle = hexToRgba(accent, 0.25);
          ctx.fillRect(x + 10, 6, 6, h - 12);
        }
        break;
      }
      case "seed": {
        let rowIdx = 0;
        for (let y = 10; y < h - 4; y += 13) {
          let colIdx = 0;
          for (let x = 9; x < w - 4; x += 13) {
            if ((rowIdx + colIdx) % 2 === 0) {
              ctx.beginPath();
              ctx.arc(x, y, 3.2, 0, Math.PI * 2);
              ctx.fill();
            } else {
              ctx.lineWidth = 1.6;
              ctx.beginPath();
              ctx.moveTo(x - 3, y - 3);
              ctx.lineTo(x, y + 3);
              ctx.lineTo(x + 3, y - 3);
              ctx.stroke();
            }
            colIdx++;
          }
          rowIdx++;
        }
        break;
      }
      case "basketweave": {
        const bw = 20, bh = 16;
        for (let ry = 0; ry * bh < h; ry++) {
          for (let cx = 0; cx * bw < w; cx++) {
            ctx.fillStyle = hexToRgba(accent, (ry + cx) % 2 === 0 ? 0.55 : 0.20);
            ctx.fillRect(cx * bw + 2, ry * bh + 2, bw - 4, bh - 4);
          }
        }
        break;
      }
      case "cable": {
        ctx.lineWidth = 4;
        const step = 30;
        for (let cx = w / 2 - step; cx <= w / 2 + step; cx += step) {
          if (cx < 8 || cx > w - 8) continue;
          ctx.beginPath();
          for (let y = 4; y < h - 4; y += 4) {
            const x = cx + Math.sin(y / 9) * 6;
            if (y === 4) ctx.moveTo(x, y); else ctx.lineTo(x, y);
          }
          ctx.stroke();
          ctx.beginPath();
          for (let y = 4; y < h - 4; y += 4) {
            const x = cx - Math.sin(y / 9) * 6;
            if (y === 4) ctx.moveTo(x, y); else ctx.lineTo(x, y);
          }
          ctx.strokeStyle = hexToRgba(accent, 0.55);
          ctx.stroke();
          ctx.strokeStyle = accent;
        }
        break;
      }
      case "yarnLabel": {
        ctx.fillStyle = hexToRgba(accent, 0.3);
        ctx.fillRect(w * 0.2, h * 0.22, w * 0.6, h * 0.56);
        ctx.fillStyle = accent;
        ctx.fillRect(w * 0.28, h * 0.34, w * 0.44, 6);
        ctx.fillRect(w * 0.28, h * 0.48, w * 0.32, 5);
        ctx.fillRect(w * 0.28, h * 0.62, w * 0.38, 5);
        break;
      }
      case "castOn": {
        ctx.lineWidth = 2.4;
        ctx.beginPath();
        ctx.moveTo(10, h * 0.66);
        ctx.lineTo(w - 10, h * 0.66);
        ctx.stroke();
        for (let x = 16; x < w - 12; x += 14) {
          ctx.beginPath();
          ctx.ellipse(x, h * 0.48, 4.5, 14, 0, 0, Math.PI * 2);
          ctx.stroke();
        }
        break;
      }
      case "bindOff": {
        ctx.lineWidth = 2.6;
        for (let x = 10; x < w - 12; x += 16) {
          ctx.beginPath();
          ctx.arc(x + 7, h * 0.5, 7, Math.PI, 0, false);
          ctx.stroke();
        }
        break;
      }
      default: {
        ctx.lineWidth = 2.2;
        ctx.beginPath();
        ctx.arc(w / 2, h / 2, Math.min(w, h) * 0.32, 0, Math.PI * 2);
        ctx.stroke();
        ctx.beginPath();
        ctx.arc(w / 2, h / 2, Math.min(w, h) * 0.16, 0, Math.PI * 2);
        ctx.stroke();
      }
    }
  }

  function hexToRgba(hex, alpha) {
    const clean = String(hex).replace("#", "");
    const n = parseInt(clean.length === 6 ? clean : "B85D43", 16);
    const r = (n >> 16) & 255;
    const g = (n >> 8) & 255;
    const b = n & 255;
    return `rgba(${r},${g},${b},${alpha})`;
  }

  root.KnitCraftCanvasArt = { drawAllCanvases, drawStitch };
})(typeof globalThis !== "undefined" ? globalThis : window);
