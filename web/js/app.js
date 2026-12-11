import { drawSprite, drawWorld, gardenAt } from "./world.js";

const $ = (selector) => document.querySelector(selector);
const canvas = $("#world-canvas");
const spriteSheet = new Image();
spriteSheet.src = "/assets/creatures-atlas.png";

const labels = {
  agua: "Agua", bosque: "Bosque", roca: "Roca", pradera: "Pradera",
  herbivora: "Herbívora", carnivora: "Carnívora", omnivora: "Omnívora",
  hojas: "Hojas", fruta: "Fruta", insectos: "Insectos",
  diurna: "Diurna", nocturna: "Nocturna", pequena: "Pequeña",
  mediana: "Mediana", grande: "Grande", pacifica: "Pacífica",
  territorial: "Territorial", si: "Sí", no: "No",
};

const state = {
  creatures: [],
  gardens: [],
  rules: [],
  challenges: [],
  assignments: [],
  selectedCreature: null,
  selectedGarden: null,
  hoveredGarden: null,
  invalidGardens: [],
  lastValidation: null,
  mode: "free",
  busy: false,
  hasStarted: false,
};

const actions = ["#hint-button", "#all-solutions-button", "#partial-button", "#validate-button"];
const music = { context: null, master: null, timer: null, step: 0 };
const melody = [523.25, 392, 440, 523.25, 659.25, 523.25, 440, 392, 493.88, 369.99, 440, 493.88, 587.33, 493.88, 440, 369.99];
const roots = [130.81, 110, 174.61, 98];

async function startGame() {
  bindEvents();
  void startAmbientMusic();
  try {
    const data = await request("/api/state");
    state.creatures = data.creatures;
    state.gardens = data.gardens;
    state.rules = data.rules;
    state.challenges = data.challenges;
    renderRulebook();
    renderAll();
    renderWelcomeArt();
    updateWelcomeLabels();
    updateActionMessage("El mapa está listo. Elige una criatura para comenzar.");
    if (state.challenges[0]) {
      $("#challenge-title").textContent = humanize(state.challenges[0].id);
      $("#challenge-description").textContent = state.challenges[0].description;
    }
  } catch (error) {
    updateActionMessage("Musgo no pudo conectar con el jardín. Comprueba que el servidor esté iniciado.");
    showToast("error", `No pude cargar el ecosistema: ${error.message}`);
  }
}

function renderRulebook() {
  const list = $("#rule-list");
  list.replaceChildren();
  state.rules.forEach((rule) => {
    const item = document.createElement("li");
    item.textContent = rule.description;
    list.append(item);
  });
}

function bindEvents() {
  $("#clear-selection").addEventListener("click", () => {
    state.selectedCreature = null;
    renderAll();
    updateActionMessage("Selección retirada. Pulsa un bioma para explorarlo.");
  });

  document.querySelectorAll(".mode-button").forEach((button) => {
    button.addEventListener("click", () => setMode(button.dataset.mode));
  });

  $("#partial-button").addEventListener("click", () => withBusy(() => validateDistribution("parcial")));
  $("#validate-button").addEventListener("click", () => withBusy(validatePrimaryMode));
  $("#hint-button").addEventListener("click", () => withBusy(loadHint));
  $("#all-solutions-button").addEventListener("click", () => withBusy(showAllSolutions));
  $("#help-button").addEventListener("click", () => $("#help-dialog").showModal());
  $("#welcome-help").addEventListener("click", () => $("#help-dialog").showModal());
  $("#welcome-free").addEventListener("click", () => launchGame("free"));
  $("#welcome-challenge").addEventListener("click", () => launchGame("challenge"));
  $("#welcome-resume").addEventListener("click", continueGame);
  $("#menu-button").addEventListener("click", showWelcome);
  window.addEventListener("pointerdown", resumeAmbientMusic, { passive: true });
  window.addEventListener("keydown", resumeAmbientMusic);

  canvas.addEventListener("click", (event) => {
    const garden = gardenAt(canvasPoint(event).x, canvasPoint(event).y);
    if (!garden || state.busy) return;
    state.selectedGarden = garden;
    renderGardenFocus();
    renderWorld();
    if (state.selectedCreature) withBusy(() => assignSelectedCreature(garden));
    else updateActionMessage(`Explorando ${humanize(garden)}. Elige una criatura para asignarla.`);
  });

  canvas.addEventListener("pointermove", (event) => {
    const point = canvasPoint(event);
    const nextGarden = gardenAt(point.x, point.y);
    if (nextGarden !== state.hoveredGarden) {
      state.hoveredGarden = nextGarden;
      renderWorld();
    }
  });

  canvas.addEventListener("pointerleave", () => {
    state.hoveredGarden = null;
    renderWorld();
  });

  window.addEventListener("resize", renderWorld);
}

