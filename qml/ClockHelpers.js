.pragma library

var FACES = [
    { id: "editorial", name: "Editorial", subtitle: "Bold stacked or inline typography", source: "EditorialFace.qml", category: "modern" },
    { id: "poster", name: "Giant Poster", subtitle: "Edge-to-edge numerals with date rail", source: "PosterTypeFace.qml", category: "modern" },
    { id: "flip", name: "Retro Flip", subtitle: "Animated split-flap desk cards", source: "FlipClockFace.qml", category: "retro" },
    { id: "nixie", name: "Nixie Tube", subtitle: "Warm cathode glass tubes and filaments", source: "NixieTubeFace.qml", category: "retro" },
    { id: "casio", name: "Classic LCD", subtitle: "Retro digital module with ghost segments", source: "RetroLcdFace.qml", category: "retro" },
    { id: "segment", name: "7-Segment", subtitle: "Classic retro LED and VFD digits", source: "SegmentLedFace.qml", category: "retro" },
    { id: "neon", name: "Neon Tube", subtitle: "Luminous vacuum-tube glow", source: "NeonGlowFace.qml", category: "retro" },
    { id: "terminal", name: "CRT Terminal", subtitle: "Phosphor monospace with live telemetry", source: "TerminalCrtFace.qml", category: "retro" },
    { id: "analog", name: "Analog Dial", subtitle: "Swiss railway, Roman, and Bauhaus dials", source: "AnalogDeskFace.qml", category: "horology" },
    { id: "chronograph", name: "Chronograph", subtitle: "Pilot tachymeter bezel and dual subdials", source: "ChronographFace.qml", category: "horology" },
    { id: "radial", name: "Rotary Drum", subtitle: "Sliding mechanical reticle bands", source: "RotaryDrumFace.qml", category: "horology" },
    { id: "braun", name: "Braun Desk", subtitle: "Industrial Swiss grid with accent pin", source: "BraunMinimalFace.qml", category: "modern" },
    { id: "orbital", name: "Orbital Rings", subtitle: "Concentric H/M/S progress arcs", source: "OrbitalRingsFace.qml", category: "modern" },
    { id: "matrix", name: "Dot Matrix", subtitle: "5x7 LED pixel display with ticker", source: "DotMatrixFace.qml", category: "retro" },
    { id: "wallpaper", name: "Wallpaper Glass", subtitle: "Frosted card over backdrop or photo", source: "WallpaperDepthFace.qml", category: "ambient" },
    { id: "solar", name: "Solar Horizon", subtitle: "Circadian sun arc and weather readout", source: "SolarHorizonFace.qml", category: "ambient" },
    { id: "bento", name: "StandBy Bento", subtitle: "Clock paired with modular mini-tiles", source: "StandbyBentoFace.qml", category: "ambient" },
    { id: "word", name: "Word Clock", subtitle: "Illuminated English letter grid", source: "WordClockFace.qml", category: "modern" },
    { id: "binary", name: "Binary LED", subtitle: "BCD binary columns for hours, mins, secs", source: "BinaryLedFace.qml", category: "retro" },
    { id: "poster_max", name: "Poster Max", subtitle: "Edge-to-edge numerals filling viewport", source: "PosterMaxFace.qml", category: "modern" },
    { id: "ultra_modular", name: "Ultra Modular", subtitle: "Precision dial with adaptive corner widgets", source: "UltraModularFace.qml", category: "horology" },
    { id: "giant_split", name: "Kinetic Split", subtitle: "Asymmetric split hour & minute panels", source: "GiantSplitFace.qml", category: "modern" },
    { id: "chrono_ring", name: "Chrono Ring", subtitle: "Full-bleed progress track with bold time", source: "MinimalChronoRingFace.qml", category: "ambient" }
];

var FACE_CATEGORIES = [
    { id: "all", name: "All (23)" },
    { id: "modern", name: "Modern" },
    { id: "retro", name: "Retro" },
    { id: "horology", name: "Horology" },
    { id: "ambient", name: "Ambient" }
];

var WIDGETS = [
    { id: "weather", name: "Weather", subtitle: "Live forecast and temperature" },
    { id: "pomodoro", name: "Focus Timer", subtitle: "Pomodoro work and break timer" },
    { id: "timer", name: "Timer & Watch", subtitle: "Quick countdowns and stopwatch" },
    { id: "world", name: "World Clocks", subtitle: "Multiple global timezones" },
    { id: "note", name: "Desk Note", subtitle: "Focus motto and quick checklist" },
    { id: "progress", name: "Time Progress", subtitle: "Day, week, month, and year meters" },
    { id: "system", name: "Power & Sensors", subtitle: "Battery, wake lock, ambient light" }
];

var BACKGROUNDS = [
    { id: "solid", name: "Pure Solid" },
    { id: "mesh", name: "Ambient Mesh" },
    { id: "rings", name: "Concentric Rings" },
    { id: "horizon", name: "Horizon Glow" },
    { id: "starfield", name: "Starfield Drift" },
    { id: "aurora", name: "Aurora Ribbons" },
    { id: "grid", name: "Perspective Grid" },
    { id: "topo", name: "Topo Contours" },
    { id: "circadian", name: "Circadian Sky" },
    { id: "scanlines", name: "CRT Scanlines" },
    { id: "photo", name: "Custom Photo" }
];

