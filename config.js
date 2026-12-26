// Public settings only. Nothing secret belongs in this file.
// Neon Data API URL + Neon Auth URL: Neon console -> your project -> Data API / Auth.
window.STS_NEON_DATA_URL = 'https://ep-aged-cell-bi654k17.apirest.c-5.ap-southeast-1.aws.neon.tech/neondb/rest/v1';   // e.g. https://ep-xxxx.apirest.<region>.aws.neon.tech/neondb/rest/v1
window.STS_NEON_AUTH_URL = 'https://ep-aged-cell-bi654k17.neonauth.c-5.ap-southeast-1.aws.neon.tech/neondb/auth';   // e.g. https://ep-xxxx.neonauth.<region>.aws.neon.tech/neondb/auth

// Your Razorpay Payment Page (Dashboard -> Payment Pages). It must have a required
// field named "student_code". 1 rupee = 1 credit; credits arrive via cloudflare/razorpay-webhook.js.
window.STS_PAYMENT_PAGE_URL = 'https://rzp.io/rzp/aayat-sit-thru-sat';

window.STS_BUSINESS = { name: 'SitThruSAT', gstin: '', address: '' };
// Your tutor card on the homepage. It stays hidden until `name` is filled in.
//   photo: a file in icons/ or data/, e.g. 'icons/tutor.jpg'      points: short facts, e.g. 'Taught 40+ students'
//   whatsapp: digits with country code, e.g. '919876543210' (this is public once published)
//   The 60-second intro video comes from Blano (lecture "Meet your tutor") as soon as it is published there.
//   email, instagram, youtube: buttons appear once filled in (instagram/youtube: full https:// links)
window.STS_TUTOR = {
  name: 'Aayat Mahnoor',
  photo: 'icons/me.png',
  headline: 'Math teacher, biocomputational analyst, puzzle person',
  bio: "I teach for intuition: why a method works, not just which formula to use. I also run research-style workshops that build real skills and lead into thesis work and scholarships. I love a good puzzle, and that's how I teach SAT Math.",
  points: ['5 years of teaching', 'Works as a biocomputational analyst', 'Runs research and skill-building workshops, through to thesis and scholarships'],
  email: '',
  whatsapp: '918018479914',
  instagram: '',
  youtube: '',
};

// Prices are NOT here: they live in data/catalog.tsv and are enforced inside Neon.
