const EARTH_RADIUS_METERS = 6371008.8;

function toRadians(degrees) {
  return (degrees * Math.PI) / 180;
}

function distanceInMeters(from, to) {
  const latitudeDelta = toRadians(to.latitude - from.latitude);
  const longitudeDelta = toRadians(to.longitude - from.longitude);
  const haversine =
    Math.sin(latitudeDelta / 2) ** 2 +
    Math.cos(toRadians(from.latitude)) * Math.cos(toRadians(to.latitude)) * Math.sin(longitudeDelta / 2) ** 2;
  const meters = 2 * EARTH_RADIUS_METERS * Math.asin(Math.sqrt(haversine));
  return Math.round(meters * 100) / 100;
}

module.exports = { distanceInMeters };