var SURFACE_STYLES = [
    { id: "glass", name: "Tinted Glass" },
    { id: "matte", name: "Matte Solid" },
    { id: "outline", name: "Wireframe" },
    { id: "minimal", name: "Borderless" }
];

var DIGIT_FINISHES = [
    { id: "solid", name: "Solid Fill" },
    { id: "gradient", name: "Gradient" },
    { id: "outline", name: "Outline" }
];

var FONT_FAMILIES = [
    { id: "Antonio", name: "Antonio (Poster)" },
    { id: "Poppins", name: "Poppins (Geometric)" },
    { id: "Inter Variable", name: "Inter (Swiss)" },
    { id: "Lato", name: "Lato (Humanist)" },
    { id: "Noto Serif Display", name: "Noto Serif Display" },
    { id: "Noto Mono", name: "Noto Mono" },
    { id: "Ubuntu Sans", name: "Ubuntu Sans" },
    { id: "Ubuntu", name: "Ubuntu" },
    { id: "Ubuntu Sans Mono", name: "Ubuntu Sans Mono" },
    { id: "Ubuntu Mono", name: "Ubuntu Mono" },
    { id: "DejaVu Sans", name: "DejaVu Sans" },
    { id: "DejaVu Serif", name: "DejaVu Serif" },
    { id: "Liberation Sans", name: "Liberation Sans" },
    { id: "Liberation Mono", name: "Liberation Mono" }
];

var THEMES = [
    { id: "midnight", name: "Midnight Pure", bg: "#000000", surface: "#11141B", fg: "#F8FAFC", min: "#CBD5E1", accent: "#38BDF8", light: false },
    { id: "amber_desk", name: "Warm Amber", bg: "#080604", surface: "#17110B", fg: "#FFE8C2", min: "#FFB347", accent: "#FF9F1C", light: false },
    { id: "night_red", name: "Night Red", bg: "#000000", surface: "#140606", fg: "#FF453A", min: "#C92A2A", accent: "#FF6961", light: false },
    { id: "vfd_teal", name: "VFD Teal", bg: "#030E0E", surface: "#091E1E", fg: "#5EEAD4", min: "#2DD4BF", accent: "#38F5D4", light: false },
    { id: "nordic", name: "Nordic Slate", bg: "#0B1017", surface: "#151E2B", fg: "#F1F5F9", min: "#93C5FD", accent: "#60A5FA", light: false },
    { id: "forest", name: "Forest Moss", bg: "#060E0A", surface: "#0E1D15", fg: "#ECFDF5", min: "#6EE7B7", accent: "#34D399", light: false },
    { id: "sunset", name: "Sunset Coral", bg: "#12090D", surface: "#211119", fg: "#FFF1F2", min: "#FDA4AF", accent: "#FB7185", light: false },
    { id: "lavender", name: "Lavender Dusk", bg: "#0C0A16", surface: "#18142B", fg: "#F5F3FF", min: "#C4B5FD", accent: "#A78BFA", light: false },
    { id: "crimson", name: "Crimson Studio", bg: "#0A090B", surface: "#191318", fg: "#FFFFFF", min: "#F87171", accent: "#EF4444", light: false },
    { id: "cyber_lime", name: "Terminal Lime", bg: "#050906", surface: "#0F1A11", fg: "#D9F99D", min: "#A3E635", accent: "#84CC16", light: false },
    { id: "oled_copper", name: "OLED Copper", bg: "#000000", surface: "#16110E", fg: "#FDE7D4", min: "#E29D6B", accent: "#F97316", light: false },
    { id: "cobalt_blueprint", name: "Blueprint Blue", bg: "#07182E", surface: "#0D2442", fg: "#F0F9FF", min: "#93C5FD", accent: "#22D3EE", light: false },
    { id: "rose_quartz", name: "Rose Quartz", bg: "#140B12", surface: "#231420", fg: "#FDF2F8", min: "#F9A8D4", accent: "#F472B6", light: false },
    { id: "tokyo_neon", name: "Tokyo Neon", bg: "#090714", surface: "#15112B", fg: "#E0F2FE", min: "#67E8F9", accent: "#EC4899", light: false },
    { id: "titanium_slate", name: "Titanium Ultra", bg: "#111315", surface: "#1E2226", fg: "#F8FAFC", min: "#CBD5E1", accent: "#FF6B00", light: false },
    { id: "phosphor_amber", name: "Phosphor P39", bg: "#0B0702", surface: "#171005", fg: "#FFC857", min: "#E09F3E", accent: "#FF9F1C", light: false },
    { id: "gold_atelier", name: "Gold Atelier", bg: "#09090B", surface: "#18181B", fg: "#FAF7F0", min: "#E4C988", accent: "#D4AF37", light: false },
    { id: "paper_light", name: "Warm Paper", bg: "#F4EFE6", surface: "#E8E0D2", fg: "#1F2937", min: "#4B5563", accent: "#D97706", light: true },
    { id: "mint_paper", name: "Mint Paper", bg: "#EAF4EE", surface: "#D7EAE0", fg: "#0F3D36", min: "#2C6B61", accent: "#0D9488", light: true },
    { id: "matcha_cream", name: "Matcha Cream", bg: "#F3F2E7", surface: "#E4E5D2", fg: "#253020", min: "#4D6443", accent: "#65A30D", light: true },
    { id: "sepia_ink", name: "Sepia Ink", bg: "#EFE5D5", surface: "#E3D4BE", fg: "#2E2118", min: "#6B4E3B", accent: "#B45309", light: true },
    { id: "arctic_ice", name: "Arctic Alabaster", bg: "#EEF4FA", surface: "#DCE8F4", fg: "#0F172A", min: "#334155", accent: "#0284C7", light: true }
];

