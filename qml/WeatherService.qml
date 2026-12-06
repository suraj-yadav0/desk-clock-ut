import QtQuick 2.15
import "ClockHelpers.js" as Helpers

Item {
    id: weatherRoot
    required property var clockState

    property bool loading: false
    property string errorText: ""
    property real temperatureC: 0
    property real apparentC: 0
    property real tempMaxC: 0
    property real tempMinC: 0
    property int weatherCode: 0
    property bool isDay: true
    property real windSpeedKmh: 0
    property int humidity: 0
    property var hourlyPreview: []
    property string lastUpdatedText: ""
    property bool hasData: false

    property bool searchingCities: false
    property var cityResults: []
    property int _weatherReqId: 0
    property int _searchReqId: 0

    function formatTemp(celsius) {
        if (clockState.tempUnit === "F") {
            return Math.round(celsius * 9.0 / 5.0 + 32.0) + "°F";
        }
        return Math.round(celsius) + "°C";
    }

    function applyWeatherPayload(data) {
        if (!data || !data.current) return;
        temperatureC = data.current.temperature_2m;
        apparentC = data.current.apparent_temperature !== undefined ? data.current.apparent_temperature : temperatureC;
        weatherCode = data.current.weather_code;
        isDay = data.current.is_day !== 0;
        windSpeedKmh = data.current.wind_speed_10m || 0;
        humidity = data.current.relative_humidity_2m || 0;

        if (data.daily && data.daily.temperature_2m_max && data.daily.temperature_2m_max.length > 0) {
            tempMaxC = data.daily.temperature_2m_max[0];
            tempMinC = data.daily.temperature_2m_min[0];
        }

        var nextHours = [];
        if (data.hourly && data.hourly.time && data.hourly.temperature_2m) {
            var curHourStr = (data.current && data.current.time && data.current.time.length >= 13) ? data.current.time.slice(0, 13) : "";
            var startIndex = 0;
            if (curHourStr !== "") {
                for (var idx = 0; idx < data.hourly.time.length; idx++) {
                    if (data.hourly.time[idx].slice(0, 13) === curHourStr) {
                        startIndex = idx + 1;
                        break;
                    }
                }
            } else {
                startIndex = Math.min(clockState.now.getHours() + 1, Math.max(0, data.hourly.time.length - 4));
            }
            if (startIndex > data.hourly.time.length - 4) {
                startIndex = Math.max(0, data.hourly.time.length - 4);
            }
            for (var i = startIndex; i < Math.min(startIndex + 4, data.hourly.time.length); i++) {
                var iso = data.hourly.time[i];
                var hh = iso && iso.length >= 16 ? iso.slice(11, 16) : "";
                nextHours.push({
                    timeLabel: hh,
                    tempC: data.hourly.temperature_2m[i],
                    code: data.hourly.weather_code ? data.hourly.weather_code[i] : weatherCode
                });
            }
        }
        hourlyPreview = nextHours;
        hasData = true;
        errorText = "";
        lastUpdatedText = Helpers.pad2(clockState.now.getHours()) + ":" + Helpers.pad2(clockState.now.getMinutes());
    }

    function fetchWeather() {
        var reqId = ++_weatherReqId;
        loading = true;
        errorText = "";
        var url = "https://api.open-meteo.com/v1/forecast?latitude=" +
            encodeURIComponent(clockState.weatherLat) +
            "&longitude=" + encodeURIComponent(clockState.weatherLon) +
            "&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m" +
            "&hourly=temperature_2m,weather_code&daily=temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=1";

        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || reqId !== weatherRoot._weatherReqId) return;
            loading = false;
            if (xhr.status === 200) {
                try {
                    var parsed = JSON.parse(xhr.responseText);
                    applyWeatherPayload(parsed);
                    clockState.weatherCacheJson = xhr.responseText;
                } catch (e) {
                    errorText = "Invalid weather response";
                }
            } else {
                errorText = hasData ? "Offline (cached)" : "Weather unavailable";
            }
        };
        xhr.open("GET", url);
        xhr.send();
    }

    function searchCity(query) {
        var trimmed = (query || "").trim();
        if (trimmed.length < 2) {
            cityResults = [];
            searchingCities = false;
            return;
        }
        var reqId = ++_searchReqId;
        searchingCities = true;
        var url = "https://geocoding-api.open-meteo.com/v1/search?name=" + encodeURIComponent(trimmed) + "&count=6&language=en&format=json";
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || reqId !== weatherRoot._searchReqId) return;
            searchingCities = false;
            if (xhr.status === 200) {
                try {
                    var data = JSON.parse(xhr.responseText);
                    cityResults = data.results || [];
                } catch (e) {
                    cityResults = [];
                }
            } else {
                cityResults = [];
            }
        };
        xhr.open("GET", url);
        xhr.send();
    }

    function selectCity(name, lat, lon) {
        clockState.weatherCity = name;
        clockState.weatherLat = lat;
        clockState.weatherLon = lon;
        cityResults = [];
        fetchWeather();
    }

    Timer {
        interval: 1800000
        repeat: true
        running: Qt.application.active && clockState.enabledWidgets.indexOf("weather") >= 0
        onTriggered: weatherRoot.fetchWeather()
    }

    Component.onCompleted: {
        if (clockState.weatherCacheJson) {
            try {
                applyWeatherPayload(JSON.parse(clockState.weatherCacheJson));
            } catch (e) {}
        }
        fetchWeather();
    }
}
