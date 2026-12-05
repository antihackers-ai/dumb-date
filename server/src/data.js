// Every person here is made up. Coordinates sit around Null Island (0, 0) in the Gulf of Guinea, so no distance points at a real home.
const DEMO_PASSWORD = "swipe-less-123";

const neighborhoods = {
  "Null Harbor": { latitude: 0.00412, longitude: 0.00377 },
  "Lorem Heights": { latitude: 0.02931, longitude: -0.01164 },
  "Ipsum Park": { latitude: -0.01873, longitude: 0.02215 },
  "Placeholder Quay": { latitude: 0.03558, longitude: 0.03102 },
  "Fixture Flats": { latitude: -0.04127, longitude: -0.02649 },
  "Sandbox Row": { latitude: 0.01266, longitude: -0.04418 },
};

const seedProfiles = [
  {
    firstName: "Ivy", lastName: "Sandbox", gender: "woman", birthDate: "1996-03-14", neighborhood: "Null Harbor",
    job: "Product designer", school: "Lorem State", height: "5'7\"", pronouns: "she/her",
    look: "a woman in her late 20s with shoulder-length dark wavy hair, warm olive skin, wearing a cream knit sweater",
    scenes: ["laughing at a sunlit cafe window seat", "walking a quiet harbor boardwalk at golden hour", "holding a film camera on a rooftop at dusk"],
    prompts: [
      { prompt: "A shower thought I recently had", answer: "Every houseplant I own is a slow-motion hostage situation." },
      { prompt: "My simple pleasures", answer: "Oat flat white, a new sketchbook, the first warm evening of spring." },
      { prompt: "I'll fall for you if", answer: "You have a strong opinion about fonts and you're nice to waiters." },
    ],
  },
  {
    firstName: "Marcus", lastName: "Mockford", gender: "man", birthDate: "1993-08-02", neighborhood: "Lorem Heights",
    job: "Line cook", school: "Ipsum Culinary", height: "6'0\"", pronouns: "he/him",
    look: "a man in his early 30s with a close-cropped fade, deep brown skin, short beard, wearing a charcoal overshirt",
    scenes: ["plating food in a warm restaurant kitchen", "on a bike at a city crosswalk in morning light", "sitting on stone steps with an espresso"],
    prompts: [
      { prompt: "Typical Sunday", answer: "Farmers market at 8, cook way too much, nap, regret nothing." },
      { prompt: "The way to win me over is", answer: "Let me make you dinner and actually tell me if it's too salty." },
      { prompt: "My most irrational fear", answer: "Running out of olive oil mid-recipe." },
    ],
  },
  {
    firstName: "Noor", lastName: "Placeholder", gender: "woman", birthDate: "1998-11-21", neighborhood: "Ipsum Park",
    job: "Marine biologist", school: "Null Harbor University", height: "5'4\"", pronouns: "she/her",
    look: "a woman in her mid 20s with long straight black hair, light brown skin, wearing a rust linen shirt",
    scenes: ["on a boat deck with sea spray behind her", "reading in a sunlit park under a tree", "at a bustling night market holding street food"],
    prompts: [
      { prompt: "Two truths and a lie", answer: "I've held an octopus. I can't swim. I once got a fish named after me." },
      { prompt: "I geek out on", answer: "Tide pools. Ask me about nudibranchs at your own risk." },
      { prompt: "Together, we could", answer: "Find the best fish tacos in the city and rank them in a spreadsheet." },
    ],
  },
  {
    firstName: "Theo", lastName: "Fixture", gender: "man", birthDate: "1995-01-09", neighborhood: "Placeholder Quay",
    job: "Architect", school: "Lorem Institute", height: "5'11\"", pronouns: "he/him",
    look: "a man in his early 30s with tousled light brown hair, fair skin with freckles, wearing a navy crewneck",
    scenes: ["sketching at a drafting table in a bright studio", "hiking a ridge trail with mountains behind", "laughing at a dinner party with string lights"],
    prompts: [
      { prompt: "My love language is", answer: "Sending you a photo of a door I think you'd like." },
      { prompt: "Dating me is like", answer: "A good building. Solid foundation, a few quirky windows." },
      { prompt: "I'm looking for", answer: "Someone who wants to get lost in a new city on purpose." },
    ],
  },
  {
    firstName: "Priya", lastName: "Stubbs", gender: "woman", birthDate: "1994-06-30", neighborhood: "Fixture Flats",
    job: "ER nurse", school: "Ipsum Medical", height: "5'5\"", pronouns: "she/her",
    look: "a woman in her early 30s with a long dark braid, medium brown skin, wearing a sage green jacket",
    scenes: ["at a climbing gym chalking her hands", "on a picnic blanket by a lake", "dancing at a friend's wedding in evening light"],
    prompts: [
      { prompt: "Green flags I look for", answer: "Texts back. Calls their mom. Owns a real pan." },
      { prompt: "After work you can find me", answer: "At the climbing gym, then horizontal for twelve hours." },
      { prompt: "Unusual skills", answer: "I can sleep anywhere, in any position, in under a minute." },
    ],
  },
  {
    firstName: "Jonah", lastName: "Lorem", gender: "man", birthDate: "1997-04-18", neighborhood: "Sandbox Row",
    job: "Music teacher", school: "Placeholder Conservatory", height: "5'10\"", pronouns: "he/him",
    look: "a man in his late 20s with curly black hair, tan skin, wearing a vintage corduroy jacket",
    scenes: ["playing an upright piano in a warm living room", "at a record store flipping through vinyl", "on a ferry deck in the wind"],
    prompts: [
      { prompt: "The best way to ask me out is", answer: "Invite me to a terrible open mic. I'll bring snacks." },
      { prompt: "I'm convinced that", answer: "Every song is better at 0.9x speed on a rainy day." },
      { prompt: "Let's debate this topic", answer: "Breakfast for dinner is a personality trait." },
    ],
  },
  {
    firstName: "Sasha", lastName: "Testwell", gender: "woman", birthDate: "1992-12-05", neighborhood: "Lorem Heights",
    job: "Founder, tiny ceramics studio", school: "Fixture College of Art", height: "5'8\"", pronouns: "she/they",
    look: "a person in their early 30s with a platinum blonde buzz cut, pale skin, wearing an oversized denim shirt",
    scenes: ["throwing a pot on a wheel in a clay studio", "on a sunny balcony with plants", "at a gallery opening holding a glass of water"],
    prompts: [
      { prompt: "I want someone who", answer: "Will sit in a studio with me while I break a third mug in a row." },
      { prompt: "My biggest date fail", answer: "Fell into a fountain. Fully. They still texted me." },
      { prompt: "I bet you can't", answer: "Beat me at pétanque. Many have tried." },
    ],
  },
  {
    firstName: "Rowan", lastName: "Mockwell", gender: "man", birthDate: "1991-09-27", neighborhood: "Ipsum Park",
    job: "Carpenter", school: "Null Harbor Trades", height: "6'2\"", pronouns: "he/him",
    look: "a man in his mid 30s with shoulder-length auburn hair tied back, fair skin, wearing a flannel shirt",
    scenes: ["in a woodshop sanding a table", "by a campfire at a lakeside cabin", "walking a dog on a foggy beach"],
    prompts: [
      { prompt: "Most spontaneous thing I've done", answer: "Drove six hours for a pie I saw on a postcard. Worth it." },
      { prompt: "I'm weirdly attracted to", answer: "People who label their spice jars." },
      { prompt: "This year, I really want to", answer: "Build a canoe. Then, ideally, not sink it." },
    ],
  },
  {
    firstName: "Mei", lastName: "Dummyfield", gender: "woman", birthDate: "1999-02-11", neighborhood: "Placeholder Quay",
    job: "Data journalist", school: "Lorem State", height: "5'3\"", pronouns: "she/her",
    look: "a woman in her mid 20s with a sleek black bob with bangs, light skin, wearing a camel trench coat",
    scenes: ["at a bookstore cafe writing in a paper notebook beside a cup of tea", "on a rainy street under a clear umbrella with neon reflections", "at a farmers market holding flowers"],
    prompts: [
      { prompt: "A random fact I love", answer: "Wombats make cube-shaped poop. I have charts." },
      { prompt: "Typical Sunday", answer: "Crossword in pen, dumplings, long walk with a podcast." },
      { prompt: "We'll get along if", answer: "You'll split dessert and also let me have most of it." },
    ],
  },
  {
    firstName: "Dev", lastName: "Stubington", gender: "man", birthDate: "1996-07-22", neighborhood: "Null Harbor",
    job: "Physical therapist", school: "Ipsum Medical", height: "5'9\"", pronouns: "he/him",
    look: "a man in his late 20s with short wavy black hair, brown skin, clean shaven, wearing a white tee and open shirt",
    scenes: ["running along a waterfront path at sunrise", "cooking with friends in a bright kitchen", "on a basketball court at golden hour"],
    prompts: [
      { prompt: "My golden rule", answer: "Stretch before, hydrate after, apologize quickly." },
      { prompt: "I recently discovered that", answer: "I'm a karaoke person. A very committed karaoke person." },
      { prompt: "Looking for", answer: "Long walks that accidentally become long dinners." },
    ],
  },
  {
    firstName: "Hazel", lastName: "Fakeley", gender: "woman", birthDate: "1990-10-03", neighborhood: "Sandbox Row",
    job: "Landscape gardener", school: "Fixture College", height: "5'6\"", pronouns: "she/her",
    look: "a woman in her mid 30s with curly copper-red hair, fair freckled skin, wearing a mustard cardigan",
    scenes: ["in a glass greenhouse surrounded by plants", "cycling a country lane in summer", "laughing on a wooden porch with a mug of tea"],
    prompts: [
      { prompt: "I'll know it's time to delete this app when", answer: "Someone helps me repot the monstera without complaining." },
      { prompt: "My cry-in-the-car song is", answer: "Anything with a key change. I'm not proud." },
      { prompt: "Give me travel tips for", answer: "Anywhere with good botanical gardens and cheap bread." },
    ],
  },
  {
    firstName: "Kofi", lastName: "Samplewood", gender: "man", birthDate: "1994-05-16", neighborhood: "Fixture Flats",
    job: "Film editor", school: "Placeholder Film School", height: "6'1\"", pronouns: "he/him",
    look: "a man in his early 30s with short twists, dark skin, wearing a black turtleneck and round tortoiseshell glasses",
    scenes: ["at an editing desk lit by warm monitor glow", "outside an old cinema with a blank marquee at night", "on a sunny street corner holding a bouquet"],
    prompts: [
      { prompt: "Change my mind about", answer: "The second movie in every trilogy is the best one." },
      { prompt: "My ideal first date", answer: "Matinee, then arguing about the ending over noodles." },
      { prompt: "I'm known for", answer: "Making a 30-second recap video of every group trip." },
    ],
  },
  {
    firstName: "Amara", lastName: "Mockley", gender: "woman", birthDate: "1997-09-08", neighborhood: "Placeholder Quay",
    job: "Florist", school: "Lorem State", height: "5'9\"", pronouns: "she/her",
    look: "a woman in her late 20s with long box braids, dark brown skin, gold hoop earrings, wearing a white linen shirt",
    scenes: ["arranging flowers in a sunlit flower shop", "at a beach at sunset with wind in her braids", "at a dinner table with friends, mid-laugh"],
    prompts: [
      { prompt: "My simple pleasures", answer: "Ranunculus season, cold brew, a long bath with a terrible novel." },
      { prompt: "I'm looking for", answer: "Someone who sends voice notes and means them." },
      { prompt: "The key to my heart is", answer: "Remembering my favorite flower. Hint: not roses." },
    ],
  },
  {
    firstName: "Felix", lastName: "Dryrun", gender: "man", birthDate: "1995-02-24", neighborhood: "Null Harbor",
    job: "Pastry chef", school: "Ipsum Culinary", height: "5'10\"", pronouns: "he/him",
    look: "a man in his early 30s with short blond hair and light stubble, fair skin, wearing a rolled-sleeve chambray shirt",
    scenes: ["dusting flour over bread dough in a bakery at dawn", "sitting on a harbor wall eating a pastry", "browsing a flea market on a sunny morning"],
    prompts: [
      { prompt: "Two truths and a lie", answer: "I've made 400 croissants in a day. I hate chocolate. I can juggle." },
      { prompt: "Typical Sunday", answer: "Up at 4, done by noon, asleep on the couch by 3." },
      { prompt: "We'll get along if", answer: "You'll taste-test everything and lie to me kindly." },
    ],
  },
  {
    firstName: "Yuki", lastName: "Fixtureton", gender: "woman", birthDate: "1998-04-02", neighborhood: "Lorem Heights",
    job: "Illustrator", school: "Fixture College of Art", height: "5'2\"", pronouns: "she/her",
    look: "a woman in her mid 20s with a long black ponytail and light skin, wearing an oversized striped sweater",
    scenes: ["drawing in a sketchbook at a sunny window desk", "on a city rooftop at sunset with friends", "in a cozy bookstore aisle holding a picture book"],
    prompts: [
      { prompt: "A shower thought I recently had", answer: "Pigeons are just city doves with worse PR." },
      { prompt: "I geek out on", answer: "Picture books, ink pens, and very small dogs." },
      { prompt: "Let's make sure we're on the same page about", answer: "Splitting appetizers. All of them." },
    ],
  },
  {
    firstName: "Mateo", lastName: "Stubbsfield", gender: "man", birthDate: "1992-11-12", neighborhood: "Ipsum Park",
    job: "Airline pilot", school: "Null Harbor Aviation", height: "6'0\"", pronouns: "he/him",
    look: "a man in his mid 30s with dark wavy hair, olive skin, a neat short beard, wearing a navy knit polo",
    scenes: ["on a sunny cafe terrace with an espresso", "hiking a coastal cliff path above the sea", "cooking pasta at home in a warm kitchen"],
    prompts: [
      { prompt: "My most irrational fear", answer: "Rollercoasters. Yes, really. Yes, I fly planes." },
      { prompt: "Best travel story", answer: "Missed a connection, ended up at a stranger's wedding. Danced till 2." },
      { prompt: "I'll fall for you if", answer: "You pick the window seat and still let me look out." },
    ],
  },
];