var STYLE_PRESETS = [
    {
        id: "cupertino_standby",
        name: "Cupertino StandBy",
        subtitle: "Oversized poster numerals with warm coral mesh",
        faceId: "poster",
        themeId: "sunset",
        fontFamily: "Antonio",
        bgMode: "mesh",
        surfaceStyle: "glass",
        digitFinish: "gradient",
        options: { posterStacked: true, dualToneDigits: true, clockScale: 1.05 }
    },
    {
        id: "braun_1984",
        name: "Braun Desk 1984",
        subtitle: "Matte warm paper chassis with crisp geometric dial",
        faceId: "braun",
        themeId: "paper_light",
        fontFamily: "Inter Variable",
        bgMode: "solid",
        surfaceStyle: "matte",
        digitFinish: "solid",
        options: { braunStyle: "light_chassis", dualToneDigits: false, clockScale: 1.0 }
    },
    {
        id: "midnight_nixie",
        name: "Midnight Nixie",
        subtitle: "Warm glowing vacuum tubes over horizon glow",
        faceId: "nixie",
        themeId: "oled_copper",
        fontFamily: "Antonio",
        bgMode: "horizon",
        surfaceStyle: "matte",
        digitFinish: "solid",
        options: { nixieTint: "amber", nixieShowMesh: true, clockScale: 1.0 }
    },
    {
        id: "tokyo_flip",
        name: "Tokyo Station",
        subtitle: "Split-flap charcoal cards with Swiss rings",
        faceId: "flip",
        themeId: "titanium_slate",
        fontFamily: "Poppins",
        bgMode: "rings",
        surfaceStyle: "matte",
        digitFinish: "solid",
        options: { flipStyle: "charcoal", dualToneDigits: true, clockScale: 1.0 }
    },
    {
        id: "casio_85",
        name: "Casio 1985",
        subtitle: "Classic LCD module with ghost segments",
        faceId: "casio",
        themeId: "matcha_cream",
        fontFamily: "Noto Mono",
        bgMode: "solid",
        surfaceStyle: "matte",
        digitFinish: "solid",
        options: { lcdStyle: "classic_grey", clockScale: 1.0 }
    },
    {
        id: "phosphor_crt",
        name: "Phosphor CRT",
        subtitle: "Terminal green telemetry with scanline texture",
        faceId: "terminal",
        themeId: "cyber_lime",
        fontFamily: "Noto Mono",
        bgMode: "scanlines",
        surfaceStyle: "outline",
        digitFinish: "solid",
        options: { terminalScanlines: true, terminalShowTelemetry: true, clockScale: 1.0 }
    },
    {
        id: "swiss_railway",
        name: "Swiss Railway",
        subtitle: "Clean white dial with lollipop second sweep",
        faceId: "analog",
        themeId: "arctic_ice",
        fontFamily: "Inter Variable",
        bgMode: "solid",
        surfaceStyle: "matte",
        digitFinish: "solid",
        options: { analogDialStyle: "railway", analogSecondsMode: "smooth", analogShowDateWindow: true, analogHandStyle: "classic", clockScale: 1.0 }
    },
    {
        id: "blueprint_pilot",
        name: "Blueprint Pilot",
        subtitle: "Dual-subdial chronograph on cobalt grid",
        faceId: "chronograph",
        themeId: "cobalt_blueprint",
        fontFamily: "Lato",
        bgMode: "grid",
        surfaceStyle: "outline",
        digitFinish: "solid",
        options: { chronoBezelStyle: "tachymeter", analogSecondsMode: "smooth", clockScale: 1.0 }
    },
    {
        id: "tokyo_synth",
        name: "Tokyo Synth",
        subtitle: "Luminous neon glow over perspective synth grid",
        faceId: "neon",
        themeId: "tokyo_neon",
        fontFamily: "Poppins",
        bgMode: "grid",
        surfaceStyle: "outline",
        digitFinish: "solid",
        options: { neonGlowLevel: 0.9, neonStyle: "double", clockScale: 1.0 }
    },
    {
        id: "solar_dawn",
        name: "Solar Circadian",
        subtitle: "Live sun arc tracking time of day and weather",
        faceId: "solar",
        themeId: "nordic",
        fontFamily: "Inter Variable",
        bgMode: "circadian",
        surfaceStyle: "glass",
        digitFinish: "solid",
        options: { dualToneDigits: true, clockScale: 1.0 }
    },
    {
        id: "paper_atelier",
        name: "Gold Atelier",
        subtitle: "High-contrast serif typography on obsidian",
        faceId: "editorial",
        themeId: "gold_atelier",
        fontFamily: "Noto Serif Display",
        bgMode: "topo",
        surfaceStyle: "minimal",
        digitFinish: "gradient",
        options: { editorialStacked: true, dualToneDigits: true, clockScale: 1.05 }
    },
    {
        id: "bento_desk",
        name: "StandBy Bento",
        subtitle: "Modular clock with weather, battery, and progress tiles",
        faceId: "bento",
        themeId: "amber_desk",
        fontFamily: "Poppins",
        bgMode: "aurora",
        surfaceStyle: "glass",
        digitFinish: "solid",
        options: { bentoPillStyle: "ring", dualToneDigits: true, clockScale: 1.0 }
    },
    {
        id: "poster_max_edge",
        name: "Poster Max Edge",
        subtitle: "Viewport-filling numerals with adaptive gradient finish",
        faceId: "poster_max",
        themeId: "midnight",
        fontFamily: "Antonio",
        bgMode: "mesh",
        surfaceStyle: "glass",
        digitFinish: "gradient",
        options: { posterMaxLayout: "auto", dualToneDigits: true, clockScale: 1.0 }
    },
    {
        id: "ultra_field",
        name: "Ultra Field Dial",
        subtitle: "Precision dial with adaptive corner complications",
        faceId: "ultra_modular",
        themeId: "titanium_slate",
        fontFamily: "Inter Variable",
        bgMode: "rings",
        surfaceStyle: "matte",
        digitFinish: "solid",
        options: { ultraDialMode: "hybrid", analogSecondsMode: "smooth", dualToneDigits: true, clockScale: 1.0 }
    },
    {
        id: "kinetic_split_atelier",
        name: "Kinetic Split",
        subtitle: "Architectural hour and minute panels on obsidian",
        faceId: "giant_split",
        themeId: "gold_atelier",
        fontFamily: "Poppins",
        bgMode: "solid",
        surfaceStyle: "glass",
        digitFinish: "solid",
        options: { giantSplitStyle: "panels", dualToneDigits: true, clockScale: 1.0 }
    },
    {
        id: "chrono_horizon",
        name: "Chrono Ring",
        subtitle: "Full-bleed progress track in glowing VFD teal",
        faceId: "chrono_ring",
        themeId: "vfd_teal",
        fontFamily: "Inter Variable",
        bgMode: "horizon",
        surfaceStyle: "outline",
        digitFinish: "solid",
        options: { chronoRingShape: "auto", analogSecondsMode: "smooth", dualToneDigits: true, clockScale: 1.0 }
    }
];

