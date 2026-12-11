const WORLD_W = 1000;
const WORLD_H = 620;
const ATLAS_COLUMNS = 4;

const ENCLOSURES = [
  { id: "laguna", label: "Laguna", type: "lagoon", x: 32, y: 45, w: 420, h: 222, symbol: "≈" },
  { id: "bosque", label: "Bosque", type: "forest", x: 548, y: 45, w: 420, h: 222, symbol: "♣" },
  { id: "terrario_rocoso", label: "Terrario rocoso", type: "rock", x: 32, y: 350, w: 420, h: 222, symbol: "◇" },
  { id: "pradera", label: "Pradera", type: "meadow", x: 548, y: 350, w: 420, h: 222, symbol: "✿" },
];

const PALETTES = {
  lagoon: { ground: "#8a9b63", light: "#aebe78", dark: "#566b4a", fence: "#806846", trim: "#e1ce8b" },
  forest: { ground: "#658052", light: "#88a160", dark: "#344f3b", fence: "#785f43", trim: "#c7d184" },
  rock: { ground: "#92927e", light: "#b6ad91", dark: "#5c6258", fence: "#77634b", trim: "#e1d7ae" },
  meadow: { ground: "#95a85d", light: "#bac875", dark: "#667c48", fence: "#886b43", trim: "#ead38b" },
};

export function gardenAt(x, y) {
  return ENCLOSURES.find((garden) => x >= garden.x && x <= garden.x + garden.w && y >= garden.y && y <= garden.y + garden.h)?.id ?? null;
}

export function drawWorld(canvas, world) {
  const context = canvas.getContext("2d", { alpha: false });
  context.imageSmoothingEnabled = false;
  context.clearRect(0, 0, WORLD_W, WORLD_H);
  drawGround(context);
  drawPath(context);
  drawLandmarks(context);

  for (const enclosure of ENCLOSURES) {
    const garden = world.gardens.find((item) => item.id === enclosure.id);
    if (!garden) continue;
    const residents = world.assignments
      .filter((assignment) => assignment.garden === garden.id)
      .map((assignment) => world.creatures.find((creature) => creature.id === assignment.creature))
      .filter(Boolean);
    drawEnclosure(context, enclosure, garden, residents, world);
  }
}

function drawGround(context) {
  context.fillStyle = "#739255";
  context.fillRect(0, 0, WORLD_W, WORLD_H);
  for (let y = 0; y < WORLD_H; y += 24) {
    for (let x = 0; x < WORLD_W; x += 24) {
      const seed = ((x * 19 + y * 37 + x * y) % 17);
      context.fillStyle = seed < 4 ? "#66874c" : seed > 13 ? "#7e9b59" : "#729153";
      context.fillRect(x + 2, y + 2, 20, 20);
      if (seed === 2 || seed === 11) {
        context.fillStyle = "#91a865";
        context.fillRect(x + 8, y + 11, 4, 3);
      }
    }
  }
}

function drawPath(context) {
  context.fillStyle = "#bdab79";
  context.fillRect(450, 0, 98, WORLD_H);
  context.fillRect(0, 286, WORLD_W, 64);
  context.fillStyle = "#d3c28c";
  context.fillRect(468, 0, 62, WORLD_H);
  context.fillRect(0, 302, WORLD_W, 32);
  context.fillStyle = "#a99669";
  for (let x = 8; x < WORLD_W; x += 42) context.fillRect(x, 296 + (x % 3) * 6, 12, 6);
  for (let y = 12; y < WORLD_H; y += 40) context.fillRect(473 + (y % 3) * 5, y, 8, 11);
  drawSign(context, 475, 272, "PASEO", "#493f2d");
}

function drawLandmarks(context) {
  drawTree(context, 484, 65, 0.78);
  drawTree(context, 516, 545, 0.78);
  drawBush(context, 483, 230);
  drawBush(context, 517, 398);
  drawFlower(context, 494, 585, "#f1d988");
  drawFlower(context, 512, 20, "#e8d18b");
}

