const { photoBaseUrl } = require("./config");
const { distanceInMeters } = require("./distance");

function age(birthDate) {
  const born = new Date(birthDate);
  const today = new Date();
  let years = today.getUTCFullYear() - born.getUTCFullYear();
  const beforeBirthday =
    today.getUTCMonth() < born.getUTCMonth() ||
    (today.getUTCMonth() === born.getUTCMonth() && today.getUTCDate() < born.getUTCDate());
  if (beforeBirthday) years -= 1;
  return years;
}

function serializeProfile(user, viewer) {
  return {
    id: user.id,
    firstName: user.firstName,
    lastName: user.lastName,
    email: user.email,
    birthDate: user.birthDate,
    age: age(user.birthDate),
    gender: user.gender,
    pronouns: user.pronouns,
    job: user.job,
    school: user.school,
    height: user.height,
    neighborhood: user.neighborhood,
    distanceMeters: viewer ? distanceInMeters(viewer, user) : null,
    lastActiveAt: user.lastActiveAt,
    photos: user.photos.map((file) => `${photoBaseUrl}/${file}`),
    prompts: user.prompts,
  };
}

const publicCopyHiddenFields = ["lastName", "email", "birthDate", "lastActiveAt"];

function withoutHiddenFields(profile) {
  const trimmed = { ...profile };
  for (const field of publicCopyHiddenFields) delete trimmed[field];
  return trimmed;
}

module.exports = { serializeProfile, withoutHiddenFields };