var WORLD_CITIES = [
    { id: "utc", label: "UTC", code: "UTC", offsetMin: 0, dst: "none" },
    { id: "london", label: "London", code: "LON", offsetMin: 0, dst: "eu" },
    { id: "paris", label: "Paris", code: "PAR", offsetMin: 60, dst: "eu" },
    { id: "berlin", label: "Berlin", code: "BER", offsetMin: 60, dst: "eu" },
    { id: "zurich", label: "Zurich", code: "ZRH", offsetMin: 60, dst: "eu" },
    { id: "amsterdam", label: "Amsterdam", code: "AMS", offsetMin: 60, dst: "eu" },
    { id: "athens", label: "Athens", code: "ATH", offsetMin: 120, dst: "eu" },
    { id: "dubai", label: "Dubai", code: "DXB", offsetMin: 240, dst: "none" },
    { id: "mumbai", label: "Mumbai", code: "BOM", offsetMin: 330, dst: "none" },
    { id: "delhi", label: "New Delhi", code: "DEL", offsetMin: 330, dst: "none" },
    { id: "bangkok", label: "Bangkok", code: "BKK", offsetMin: 420, dst: "none" },
    { id: "singapore", label: "Singapore", code: "SIN", offsetMin: 480, dst: "none" },
    { id: "tokyo", label: "Tokyo", code: "TYO", offsetMin: 540, dst: "none" },
    { id: "seoul", label: "Seoul", code: "SEL", offsetMin: 540, dst: "none" },
    { id: "sydney", label: "Sydney", code: "SYD", offsetMin: 600, dst: "au" },
    { id: "auckland", label: "Auckland", code: "AKL", offsetMin: 720, dst: "nz" },
    { id: "nyc", label: "New York", code: "NYC", offsetMin: -300, dst: "us" },
    { id: "toronto", label: "Toronto", code: "YYZ", offsetMin: -300, dst: "us" },
    { id: "chicago", label: "Chicago", code: "CHI", offsetMin: -360, dst: "us" },
    { id: "denver", label: "Denver", code: "DEN", offsetMin: -420, dst: "us" },
    { id: "sf", label: "San Francisco", code: "SFO", offsetMin: -480, dst: "us" },
    { id: "saopaulo", label: "Sao Paulo", code: "GRU", offsetMin: -180, dst: "none" }
];