function drawEnclosure(context, enclosure, garden, residents, world) {
  const { x, y, w, h, type } = enclosure;
  const palette = PALETTES[type];
  context.fillStyle = "#253c2d";
  context.fillRect(x - 5, y - 4, w + 10, h + 11);
  context.fillStyle = "#ddc98d";
  context.fillRect(x - 2, y - 2, w + 4, h + 5);
  context.fillStyle = palette.ground;
  context.fillRect(x, y, w, h);

  drawTerrain(context, enclosure, palette);
  drawFence(context, enclosure, palette);
  drawGardenSign(context, enclosure, garden, residents.length, palette);
  drawResidents(context, enclosure, residents, world, palette);

  if (world.selectedGarden === enclosure.id) {
    context.strokeStyle = "#f4d879";
    context.lineWidth = 4;
    context.strokeRect(x + 4, y + 4, w - 8, h - 8);
  }
  if (world.invalidGardens?.includes(enclosure.id)) {
    context.strokeStyle = "#e36c58";
    context.lineWidth = 4;
    context.strokeRect(x + 3, y + 3, w - 6, h - 6);
  }
  if (world.hoveredGarden === enclosure.id && world.selectedGarden !== enclosure.id) {
    context.strokeStyle = "#eff4cb";
    context.lineWidth = 3;
    context.strokeRect(x + 5, y + 5, w - 10, h - 10);
  }
}

function drawTerrain(context, enclosure, palette) {
  const { x, y, w, h, type } = enclosure;
  for (let yy = y + 35; yy < y + h - 8; yy += 22) {
    for (let xx = x + 8; xx < x + w - 8; xx += 22) {
      if ((xx * 3 + yy * 7) % 5 === 0) {
        context.fillStyle = palette.light;
        context.fillRect(xx, yy, 4, 3);
      }
    }
  }

  if (type === "lagoon") drawLagoon(context, x, y, w, h);
  if (type === "forest") drawForest(context, x, y, w, h);
  if (type === "rock") drawRockGarden(context, x, y, w, h);
  if (type === "meadow") drawMeadow(context, x, y, w, h);
}

function drawLagoon(context, x, y, w, h) {
  context.fillStyle = "#547c68";
  context.fillRect(x + 38, y + 54, w - 76, h - 91);
  context.fillStyle = "#317f8b";
  context.fillRect(x + 48, y + 61, w - 96, h - 108);
  context.fillStyle = "#429eaa";
  context.fillRect(x + 60, y + 73, w - 120, 66);
  context.fillStyle = "#68bbc0";
  for (let n = 0; n < 7; n++) {
    const waveX = x + 72 + ((n * 53) % (w - 170));
    const waveY = y + 78 + ((n * 31) % 51);
    context.fillRect(waveX, waveY, 25 + (n % 3) * 8, 3);
    context.fillRect(waveX + 8, waveY + 7, 9, 2);
  }
  drawLily(context, x + 94, y + 162);
  drawLily(context, x + 301, y + 145);
  drawReeds(context, x + 22, y + 91);
  drawReeds(context, x + w - 32, y + 165);
  drawPebbles(context, x + 70, y + 171);
}

function drawForest(context, x, y, w, h) {
  context.fillStyle = "#4d6847";
  context.fillRect(x + 18, y + 42, w - 36, h - 55);
  const trees = [[48, 68], [117, 56], [201, 73], [290, 58], [354, 92], [74, 151], [180, 163], [282, 153], [338, 145]];
  for (const [dx, dy] of trees) drawTree(context, x + dx, y + dy, 0.69);
  for (const [dx, dy] of [[101, 112], [238, 125], [323, 59], [142, 175]]) drawBush(context, x + dx, y + dy);
}