function launchGame(mode) {
  state.hasStarted = true;
  setMode(mode);
  continueGame();
  updateWelcomeLabels();
  updateActionMessage(mode === "challenge"
    ? "Primera Visita: ayuda a la garza a encontrar su hogar y completa el ecosistema."
    : "Jardín libre: elige una criatura y encuentra un bioma adecuado.");
}

function continueGame() {
  state.hasStarted = true;
  $("#welcome-screen").hidden = true;
  $("#game-view").hidden = false;
  updateWelcomeLabels();
  window.scrollTo({ top: 0, behavior: "smooth" });
  renderWorld();
}

function showWelcome() {
  $("#welcome-screen").hidden = false;
  $("#game-view").hidden = true;
  updateWelcomeLabels();
  window.scrollTo({ top: 0, behavior: "smooth" });
}

function updateWelcomeLabels() {
  $("#welcome-resume").hidden = !state.hasStarted;
  $("#welcome-free").textContent = state.hasStarted ? "Continuar en jardín libre" : "Explorar jardín libre";
  $("#welcome-challenge").textContent = state.hasStarted ? "Continuar en desafío" : "Jugar «Primera Visita»";
}

function renderWelcomeArt() {
  const art = $("#welcome-creature");
  const context = art.getContext("2d");
  context.imageSmoothingEnabled = false;
  context.clearRect(0, 0, art.width, art.height);
  if (spriteSheet.complete && spriteSheet.naturalWidth) drawSprite(context, spriteSheet, 2, 45, 15, 230, 220);
}

async function startAmbientMusic() {
  const AudioContext = window.AudioContext || window.webkitAudioContext;
  if (!AudioContext || music.timer) return;
  try {
    music.context ??= new AudioContext();
    if (!music.master) {
      music.master = music.context.createGain();
      music.master.gain.value = 0.0001;
      music.master.connect(music.context.destination);
    }
    await music.context.resume();
  } catch {
    return;
  }
  if (music.context.state !== "running" || music.timer) return;
  music.master.gain.cancelScheduledValues(music.context.currentTime);
  music.master.gain.setTargetAtTime(0.24, music.context.currentTime, 0.45);
  playMusicNote();
  music.timer = window.setInterval(playMusicNote, 850);
}

function resumeAmbientMusic() {
  if (music.context?.state !== "running") void startAmbientMusic();
}

function playMusicNote() {
  const context = music.context;
  const now = context.currentTime;
  const note = melody[music.step % melody.length];
  playTone(note, 0.055, 1.15, now, "sine");
  if (music.step % 4 === 0) {
    const root = roots[Math.floor(music.step / 4) % roots.length];
    playTone(root, 0.035, 3.2, now, "triangle");
    playTone(root * 1.5, 0.014, 2.7, now, "sine");
  }
  music.step += 1;
}

function playTone(frequency, volume, duration, startAt, waveform) {
  const oscillator = music.context.createOscillator();
  const envelope = music.context.createGain();
  oscillator.type = waveform;
  oscillator.frequency.value = frequency;
  envelope.gain.setValueAtTime(0.0001, startAt);
  envelope.gain.exponentialRampToValueAtTime(volume, startAt + 0.08);
  envelope.gain.exponentialRampToValueAtTime(0.0001, startAt + duration);
  oscillator.connect(envelope);
  envelope.connect(music.master);
  oscillator.start(startAt);
  oscillator.stop(startAt + duration + 0.03);
}

function canvasPoint(event) {
  const bounds = canvas.getBoundingClientRect();
  return {
    x: (event.clientX - bounds.left) * (canvas.width / bounds.width),
    y: (event.clientY - bounds.top) * (canvas.height / bounds.height),
  };
}