function findTheme(themeId) {
    for (var i = 0; i < THEMES.length; i++) {
        if (THEMES[i].id === themeId) return THEMES[i];
    }
    return THEMES[0];
}

function findFace(faceId) {
    for (var i = 0; i < FACES.length; i++) {
        if (FACES[i].id === faceId) return FACES[i];
    }
    return FACES[0];
}

function findFaceIndex(faceId) {
    for (var i = 0; i < FACES.length; i++) {
        if (FACES[i].id === faceId) return i;
    }
    return 0;
}

function findPreset(presetId) {
    for (var i = 0; i < STYLE_PRESETS.length; i++) {
        if (STYLE_PRESETS[i].id === presetId) return STYLE_PRESETS[i];
    }
    return STYLE_PRESETS[0];
}

function computeFaceMetrics(w, h, compactMode) {
    var safeW = Math.max(1, w || 1);
    var safeH = Math.max(1, h || 1);
    var aspect = safeW / safeH;
    var isCompact = !!compactMode;
    return {
        compact: isCompact,
        isWide: aspect >= 1.25,
        isTall: aspect <= 0.88,
        aspect: aspect,
        fillW: safeW * (isCompact ? 0.94 : 0.96),
        fillH: safeH * (isCompact ? 0.92 : 0.94),
        padScale: isCompact ? 0.72 : 1.0
    };
}

function circadianSkyColors(date) {
    var h = date.getHours() + date.getMinutes() / 60.0;
    if (h >= 5.0 && h < 8.0) {
        return { top: "#0F172A", mid: "#3B264B", bottom: "#D97757", sunFrac: (h - 6.0) / 12.0, phase: "Dawn" };
    }
    if (h >= 8.0 && h < 16.5) {
        return { top: "#0B2447", mid: "#19376D", bottom: "#38BDF8", sunFrac: (h - 6.0) / 12.0, phase: "Day" };
    }
    if (h >= 16.5 && h < 19.5) {
        return { top: "#120D24", mid: "#582442", bottom: "#F97316", sunFrac: (h - 6.0) / 12.0, phase: "Dusk" };
    }
    return { top: "#02040A", mid: "#070C18", bottom: "#131C33", sunFrac: -1, phase: "Night" };
}

function pad2(n) {
    return (n < 10 ? "0" : "") + n;
}

function isLeapYear(year) {
    return (year % 4 === 0 && year % 100 !== 0) || (year % 400 === 0);
}

function daysInMonth(year, monthZero) {
    var lengths = [31, isLeapYear(year) ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    return lengths[monthZero];
}

function isoWeekNumber(date) {
    var d = new Date(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()));
    var dayNum = d.getUTCDay() || 7;
    d.setUTCDate(d.getUTCDate() + 4 - dayNum);
    var yearStart = new Date(Date.UTC(d.getUTCFullYear(), 0, 1));
    return Math.ceil((((d - yearStart) / 86400000) + 1) / 7);
}

function formatDateText(date, style, showWeek) {
    var daysShort = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
    var daysFull = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
    var monthsShort = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    var monthsFull = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
    var base = "";
    if (style === "long") {
        base = daysFull[date.getDay()] + ", " + monthsFull[date.getMonth()] + " " + date.getDate();
    } else if (style === "iso") {
        base = date.getFullYear() + "-" + pad2(date.getMonth() + 1) + "-" + pad2(date.getDate());
    } else if (style === "compact") {
        base = daysShort[date.getDay()] + " " + date.getDate() + " " + monthsShort[date.getMonth()];
    } else {
        base = daysShort[date.getDay()] + ", " + monthsShort[date.getMonth()] + " " + date.getDate();
    }
    if (showWeek) {
        base += "  |  W" + pad2(isoWeekNumber(date));
    }
    return base;
}

function formatClockParts(now, use24h, leadingZero, dateStyle, showWeek) {
    var h24 = now.getHours();
    var m = now.getMinutes();
    var s = now.getSeconds();
    var ampm = h24 >= 12 ? "PM" : "AM";
    var displayH = use24h ? h24 : (h24 % 12 === 0 ? 12 : h24 % 12);
    var hourStr = leadingZero ? pad2(displayH) : String(displayH);
    var minStr = pad2(m);
    var secStr = pad2(s);

    var year = now.getFullYear();
    var startOfYearUtc = Date.UTC(year, 0, 1);
    var curUtc = Date.UTC(year, now.getMonth(), now.getDate());
    var dayOfYear = Math.floor((curUtc - startOfYearUtc) / 86400000) + 1;
    var totalYearDays = isLeapYear(year) ? 366 : 365;
    var secOfDay = h24 * 3600 + m * 60 + s;
    var dayProgress = secOfDay / 86400;
    var monIndex = (now.getDay() + 6) % 7;
    var weekProgress = (monIndex + dayProgress) / 7;
    var dim = daysInMonth(year, now.getMonth());
    var monthProgress = ((now.getDate() - 1) + dayProgress) / dim;
    var yearProgress = ((dayOfYear - 1) + dayProgress) / totalYearDays;

    return {
        hours24: h24,
        hours12: h24 % 12 === 0 ? 12 : h24 % 12,
        minutes: m,
        seconds: s,
        hourStr: hourStr,
        minStr: minStr,
        secStr: secStr,
        ampm: ampm,
        dateText: formatDateText(now, dateStyle || "medium", !!showWeek),
        weekNum: isoWeekNumber(now),
        dayOfYear: dayOfYear,
        totalYearDays: totalYearDays,
        dayProgress: dayProgress,
        weekProgress: weekProgress,
        monthProgress: monthProgress,
        yearProgress: yearProgress
    };
}