function drawRockGarden(context, x, y, w, h) {
  context.fillStyle = "#7d8071";
  context.fillRect(x + 17, y + 43, w - 34, h - 55);
  drawRock(context, x + 58, y + 78, 53, 35, "#c2b89a");
  drawRock(context, x + 282, y + 68, 73, 46, "#aaa891");
  drawRock(context, x + 92, y + 149, 74, 36, "#9e9d87");
  drawRock(context, x + 306, y + 150, 50, 33, "#c1b99d");
  drawCave(context, x + 183, y + 72);
  drawGrassTuft(context, x + 41, y + 164);
  drawGrassTuft(context, x + 367, y + 108);
}

function drawMeadow(context, x, y, w, h) {
  context.fillStyle = "#9fb269";
  context.fillRect(x + 16, y + 43, w - 32, h - 56);
  const patches = [[52, 74], [122, 137], [194, 86], [248, 160], [346, 91], [324, 171], [78, 177], [258, 61]];
  for (const [dx, dy] of patches) {
    drawFlower(context, x + dx, y + dy, ["#f1df9e", "#edd3d2", "#e8e8be"][((dx + dy) % 3)]);
  }
  drawBush(context, x + 339, y + 136);
  drawBush(context, x + 36, y + 111);
}

function drawFence(context, enclosure, palette) {
  const { x, y, w, h } = enclosure;
  const gateLeft = x + Math.floor(w / 2) - 29;
  const gateRight = gateLeft + 58;
  context.fillStyle = palette.dark;
  context.fillRect(x, y, w, 5);
  context.fillRect(x, y, 5, h);
  context.fillRect(x + w - 5, y, 5, h);
  context.fillRect(x, y + h - 5, gateLeft - x, 5);
  context.fillRect(gateRight, y + h - 5, x + w - gateRight, 5);
  context.fillStyle = palette.fence;
  context.fillRect(x + 4, y + 2, w - 8, 4);
  context.fillRect(x + 2, y + 4, 4, h - 8);
  context.fillRect(x + w - 6, y + 4, 4, h - 8);
  context.fillRect(x + 3, y + h - 7, gateLeft - x - 3, 4);
  context.fillRect(gateRight, y + h - 7, x + w - gateRight - 3, 4);
  for (let px = x + 17; px < x + w - 10; px += 33) {
    if (px > gateLeft - 5 && px < gateRight + 5) continue;
    drawFencePost(context, px, y - 1, palette.trim);
    drawFencePost(context, px, y + h - 4, palette.trim);
  }
  for (let py = y + 18; py < y + h - 10; py += 34) {
    drawFencePost(context, x - 1, py, palette.trim);
    drawFencePost(context, x + w - 4, py, palette.trim);
  }
  context.fillStyle = "#483e2d";
  context.fillRect(gateLeft, y + h - 13, 4, 11);
  context.fillRect(gateRight - 4, y + h - 13, 4, 11);
  context.fillStyle = "#f1d788";
  context.fillRect(gateLeft + 7, y + h - 10, gateRight - gateLeft - 14, 2);
}

function drawFencePost(context, x, y, color) {
  context.fillStyle = "#453d30";
  context.fillRect(x, y, 7, 11);
  context.fillStyle = color;
  context.fillRect(x + 1, y + 1, 5, 7);
  context.fillStyle = "#f1dfaa";
  context.fillRect(x + 2, y + 1, 3, 2);
}

function drawGardenSign(context, enclosure, garden, residentCount, palette) {
  const { x, y, w, symbol, label } = enclosure;
  const labelWidth = Math.min(w - 34, 235);
  context.fillStyle = "#20382bbd";
  context.fillRect(x + 13, y + 12, labelWidth, 29);
  context.fillStyle = palette.trim;
  context.fillRect(x + 13, y + 12, 3, 29);
  context.font = "bold 18px ui-monospace, monospace";
  context.textBaseline = "middle";
  context.fillStyle = "#f5e5ae";
  context.fillText(`${symbol}  ${label.toUpperCase()}`, x + 23, y + 26);
  context.fillStyle = "#20382bbd";
  context.fillRect(x + w - 94, y + 12, 80, 27);
  context.fillStyle = "#eff0d7";
  context.font = "bold 16px ui-monospace, monospace";
  context.fillText(`${residentCount} / ${garden.capacity}`, x + w - 83, y + 25);
  context.fillStyle = "#b9c791";
  for (let i = 0; i < garden.capacity; i++) {
    context.fillRect(x + w - 83 + i * 9, y + 34, 6, 2);
  }
}