function setMode(mode) {
  state.mode = mode;
  document.querySelectorAll(".mode-button").forEach((button) => {
    button.classList.toggle("is-active", button.dataset.mode === mode);
  });
  $("#challenge-card").hidden = mode !== "challenge";
  $("#validate-button").innerHTML = mode === "challenge"
    ? "<span>✦</span> Validar desafío"
    : "<span>✓</span> Validar jardín";
  updateActionMessage(mode === "challenge"
    ? "Completa el encargo: cada criatura necesita un hogar válido."
    : "Jardín libre: puedes validar propuestas parciales o completas.");
}

async function validatePrimaryMode() {
  if (state.mode === "challenge") {
    const challenge = state.challenges[0];
    if (!challenge) throw new Error("No hay desafíos disponibles.");
    const result = await request("/api/challenge", {
      method: "POST",
      body: JSON.stringify({ challenge: challenge.id, assignments: state.assignments }),
    });
    applyValidation(result);
    if (result.valid) {
      showToast("success", "¡Desafío superado! La reserva está en equilibrio.");
      updateActionMessage("Encargo completado. ¡Eres guardián de la reserva!");
    } else {
      showToast("warning", `${result.errors.length} pista${result.errors.length === 1 ? "" : "s"} para completar el desafío.`);
      updateActionMessage("He encontrado condiciones que todavía debes resolver.");
    }
    return;
  }
  await validateDistribution("completa");
}

async function validateDistribution(mode) {
  const result = await request("/api/validate/distribution", {
    method: "POST",
    body: JSON.stringify({ mode, assignments: state.assignments }),
  });
  applyValidation(result);
  if (result.valid) {
    showToast("success", mode === "parcial"
      ? "Las ubicaciones actuales son compatibles."
      : "Distribución completa y válida. ¡El ecosistema prospera!");
    updateActionMessage(mode === "parcial" ? "La propuesta parcial no presenta conflictos." : "¡Tu distribución completa es válida!");
  } else {
    showToast("warning", `Musgo encontró ${result.errors.length} aspecto${result.errors.length === 1 ? "" : "s"} para revisar.`);
    updateActionMessage("Revisa mis pistas y ajusta el mapa.");
  }
}

async function assignSelectedCreature(gardenId) {
  const creature = state.creatures.find((item) => item.id === state.selectedCreature);
  if (!creature) return;

  await request("/api/validate/location", {
    method: "POST",
    body: JSON.stringify({ creature: creature.id, garden: gardenId }),
  });

  const existing = state.assignments.find((assignment) => assignment.creature === creature.id);
  if (existing) existing.garden = gardenId;
  else state.assignments.push({ creature: creature.id, garden: gardenId });

  renderAll();
  updateActionMessage(`${humanize(creature.id)} llegó a ${humanize(gardenId)}. Consultando el estado del ecosistema…`);
  await validateDistribution("parcial");
}

async function loadHint() {
  const response = await request("/api/solution");
  if (!response.found) {
    showToast("error", "El solucionador no encontró una distribución válida.");
    return;
  }
  state.assignments = response.distribution;
  state.lastValidation = null;
  state.invalidGardens = [];
  renderAll();
  await validateDistribution("completa");
  updateActionMessage("He marcado una ruta posible. Puedes modificarla en el mapa.");
}

async function showAllSolutions() {
  const response = await request("/api/solutions");
  const list = $("#solutions-list");
  list.replaceChildren();
  $("#solutions-summary").textContent = `Musgo encontró ${response.count} distribución${response.count === 1 ? "" : "es"} sin duplicados.`;

  response.solutions.forEach((distribution, index) => {
    const entry = document.createElement("article");
    entry.className = "solution-entry";
    const title = document.createElement("h3");
    title.textContent = `Ruta ${String(index + 1).padStart(2, "0")}`;
    entry.append(title);
    distribution.forEach((assignment) => {
      const line = document.createElement("p");
      line.textContent = `${humanize(assignment.creature)} → ${humanize(assignment.garden)}`;
      entry.append(line);
    });
    const load = document.createElement("button");
    load.className = "action-button secondary";
    load.type = "button";
    load.textContent = "Ver esta ruta en el mapa";
    load.addEventListener("click", async () => {
      state.assignments = distribution.map((assignment) => ({ ...assignment }));
      state.lastValidation = null;
      state.invalidGardens = [];
      $("#solutions-dialog").close();
      renderAll();
      await withBusy(() => validateDistribution("completa"));
    });
    entry.append(load);
    list.append(entry);
  });
  $("#solutions-dialog").showModal();
}

