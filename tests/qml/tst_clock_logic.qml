import QtQuick 2.15
import QtTest 1.15
import Lomiri.Components 1.3
import "../../qml"
import "../../qml/components"
import "../../qml/faces"
import "../../qml/widgets"
import "../../qml/settings"
import "../../qml/ClockHelpers.js" as Helpers

MainView {
    id: testHarness
    applicationName: "desk-clock.surajyadav"
    width: 820
    height: 400

    FontRegistry {
        id: fonts
    }

    ClockState {
        id: state
    }

    PowerAndSensors {
        id: power
        clockState: state
    }

    WeatherService {
        id: weather
        clockState: state
    }

    BackgroundEngine {
        id: bg
        anchors.fill: parent
        clockState: state
    }

    FaceContainer {
        id: faces
        width: 440
        height: 360
        clockState: state
        weatherService: weather
        powerAndSensors: power
    }

    WidgetSlot {
        id: widgets
        x: 450
        width: 350
        height: 340
        clockState: state
        weatherService: weather
        powerAndSensors: power
    }

    TestCase {
        name: "DeskClockTests"
        when: windowShown

        function initTestCase() {
            Qt.application.organization = "desk-clock.surajyadav";
            Qt.application.domain = "desk-clock.surajyadav";
            Qt.application.name = "desk-clock.surajyadav";
        }

        function test_01_clock_formatting_12h_and_24h() {
            var d = new Date(2026, 11, 22, 13, 5, 9);
            var p24 = Helpers.formatClockParts(d, true, true, "iso", false);
            compare(p24.hourStr, "13");
            compare(p24.minStr, "05");
            compare(p24.secStr, "09");
            compare(p24.dateText, "2026-12-22");

            var p12 = Helpers.formatClockParts(d, false, false, "medium", true);
            compare(p12.hourStr, "1");
            compare(p12.minStr, "05");
            compare(p12.ampm, "PM");
            verify(p12.dateText.indexOf("W") > 0);
        }

        function test_02_word_clock_phrases() {
            var w0 = Helpers.wordClockState(12, 0);
            compare(w0.phrase, "IT IS TWELVE O'CLOCK");
            compare(w0.extraDots, 0);

            var w1 = Helpers.wordClockState(9, 17);
            compare(w1.phrase, "IT IS A QUARTER PAST NINE");
            compare(w1.extraDots, 2);

            var w2 = Helpers.wordClockState(23, 50);
            compare(w2.phrase, "IT IS TEN TO TWELVE");
            compare(w2.extraDots, 0);
        }

        function test_03_binary_clock_columns() {
            var cols = Helpers.binaryClockColumns(14, 39, 58);
            compare(cols.length, 6);
            compare(cols[0].digit, 1);
            compare(cols[1].digit, 4);
            compare(cols[2].digit, 3);
            compare(cols[3].digit, 9);
            compare(cols[4].digit, 5);
            compare(cols[5].digit, 8);
            verify(cols[1].bits[1].active); // 4 bit
            verify(!cols[1].bits[0].active); // 8 bit
        }

        function test_04_night_window_wraparound() {
            var night23 = new Date(2026, 11, 22, 23, 30, 0);
            var night02 = new Date(2026, 11, 22, 2, 15, 0);
            var day14 = new Date(2026, 11, 22, 14, 0, 0);
            verify(Helpers.isWithinTimeWindow(night23, 1320, 420));
            verify(Helpers.isWithinTimeWindow(night02, 1320, 420));
            verify(!Helpers.isWithinTimeWindow(day14, 1320, 420));
        }

        function test_05_world_city_offsets() {
            var ref = new Date(Date.UTC(2026, 0, 15, 12, 0, 0));
            var tokyo = Helpers.cityTimeInfo("tokyo", ref, true);
            compare(tokyo.code, "TYO");
            compare(tokyo.timeText, "21:00");

            var mumbai = Helpers.cityTimeInfo("mumbai", ref, true);
            compare(mumbai.timeText, "17:30");

            var nyc = Helpers.cityTimeInfo("nyc", ref, true);
            compare(nyc.timeText, "07:00");
        }

        function test_06_wmo_weather_mapping() {
            var clearDay = Helpers.wmoWeatherInfo(0, true);
            compare(clearDay.icon, "weather-clear-symbolic");
            var clearNight = Helpers.wmoWeatherInfo(0, false);
            compare(clearNight.icon, "weather-clear-night-symbolic");
            var storm = Helpers.wmoWeatherInfo(95, true);
            compare(storm.icon, "weather-storm-symbolic");
        }

        function findByObjectName(root, targetName) {
            if (!root) return null;
            if (root.objectName === targetName) return root;
            var children = root.children || [];
            for (var i = 0; i < children.length; i++) {
                var found = findByObjectName(children[i], targetName);
                if (found) return found;
            }
            return null;
        }

        function test_07_cycle_all_faces_and_widgets() {
            verify(Helpers.FACES.length >= 23);
            for (var i = 0; i < Helpers.FACES.length; i++) {
                state.faceId = Helpers.FACES[i].id;
                wait(40);
                compare(state.faceId, Helpers.FACES[i].id);
            }
            faces.compactMode = true;
            var newIds = ["poster_max", "ultra_modular", "giant_split", "chrono_ring"];
            for (var j = 0; j < newIds.length; j++) {
                state.faceId = newIds[j];
                wait(40);
                compare(state.faceId, newIds[j]);
            }
            faces.compactMode = false;
            for (var w = 0; w < state.enabledWidgets.length; w++) {
                state.activeWidgetIndex = w;
                wait(25);
                compare(state.activeWidgetIndex, w);
            }
        }

        function test_07b_themes_presets_backgrounds_and_surfaces() {
            verify(Helpers.THEMES.length >= 22);
            for (var t = 0; t < Helpers.THEMES.length; t++) {
                state.themeId = Helpers.THEMES[t].id;
                compare(state.activeTheme.id, Helpers.THEMES[t].id);
            }

            for (var b = 0; b < Helpers.BACKGROUNDS.length; b++) {
                state.bgMode = Helpers.BACKGROUNDS[b].id;
                wait(20);
                compare(state.bgMode, Helpers.BACKGROUNDS[b].id);
            }

            for (var s = 0; s < Helpers.SURFACE_STYLES.length; s++) {
                state.surfaceStyle = Helpers.SURFACE_STYLES[s].id;
                compare(state.surfaceStyle, Helpers.SURFACE_STYLES[s].id);
            }

            for (var f = 0; f < Helpers.DIGIT_FINISHES.length; f++) {
                state.digitFinish = Helpers.DIGIT_FINISHES[f].id;
                compare(state.digitFinish, Helpers.DIGIT_FINISHES[f].id);
            }

            for (var p = 0; p < Helpers.STYLE_PRESETS.length; p++) {
                var preset = Helpers.STYLE_PRESETS[p];
                state.applyPreset(preset.id);
                wait(25);
                compare(state.faceId, preset.faceId);
                compare(state.themeId, preset.themeId);
                compare(state.bgMode, preset.bgMode);
            }

            var dawnSky = Helpers.circadianSkyColors(new Date(2026, 11, 22, 6, 30, 0));
            compare(dawnSky.phase, "Dawn");
            var nightSky = Helpers.circadianSkyColors(new Date(2026, 11, 22, 23, 0, 0));
            compare(nightSky.phase, "Night");
        }

        function test_07c_enabled_faces_toggling() {
            state.enableAllFaces();
            compare(state.enabledFaces.length, Helpers.FACES.length);
            state.toggleFaceEnabled("binary");
            compare(state.enabledFaces.indexOf("binary"), -1);
            state.faceId = "binary";
            verify(state.activeFacesList.indexOf("binary") >= 0);
            state.resetDefaults();
            compare(state.enabledFaces.length, Helpers.FACES.length);
            compare(state.faceId, "editorial");
        }

        function test_08_software_rotation_angles() {
            state.orientationMode = "auto";
            compare(state.computeRotationAngle(360, 760), 0);
            state.orientationMode = "landscape";
            compare(state.computeRotationAngle(360, 760), 90);
            compare(state.computeRotationAngle(760, 360), 0);
            state.orientationMode = "landscapeFlipped";
            compare(state.computeRotationAngle(360, 760), -90);
            compare(state.computeRotationAngle(760, 360), 180);
        }

        function test_09_settings_sheet_instantiation() {
            var comp = Qt.createComponent("../../qml/settings/SettingsSheet.qml");
            verify(comp.status === Component.Ready, comp.errorString());
            var obj = createTemporaryObject(comp, testHarness, {
                clockState: state,
                powerAndSensors: power,
                weatherService: weather
            });
            verify(obj !== null);
            for (var t = 0; t < obj.tabs.length; t++) {
                obj.activeTab = t;
                wait(20);
            }
            obj.activeTab = 0;
            var cats = Helpers.FACE_CATEGORIES;
            for (var c = 0; c < cats.length; c++) {
                obj.selectedFaceCategory = cats[c].id;
                wait(15);
            }
            obj.selectedFaceCategory = "all";
            var sampleFaces = ["nixie", "chronograph", "bento", "poster_max", "ultra_modular", "giant_split", "chrono_ring"];
            for (var sf = 0; sf < sampleFaces.length; sf++) {
                state.faceId = sampleFaces[sf];
                wait(20);
            }
            state.resetDefaults();
        }

        function test_10_desk_view_and_photo_dialog_instantiation() {
            var deskComp = Qt.createComponent("../../qml/DeskView.qml");
            verify(deskComp.status === Component.Ready, deskComp.errorString());
            var deskObj = createTemporaryObject(deskComp, testHarness, {
                clockState: state,
                powerAndSensors: power,
                weatherService: weather
            });
            verify(deskObj !== null);
            wait(30);

            var photoComp = Qt.createComponent("../../qml/settings/PhotoImportDialog.qml");
            verify(photoComp.status === Component.Ready, photoComp.errorString());
            var photoObj = createTemporaryObject(photoComp, testHarness, {
                clockState: state
            });
            verify(photoObj !== null);
        }

        function test_11_adaptive_layout_and_zero_widgets() {
            state.resetDefaults();
            state.enabledWidgetsJson = '["weather","pomodoro","timer","world","note","progress","system"]';

            var deskComp = Qt.createComponent("../../qml/DeskView.qml");
            verify(deskComp.status === Component.Ready, deskComp.errorString());
            var deskObj = createTemporaryObject(deskComp, testHarness, {
                width: 820,
                height: 400,
                clockState: state,
                powerAndSensors: power,
                weatherService: weather
            });
            verify(deskObj !== null);
            wait(320);

            var contentArea = findByObjectName(deskObj, "contentArea");
            var faceHost = findByObjectName(deskObj, "faceHost");
            var widgetHost = findByObjectName(deskObj, "widgetHost");
            verify(contentArea !== null);
            verify(faceHost !== null);
            verify(widgetHost !== null);

            // Landscape split gives clock ~72% width and widget rail remaining width
            compare(faceHost.compactMode, true);
            verify(Math.abs(faceHost.width / contentArea.width - 0.72) < 0.02);
            verify(widgetHost.width > 120);
            verify(widgetHost.x > faceHost.width);

            // Collapsing widget rail expands clock to 100%
            state.widgetsCollapsed = true;
            wait(320);
            compare(faceHost.compactMode, false);
            verify(Math.abs(faceHost.width - contentArea.width) <= 1.5);
            compare(widgetHost.opacity, 0.0);

            // Restoring rail and disabling all widgets expands clock to 100%
            state.widgetsCollapsed = false;
            wait(300);
            var allW = state.enabledWidgets.slice();
            for (var i = 0; i < allW.length; i++) {
                state.toggleWidgetEnabled(allW[i]);
            }
            compare(state.enabledWidgets.length, 0);
            wait(320);
            compare(faceHost.compactMode, false);
            verify(Math.abs(faceHost.width - contentArea.width) <= 1.5);

            // Re-enabling a widget in portrait resizes clock to 70% height
            state.toggleWidgetEnabled("weather");
            deskObj.width = 400;
            deskObj.height = 820;
            wait(320);
            compare(faceHost.compactMode, true);
            verify(Math.abs(faceHost.height / contentArea.height - 0.70) < 0.02);
            verify(widgetHost.height > 120);
            verify(widgetHost.y > faceHost.height);

            state.enabledWidgetsJson = '["weather","pomodoro","timer","world","note","progress","system"]';
            state.resetDefaults();
        }

        function test_12_face_migration_and_compact_rails() {
            // One-time v1 -> v2 face migration preserves user selections while adding new faces
            state.enabledFacesJson = '["editorial","analog"]';
            state.knownFacesVersion = 1;
            state.migrateKnownFaces();
            compare(state.knownFacesVersion, 2);
            verify(state.enabledFaces.indexOf("editorial") >= 0);
            verify(state.enabledFaces.indexOf("analog") >= 0);
            compare(state.enabledFaces.indexOf("binary"), -1);
            verify(state.enabledFaces.indexOf("poster_max") >= 0);
            verify(state.enabledFaces.indexOf("ultra_modular") >= 0);
            verify(state.enabledFaces.indexOf("giant_split") >= 0);
            verify(state.enabledFaces.indexOf("chrono_ring") >= 0);

            // Once migrated, user hiding a new face is preserved
            state.toggleFaceEnabled("poster_max");
            state.migrateKnownFaces();
            compare(state.enabledFaces.indexOf("poster_max"), -1);

            // Verify WidgetSlot adapts cleanly in narrow landscape rail and short portrait rail
            var slotComp = Qt.createComponent("../../qml/widgets/WidgetSlot.qml");
            verify(slotComp.status === Component.Ready, slotComp.errorString());
            var slotObj = createTemporaryObject(slotComp, testHarness, {
                width: 205,
                height: 380,
                clockState: state,
                weatherService: weather,
                powerAndSensors: power
            });
            verify(slotObj !== null);
            compare(slotObj.isNarrowRail, true);
            for (var w = 0; w < state.enabledWidgets.length; w++) {
                state.activeWidgetIndex = w;
                wait(20);
            }
            slotObj.width = 390;
            slotObj.height = 195;
            wait(25);
            compare(slotObj.isShortRail, true);
            for (var w2 = 0; w2 < state.enabledWidgets.length; w2++) {
                state.activeWidgetIndex = w2;
                wait(20);
            }

            state.resetDefaults();
        }
    }
}