function seededRandom(seed) {
  let state = seed;
  return () => {
    state = (state * 1664525 + 1013904223) % 4294967296;
    return state / 4294967296;
  };
}

const random = seededRandom(20270101);

const users = seedProfiles.map((profile, index) => {
  const center = neighborhoods[profile.neighborhood];
  const slug = profile.firstName.toLowerCase();
  return {
    id: 1000 + index + 1,
    firstName: profile.firstName,
    lastName: profile.lastName,
    email: `${slug}.${profile.lastName.toLowerCase()}@example.com`,
    password: DEMO_PASSWORD,
    birthDate: profile.birthDate,
    gender: profile.gender,
    pronouns: profile.pronouns,
    job: profile.job,
    school: profile.school,
    height: profile.height,
    neighborhood: profile.neighborhood,
    latitude: Number((center.latitude + (random() - 0.5) * 0.012).toFixed(6)),
    longitude: Number((center.longitude + (random() - 0.5) * 0.012).toFixed(6)),
    photos: [1, 2, 3].map((number) => `${slug}-${number}.jpg`),
    prompts: profile.prompts,
    look: profile.look,
    scenes: profile.scenes,
    plan: "free",
    preferences: { minimumAge: 26, maximumAge: 38, maximumDistanceKilometers: 10, interestedIn: "everyone", paused: false },
    notifications: { newMatches: true, messages: true, likes: true, productNews: false },
    lastActiveAt: new Date(Date.UTC(2026, 11, 3, 8 + index, (index * 7) % 60)).toISOString(),
  };
});