function isWithinTimeWindow(now, startMin, endMin) {
    var cur = now.getHours() * 60 + now.getMinutes();
    if (startMin === endMin) return false;
    if (startMin < endMin) {
        return cur >= startMin && cur < endMin;
    }
    return cur >= startMin || cur < endMin;
}

function formatMinutesOfDay(mins) {
    var h = Math.floor(((mins % 1440) + 1440) % 1440 / 60);
    var m = ((mins % 60) + 60) % 60;
    return pad2(h) + ":" + pad2(m);
}

function nthWeekdayOfMonthUtc(year, monthZero, weekday, nth) {
    var first = new Date(Date.UTC(year, monthZero, 1));
    var diff = (weekday - first.getUTCDay() + 7) % 7;
    return 1 + diff + (nth - 1) * 7;
}

function lastWeekdayOfMonthUtc(year, monthZero, weekday) {
    var dim = daysInMonth(year, monthZero);
    var last = new Date(Date.UTC(year, monthZero, dim));
    var diff = (last.getUTCDay() - weekday + 7) % 7;
    return dim - diff;
}

function dstActiveForRule(utcDate, baseOffsetMin, rule) {
    if (!rule || rule === "none") return false;
    var y = utcDate.getUTCFullYear();
    if (rule === "eu") {
        var startDay = lastWeekdayOfMonthUtc(y, 2, 0);
        var endDay = lastWeekdayOfMonthUtc(y, 9, 0);
        var start = Date.UTC(y, 2, startDay, 1, 0, 0);
        var end = Date.UTC(y, 9, endDay, 1, 0, 0);
        var t = utcDate.getTime();
        return t >= start && t < end;
    }
    if (rule === "us") {
        var usStart = Date.UTC(y, 2, nthWeekdayOfMonthUtc(y, 2, 0, 2), 2, 0, 0) - baseOffsetMin * 60000;
        var usEnd = Date.UTC(y, 10, nthWeekdayOfMonthUtc(y, 10, 0, 1), 2, 0, 0) - (baseOffsetMin + 60) * 60000;
        var ut = utcDate.getTime();
        return ut >= usStart && ut < usEnd;
    }
    if (rule === "au") {
        var auStart = Date.UTC(y, 9, nthWeekdayOfMonthUtc(y, 9, 0, 1), 2, 0, 0) - baseOffsetMin * 60000;
        var auEnd = Date.UTC(y, 3, nthWeekdayOfMonthUtc(y, 3, 0, 1), 3, 0, 0) - (baseOffsetMin + 60) * 60000;
        var at = utcDate.getTime();
        return at >= auStart || at < auEnd;
    }
    if (rule === "nz") {
        var nzStart = Date.UTC(y, 8, lastWeekdayOfMonthUtc(y, 8, 0), 2, 0, 0) - baseOffsetMin * 60000;
        var nzEnd = Date.UTC(y, 3, nthWeekdayOfMonthUtc(y, 3, 0, 1), 3, 0, 0) - (baseOffsetMin + 60) * 60000;
        var nt = utcDate.getTime();
        return nt >= nzStart || nt < nzEnd;
    }
    return false;
}