function applyValidation(result) {
  state.lastValidation = result;
  state.invalidGardens = [...new Set((result.errors ?? []).map((error) => error.garden).filter(Boolean))];
  renderWorld();
  renderValidationLog();
}

function renderValidationLog() {
  const section = $("#validation-log");
  const title = $("#validation-title");
  const list = $("#validation-errors");
  list.replaceChildren();
  if (!state.lastValidation) {
    section.hidden = true;
    return;
  }
  section.hidden = false;
  if (state.lastValidation.valid) {
    title.textContent = "Sin conflictos detectados";
    title.className = "validation-good";
    return;
  }
  title.textContent = `${state.lastValidation.errors.length} pista${state.lastValidation.errors.length === 1 ? "" : "s"} para revisar`;
  title.className = "validation-bad";
  for (const error of state.lastValidation.errors) {
    const item = document.createElement("li");
    item.textContent = error.message;
    list.append(item);
  }
}

function renderAll() {
  renderCreatureList();
  renderInspector();
  renderGardenFocus();
  renderWorld();
  renderStatus();
  renderValidationLog();
}

function renderCreatureList() {
  const list = $("#creature-list");
  list.replaceChildren();
  state.creatures.forEach((creature, index) => {
    const button = document.createElement("button");
    button.type = "button";
    button.className = "creature-card";
    button.setAttribute("role", "option");
    button.setAttribute("aria-selected", String(state.selectedCreature === creature.id));
    button.classList.toggle("is-selected", state.selectedCreature === creature.id);
    button.classList.toggle("is-assigned", state.assignments.some((assignment) => assignment.creature === creature.id));
    button.addEventListener("click", () => {
      state.selectedCreature = creature.id;
      renderAll();
      updateActionMessage(`${humanize(creature.id)} está lista para explorar un nuevo bioma.`);
    });

    const portrait = document.createElement("canvas");
    portrait.className = "creature-portrait";
    portrait.width = 64;
    portrait.height = 64;
    const context = portrait.getContext("2d");
    context.imageSmoothingEnabled = false;
    if (spriteSheet.complete && spriteSheet.naturalWidth) drawSprite(context, spriteSheet, index, 2, 2, 60, 60);

    const meta = document.createElement("span");
    meta.className = "creature-meta";
    const name = document.createElement("span");
    name.className = "creature-name";
    name.textContent = humanize(creature.id);
    const subtitle = document.createElement("span");
    subtitle.className = "creature-subtitle";
    subtitle.textContent = `${label(creature.habitat)} · ${label(creature.activity)} · ${label(creature.temperament)}`;
    meta.append(name, subtitle);
    button.append(portrait, meta);
    list.append(button);
  });
  $("#creature-count").textContent = String(state.creatures.length).padStart(2, "0");
}

function renderInspector() {
  const content = $("#inspector-content");
  const creature = state.creatures.find((item) => item.id === state.selectedCreature);
  $(".page-count").innerHTML = `${String(Math.max(1, state.creatures.findIndex((item) => item.id === state.selectedCreature) + 1)).padStart(2, "0")} <i>/</i> ${String(state.creatures.length).padStart(2, "0")}`;
  content.replaceChildren();

  if (!creature) {
    const empty = document.createElement("div");
    empty.className = "empty-inspector";
    empty.innerHTML = '<div class="empty-icon">✧</div><h2>Elige una criatura</h2><p>Sus rasgos, necesidades y hogar aparecerán aquí.</p>';
    content.append(empty);
    return;
  }

  const index = state.creatures.findIndex((item) => item.id === creature.id);
  const art = document.createElement("canvas");
  art.className = "inspector-creature-art";
  art.width = 160;
  art.height = 130;
  const context = art.getContext("2d");
  context.imageSmoothingEnabled = false;
  if (spriteSheet.complete && spriteSheet.naturalWidth) drawSprite(context, spriteSheet, index, 14, 2, 132, 124);

  const title = document.createElement("h2");
  title.className = "inspector-title";
  title.id = "inspector-title";
  title.textContent = humanize(creature.id);
  const subtitle = document.createElement("p");
  subtitle.className = "inspector-subtitle";
  subtitle.textContent = `${label(creature.diet)} · ${label(creature.activity)}`;

  const traits = document.createElement("div");
  traits.className = "trait-grid";
  traits.append(
    trait("Hábitat", label(creature.habitat)),
    trait("Alimento", label(creature.food)),
    trait("Tamaño", label(creature.size)),
    trait("Temperamento", label(creature.temperament)),
  );

  const assignment = state.assignments.find((item) => item.creature === creature.id);
  const home = document.createElement("div");
  home.className = "home-badge";
  home.textContent = assignment ? `⌂ Hogar actual: ${humanize(assignment.garden)}` : "⌂ Esta criatura aún no tiene hogar";
  content.append(art, title, subtitle, traits, home);
}