function drawResidents(context, enclosure, residents, world, palette) {
  if (residents.length === 0) {
    context.fillStyle = "#263a2aa6";
    context.fillRect(enclosure.x + 36, enclosure.y + 92, enclosure.w - 72, 30);
    context.fillStyle = "#e5e8cb";
    context.font = "18px ui-monospace, monospace";
    context.textAlign = "center";
    context.textBaseline = "middle";
    context.fillText("ELIGE UNA CRIATURA", enclosure.x + enclosure.w / 2, enclosure.y + 107);
    context.textAlign = "start";
    return;
  }

  const columns = Math.min(4, residents.length);
  const spacing = 75;
  const startX = enclosure.x + enclosure.w / 2 - ((columns - 1) * spacing) / 2;
  residents.forEach((creature, index) => {
    const row = Math.floor(index / 4);
    const column = index % 4;
    const centerX = startX + column * spacing;
    const centerY = enclosure.y + 112 + row * 63;
    context.fillStyle = "#21372966";
    context.fillRect(centerX - 24, centerY + 23, 48, 7);
    if (world.spriteSheet?.complete && world.spriteSheet.naturalWidth > 0) {
      drawCreature(context, world.spriteSheet, creature, world.creatures, centerX, centerY);
    } else {
      drawFallbackSprite(context, centerX, centerY, palette);
    }
    context.fillStyle = "#1d3128dc";
    context.fillRect(centerX - 40, centerY + 25, 80, 17);
    context.fillStyle = "#f6f0d6";
    context.font = "16px ui-monospace, monospace";
    context.textAlign = "center";
    context.textBaseline = "middle";
    context.fillText(creatureLabel(creature.id), centerX, centerY + 32);
    context.textAlign = "start";
    if (world.selectedCreature === creature.id) {
      context.strokeStyle = "#f2d478";
      context.lineWidth = 2;
      context.strokeRect(centerX - 32, centerY - 28, 64, 69);
    }
  });
}

function drawCreature(context, sheet, creature, creatures, centerX, centerY) {
  const index = creatures.findIndex((item) => item.id === creature.id);
  if (index < 0) return;
  drawSprite(context, sheet, index, centerX - 29, centerY - 31, 58, 58);
}

export function drawSprite(context, sheet, index, x, y, width, height) {
  const frameWidth = sheet.naturalWidth / ATLAS_COLUMNS;
  const frameHeight = sheet.naturalHeight / 2;
  const sourceX = (index % ATLAS_COLUMNS) * frameWidth;
  const sourceY = Math.floor(index / ATLAS_COLUMNS) * frameHeight;
  context.imageSmoothingEnabled = false;
  context.drawImage(sheet, sourceX, sourceY, frameWidth, frameHeight, x, y, width, height);
}

function drawFallbackSprite(context, x, y, palette) {
  context.fillStyle = palette.light;
  context.fillRect(x - 15, y - 13, 30, 24);
  context.fillStyle = "#29392d";
  context.fillRect(x - 10, y - 4, 4, 4);
  context.fillRect(x + 6, y - 4, 4, 4);
}

function drawSign(context, x, y, text, color) {
  context.fillStyle = "#756344";
  context.fillRect(x, y, 50, 26);
  context.fillStyle = color;
  context.fillRect(x + 4, y + 4, 42, 17);
  context.fillStyle = "#f2d992";
  context.font = "bold 10px ui-monospace, monospace";
  context.textAlign = "center";
  context.textBaseline = "middle";
  context.fillText(text, x + 25, y + 12);
  context.textAlign = "start";
}