function cityTimeInfo(cityId, now, use24h) {
    var city = WORLD_CITIES[0];
    for (var i = 0; i < WORLD_CITIES.length; i++) {
        if (WORLD_CITIES[i].id === cityId) {
            city = WORLD_CITIES[i];
            break;
        }
    }
    var utcMs = now.getTime();
    var dstOn = dstActiveForRule(now, city.offsetMin, city.dst);
    var totalOffsetMin = city.offsetMin + (dstOn ? 60 : 0);
    var shifted = new Date(utcMs + totalOffsetMin * 60000);
    var h24 = shifted.getUTCHours();
    var m = shifted.getUTCMinutes();
    var displayH = use24h ? pad2(h24) : String(h24 % 12 === 0 ? 12 : h24 % 12);
    var ampm = use24h ? "" : (h24 >= 12 ? " PM" : " AM");

    var localDayKey = now.getFullYear() * 10000 + (now.getMonth() + 1) * 100 + now.getDate();
    var cityDayKey = shifted.getUTCFullYear() * 10000 + (shifted.getUTCMonth() + 1) * 100 + shifted.getUTCDate();
    var dayRelation = "Today";
    if (cityDayKey > localDayKey) dayRelation = "Tomorrow";
    else if (cityDayKey < localDayKey) dayRelation = "Yesterday";

    var localOffsetFromUtcMin = -now.getTimezoneOffset();
    var diffMin = totalOffsetMin - localOffsetFromUtcMin;
    var diffSign = diffMin >= 0 ? "+" : "-";
    var absDiff = Math.abs(diffMin);
    var diffHrs = Math.floor(absDiff / 60);
    var diffRem = absDiff % 60;
    var relOffset = diffMin === 0 ? "Same" : (diffSign + diffHrs + (diffRem > 0 ? ":" + pad2(diffRem) : "h"));

    return {
        id: city.id,
        label: city.label,
        code: city.code,
        timeText: displayH + ":" + pad2(m) + ampm,
        dayRelation: dayRelation,
        relOffset: relOffset,
        isDaytime: h24 >= 6 && h24 < 19
    };
}

// 11x10 English word clock matrix
var WORD_GRID_ROWS = [
    "ITLISASTIME",
    "ACQUARTERDC",
    "TWENTYFIVEX",
    "HALFBTENFTO",
    "PASTERUNINE",
    "ONESIXTHREE",
    "FOURFIVETWO",
    "EIGHTELEVEN",
    "SEVENTWELVE",
    "TENSEOCLOCK"
];

var WORD_COORDS = {
    IT: [[0, 0], [0, 1]],
    IS: [[0, 3], [0, 4]],
    A: [[1, 0]],
    QUARTER: [[1, 2], [1, 3], [1, 4], [1, 5], [1, 6], [1, 7], [1, 8]],
    TWENTY: [[2, 0], [2, 1], [2, 2], [2, 3], [2, 4], [2, 5]],
    FIVE_M: [[2, 6], [2, 7], [2, 8], [2, 9]],
    HALF: [[3, 0], [3, 1], [3, 2], [3, 3]],
    TEN_M: [[3, 5], [3, 6], [3, 7]],
    TO: [[3, 9], [3, 10]],
    PAST: [[4, 0], [4, 1], [4, 2], [4, 3]],
    NINE: [[4, 7], [4, 8], [4, 9], [4, 10]],
    ONE: [[5, 0], [5, 1], [5, 2]],
    SIX: [[5, 3], [5, 4], [5, 5]],
    THREE: [[5, 6], [5, 7], [5, 8], [5, 9], [5, 10]],
    FOUR: [[6, 0], [6, 1], [6, 2], [6, 3]],
    FIVE: [[6, 4], [6, 5], [6, 6], [6, 7]],
    TWO: [[6, 8], [6, 9], [6, 10]],
    EIGHT: [[7, 0], [7, 1], [7, 2], [7, 3], [7, 4]],
    ELEVEN: [[7, 5], [7, 6], [7, 7], [7, 8], [7, 9], [7, 10]],
    SEVEN: [[8, 0], [8, 1], [8, 2], [8, 3], [8, 4]],
    TWELVE: [[8, 5], [8, 6], [8, 7], [8, 8], [8, 9], [8, 10]],
    TEN: [[9, 0], [9, 1], [9, 2]],
    OCLOCK: [[9, 5], [9, 6], [9, 7], [9, 8], [9, 9], [9, 10]]
};

