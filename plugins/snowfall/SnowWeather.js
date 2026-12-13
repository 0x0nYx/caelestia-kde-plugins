.pragma library

function showSnow(weatherOnly, hasWeather, weatherCode) {
    return !weatherOnly || (hasWeather && [71, 73, 75, 77, 85, 86].includes(weatherCode));
}