function drawTree(context, x, y, scale = 1) {
  const size = (value) => Math.round(value * scale);
  context.fillStyle = "#253e2e";
  context.fillRect(x - size(14), y + size(14), size(31), size(12));
  context.fillStyle = "#6d5438";
  context.fillRect(x - size(4), y + size(8), size(9), size(23));
  context.fillStyle = "#345638";
  context.fillRect(x - size(16), y - size(5), size(31), size(24));
  context.fillRect(x - size(10), y - size(14), size(20), size(15));
  context.fillStyle = "#477547";
  context.fillRect(x - size(12), y - size(9), size(22), size(17));
  context.fillStyle = "#81a05c";
  context.fillRect(x - size(7), y - size(7), size(7), size(5));
  context.fillRect(x + size(8), y + size(1), size(5), size(4));
}

function drawBush(context, x, y) {
  context.fillStyle = "#354f35";
  context.fillRect(x - 12, y - 4, 27, 15);
  context.fillStyle = "#62864a";
  context.fillRect(x - 8, y - 8, 20, 15);
  context.fillStyle = "#9eb66b";
  context.fillRect(x - 4, y - 6, 5, 4);
}

function drawFlower(context, x, y, color) {
  context.fillStyle = "#48633b";
  context.fillRect(x, y + 4, 2, 9);
  context.fillStyle = color;
  context.fillRect(x - 4, y, 4, 4);
  context.fillRect(x + 2, y, 4, 4);
  context.fillRect(x - 1, y - 4, 4, 4);
  context.fillRect(x - 1, y + 3, 4, 4);
  context.fillStyle = "#d09d4d";
  context.fillRect(x, y, 3, 3);
}

function drawLily(context, x, y) {
  context.fillStyle = "#32735a";
  context.fillRect(x - 9, y - 3, 17, 8);
  context.fillStyle = "#71a66c";
  context.fillRect(x - 6, y - 2, 10, 5);
  context.fillStyle = "#e6d58d";
  context.fillRect(x, y - 6, 4, 4);
}

function drawReeds(context, x, y) {
  context.fillStyle = "#496741";
  for (let i = 0; i < 4; i++) {
    context.fillRect(x + i * 5, y - (i % 2) * 6, 2, 22 + (i % 2) * 6);
    context.fillRect(x + i * 5 - 2, y - (i % 2) * 6, 5, 4);
  }
}

function drawPebbles(context, x, y) {
  for (let i = 0; i < 5; i++) {
    context.fillStyle = i % 2 ? "#d1c294" : "#8d8f75";
    context.fillRect(x + i * 14, y + (i % 2) * 5, 9, 5);
  }
}

function drawRock(context, x, y, w, h, color) {
  context.fillStyle = "#555e54";
  context.fillRect(x + 3, y + 5, w, h - 2);
  context.fillStyle = color;
  context.fillRect(x + 5, y + 2, w - 6, h - 7);
  context.fillStyle = "#d0c7a7";
  context.fillRect(x + 11, y + 4, Math.floor(w / 3), 5);
}

function drawCave(context, x, y) {
  context.fillStyle = "#62685d";
  context.fillRect(x, y + 8, 54, 39);
  context.fillRect(x + 8, y, 38, 14);
  context.fillStyle = "#252e2b";
  context.fillRect(x + 13, y + 17, 28, 30);
  context.fillStyle = "#485047";
  context.fillRect(x + 18, y + 21, 16, 23);
  context.fillStyle = "#969782";
  context.fillRect(x + 8, y + 6, 9, 5);
}

function drawGrassTuft(context, x, y) {
  context.fillStyle = "#58754a";
  context.fillRect(x, y, 3, 12);
  context.fillRect(x + 5, y - 5, 3, 17);
  context.fillRect(x + 10, y + 1, 3, 11);
  context.fillStyle = "#a6b76a";
  context.fillRect(x + 5, y - 5, 3, 4);
}

function creatureLabel(id) {
  return id.replaceAll("_", " ").replace(/^./, (character) => character.toUpperCase());
}