var HOUR_WORDS = ["TWELVE", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT", "NINE", "TEN", "ELEVEN"];

function wordClockState(hours24, minutes) {
    var active = {};
    var mark = function(key) {
        var coords = WORD_COORDS[key];
        if (!coords) return;
        for (var i = 0; i < coords.length; i++) {
            active[coords[i][0] + "_" + coords[i][1]] = true;
        }
    };
    mark("IT");
    mark("IS");

    var bucket = Math.floor(minutes / 5) * 5;
    var extraDots = minutes % 5;
    var hourIdx = hours24 % 12;
    var words = ["IT", "IS"];

    if (bucket === 0) {
        words.push(HOUR_WORDS[hourIdx]);
        words.push("O'CLOCK");
        mark(HOUR_WORDS[hourIdx]);
        mark("OCLOCK");
    } else if (bucket <= 30) {
        if (bucket === 5) { mark("FIVE_M"); words.push("FIVE"); }
        else if (bucket === 10) { mark("TEN_M"); words.push("TEN"); }
        else if (bucket === 15) { mark("A"); mark("QUARTER"); words.push("A QUARTER"); }
        else if (bucket === 20) { mark("TWENTY"); words.push("TWENTY"); }
        else if (bucket === 25) { mark("TWENTY"); mark("FIVE_M"); words.push("TWENTY FIVE"); }
        else if (bucket === 30) { mark("HALF"); words.push("HALF"); }
        mark("PAST");
        words.push("PAST");
        mark(HOUR_WORDS[hourIdx]);
        words.push(HOUR_WORDS[hourIdx]);
    } else {
        var nextHourIdx = (hourIdx + 1) % 12;
        var rem = 60 - bucket;
        if (rem === 5) { mark("FIVE_M"); words.push("FIVE"); }
        else if (rem === 10) { mark("TEN_M"); words.push("TEN"); }
        else if (rem === 15) { mark("A"); mark("QUARTER"); words.push("A QUARTER"); }
        else if (rem === 20) { mark("TWENTY"); words.push("TWENTY"); }
        else if (rem === 25) { mark("TWENTY"); mark("FIVE_M"); words.push("TWENTY FIVE"); }
        mark("TO");
        words.push("TO");
        mark(HOUR_WORDS[nextHourIdx]);
        words.push(HOUR_WORDS[nextHourIdx]);
    }

    return {
        rows: WORD_GRID_ROWS,
        activeMap: active,
        extraDots: extraDots,
        phrase: words.join(" ")
    };
}

function binaryClockColumns(hours, minutes, seconds) {
    var digits = [
        Math.floor(hours / 10), hours % 10,
        Math.floor(minutes / 10), minutes % 10,
        Math.floor(seconds / 10), seconds % 10
    ];
    var maxBits = [2, 4, 3, 4, 3, 4];
    var cols = [];
    for (var c = 0; c < digits.length; c++) {
        var bits = [];
        var d = digits[c];
        for (var b = 3; b >= 0; b--) {
            bits.push({
                weight: 1 << b,
                active: (d & (1 << b)) !== 0,
                visible: b < maxBits[c]
            });
        }
        cols.push({
            digit: d,
            bits: bits
        });
    }
    return cols;
}

function wmoWeatherInfo(code, isDay) {
    var day = isDay === undefined ? true : !!isDay;
    if (code === 0) {
        return { label: "Clear", icon: day ? "weather-clear-symbolic" : "weather-clear-night-symbolic" };
    }
    if (code === 1 || code === 2) {
        return { label: code === 1 ? "Mostly Clear" : "Partly Cloudy", icon: day ? "weather-few-clouds-symbolic" : "weather-few-clouds-night-symbolic" };
    }
    if (code === 3) {
        return { label: "Overcast", icon: "weather-overcast-symbolic" };
    }
    if (code === 45 || code === 48) {
        return { label: "Fog", icon: "weather-fog-symbolic" };
    }
    if (code >= 51 && code <= 67) {
        return { label: code >= 63 ? "Rain" : "Light Rain", icon: "weather-showers-symbolic" };
    }
    if (code >= 71 && code <= 77) {
        return { label: "Snow", icon: "weather-snow-symbolic" };
    }
    if (code >= 80 && code <= 82) {
        return { label: "Showers", icon: "weather-showers-scattered-symbolic" };
    }
    if (code >= 85 && code <= 86) {
        return { label: "Snow Showers", icon: "weather-snow-symbolic" };
    }
    if (code >= 95) {
        return { label: "Thunderstorm", icon: "weather-storm-symbolic" };
    }
    return { label: "Cloudy", icon: "weather-clouds-symbolic" };
}

function formatDuration(totalSeconds) {
    var sec = Math.max(0, Math.floor(totalSeconds));
    var h = Math.floor(sec / 3600);
    var m = Math.floor((sec % 3600) / 60);
    var s = sec % 60;
    if (h > 0) return pad2(h) + ":" + pad2(m) + ":" + pad2(s);
    return pad2(m) + ":" + pad2(s);
}

var STUDIO = {
    canvas: "#090B10",
    surface: "#121620",
    surfaceElevated: "#181E2B",
    chip: "#1A202E",
    border: "#252D3D",
    borderSubtle: "#1D2433",
    textPrimary: "#F8FAFC",
    textSecondary: "#94A3B8",
    textMuted: "#64748B",
    accent: "#38BDF8"
};

function isValidHexColor(str) {
    return /^#([0-9a-fA-F]{6})$/.test(str || "");
}

function parseHexRgb(hex) {
    var clean = String(hex || "#FFFFFF").replace("#", "");
    if (clean.length === 3) {
        clean = clean.charAt(0) + clean.charAt(0) + clean.charAt(1) + clean.charAt(1) + clean.charAt(2) + clean.charAt(2);
    } else if (clean.length === 8) {
        clean = clean.slice(2);
    }
    var r = parseInt(clean.slice(0, 2), 16);
    var g = parseInt(clean.slice(2, 4), 16);
    var b = parseInt(clean.slice(4, 6), 16);
    return {
        r: isNaN(r) ? 255 : r,
        g: isNaN(g) ? 255 : g,
        b: isNaN(b) ? 255 : b
    };
}

function rgba(hex, alpha) {
    var rgb = parseHexRgb(hex);
    return Qt.rgba(rgb.r / 255.0, rgb.g / 255.0, rgb.b / 255.0, alpha);
}

function rgbaCss(hex, alpha) {
    var rgb = parseHexRgb(hex);
    return "rgba(" + rgb.r + "," + rgb.g + "," + rgb.b + "," + alpha + ")";
}