function trait(title, value) {
  const wrapper = document.createElement("div");
  wrapper.className = "trait";
  const labelElement = document.createElement("small");
  labelElement.textContent = title;
  const valueElement = document.createElement("strong");
  valueElement.textContent = value;
  wrapper.append(labelElement, valueElement);
  return wrapper;
}

function renderGardenFocus() {
  const host = $("#garden-focus");
  const garden = state.gardens.find((item) => item.id === state.selectedGarden);
  host.replaceChildren();
  const eyebrow = document.createElement("p");
  eyebrow.className = "eyebrow";
  eyebrow.textContent = "BIOMA SELECCIONADO";
  host.append(eyebrow);
  if (!garden) {
    const hint = document.createElement("p");
    hint.className = "muted-copy";
    hint.textContent = "Pulsa un recinto del mapa para conocer sus condiciones.";
    host.append(hint);
    return;
  }
  const title = document.createElement("h3");
  title.textContent = humanize(garden.id);
  const residents = state.assignments.filter((assignment) => assignment.garden === garden.id).length;
  const copy = document.createElement("p");
  copy.className = "muted-copy";
  copy.textContent = `${residents} criatura${residents === 1 ? "" : "s"} · ${garden.capacity} unidades de capacidad`;
  const stats = document.createElement("div");
  stats.className = "garden-stats";
  [
    `Hábitat: ${garden.habitats.map(label).join(", ")}`,
    `Alimentos: ${garden.foods.map(label).join(", ")}`,
    `Luz: ${label(garden.lighting)}`,
    `Refugio: ${label(garden.shelter)}`,
  ].forEach((text) => {
    const chip = document.createElement("span");
    chip.className = "garden-stat";
    chip.textContent = text;
    stats.append(chip);
  });
  host.append(title, copy, stats);
}

function renderWorld() {
  if (!state.gardens.length) return;
  drawWorld(canvas, {
    gardens: state.gardens,
    creatures: state.creatures,
    assignments: state.assignments,
    selectedCreature: state.selectedCreature,
    selectedGarden: state.selectedGarden,
    hoveredGarden: state.hoveredGarden,
    invalidGardens: state.invalidGardens,
    spriteSheet,
  });
}

function renderStatus() {
  $("#population-status").textContent = `${state.assignments.length} / ${state.creatures.length} criaturas ubicadas`;
}

function updateActionMessage(message) {
  $("#action-message").textContent = message;
}

function label(value) {
  return labels[value] ?? humanize(value);
}

function humanize(value) {
  return String(value ?? "").replaceAll("_", " ").replace(/\b\p{L}/gu, (letter) => letter.toLocaleUpperCase("es"));
}

async function request(path, options = {}) {
  const response = await fetch(path, {
    ...options,
    headers: { "Content-Type": "application/json", ...(options.headers ?? {}) },
  });
  const data = await response.json();
  if (!response.ok) throw new Error(data.error ?? `Error HTTP ${response.status}`);
  return data;
}

async function withBusy(operation) {
  if (state.busy) return;
  state.busy = true;
  actions.forEach((selector) => { $(selector).disabled = true; });
  try {
    await operation();
  } catch (error) {
    showToast("error", error.message || "No se pudo completar la acción.");
  } finally {
    state.busy = false;
    actions.forEach((selector) => { $(selector).disabled = false; });
  }
}

function showToast(kind, message) {
  const toast = document.createElement("div");
  toast.className = `toast ${kind === "error" ? "error" : kind === "warning" ? "warning" : ""}`;
  toast.textContent = message;
  $("#toast-region").append(toast);
  window.setTimeout(() => toast.remove(), 4600);
}

spriteSheet.addEventListener("load", () => {
  renderCreatureList();
  renderInspector();
  renderWorld();
  renderWelcomeArt();
});

startGame();