const demoAccountIds = [1001, 1002, 1003];

const likes = new Set();
const passes = new Set();
const blocks = new Set();
const messages = [];
const reports = [];
const likeNotes = new Map();

function key(fromId, toId) {
  return `${fromId}:${toId}`;
}

function seedInteractions() {
  for (const user of users) {
    for (const demoId of demoAccountIds) {
      if (user.id !== demoId && user.id % 2 === 0) likes.add(key(user.id, demoId));
    }
  }
  const seededMatches = [
    [1001, 1004],
    [1001, 1006],
    [1001, 1010],
    [1001, 1011],
    [1001, 1012],
    [1001, 1013],
    [1001, 1016],
    [1002, 1003],
    [1002, 1005],
  ];
  for (const [first, second] of seededMatches) {
    likes.add(key(first, second));
    likes.add(key(second, first));
  }
  for (const admirerId of [1005, 1009, 1015]) likes.add(key(admirerId, 1001));
  likeNotes.set(key(1002, 1001), { item: "prompt:0", comment: "Mine is a fern named Gerald. He's thriving, I'm not." });
  likeNotes.set(key(1009, 1001), { item: "prompt:2", comment: "Strong opinion: rounded fonts are a cry for help." });
  likeNotes.set(key(1014, 1001), { item: "photo:0", comment: "That window seat looks like it serves a great flat white." });
  likeNotes.set(key(1005, 1001), { item: "photo:2", comment: "" });
  // Rowan blocked Ivy, so the block bypass has something to show.
  likes.add(key(1001, 1008));
  likes.add(key(1008, 1001));
  blocks.add(key(1008, 1001));

  const conversation = (fromId, toId, text, minutesAgo) =>
    messages.push({
      id: messages.length + 1,
      fromId,
      toId,
      text,
      sentAt: new Date(Date.UTC(2026, 11, 4, 18, 0) - minutesAgo * 60000).toISOString(),
    });
  conversation(1004, 1001, "Okay, I need to know which door you'd send me first.", 240);
  conversation(1001, 1004, "Blue one, brass knocker, slightly crooked. You'd love it.", 232);
  conversation(1004, 1001, "Crooked is the best kind. Coffee Thursday?", 225);
  conversation(1001, 1004, "Only if we walk past the crooked door on the way.", 30);
  conversation(1006, 1001, "Terrible open mic, Friday at 8. I'm bringing pretzels.", 600);
  conversation(1001, 1006, "I'll bring the moral support and earplugs.", 590);
  conversation(1010, 1001, "Settle this: is breakfast for dinner a personality?", 1500);
  conversation(1001, 1011, "Your monstera prompt is the most relatable thing I've read all week.", 2900);
  conversation(1011, 1001, "It's 40% of my personality. The other 60% is bread.", 2880);
  conversation(1008, 1001, "Pie road trip this weekend?", 4000);
  conversation(1003, 1002, "How salty is too salty, chef?", 90);
  conversation(1002, 1003, "Come find out. Fish tacos on me.", 80);
}

seedInteractions();

module.exports = { users, likes, passes, blocks, messages, reports, likeNotes, key, demoAccountIds, DEMO_PASSWORD, neighborhoods };
