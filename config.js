// Public settings only. Nothing secret belongs in this file.
// Neon Data API URL + Neon Auth URL: Neon console -> your project -> Data API / Auth.
window.STS_NEON_DATA_URL = 'https://ep-aged-cell-bi654k17.apirest.c-5.ap-southeast-1.aws.neon.tech/neondb/rest/v1';   // e.g. https://ep-xxxx.apirest.<region>.aws.neon.tech/neondb/rest/v1
window.STS_NEON_AUTH_URL = 'https://ep-aged-cell-bi654k17.neonauth.c-5.ap-southeast-1.aws.neon.tech/neondb/auth';   // e.g. https://ep-xxxx.neonauth.<region>.aws.neon.tech/neondb/auth

// Your Razorpay Payment Page (Dashboard -> Payment Pages). It must have a required
// field named "student_code". 1 rupee = 1 credit; credits arrive within ~5 minutes.
window.STS_PAYMENT_PAGE_URL = 'https://rzp.io/rzp/aayat-sit-thru-sat';

window.STS_BUSINESS = { name: 'SitThruSAT', gstin: '', address: '' };
// Your tutor card on the homepage. It stays hidden until `name` is filled in.
//   photo: a file in icons/ or data/, e.g. 'icons/tutor.jpg'      points: short facts, e.g. 'Taught 40+ students'
//   whatsapp: digits with country code, e.g. '919876543210' (this is public once published)
//   The 60-second intro video comes from Blano (lecture "Meet your tutor") as soon as it is published there.
window.STS_TUTOR = { name: '', photo: '', headline: '', bio: '', points: [], whatsapp: '' };

// Prices are NOT here: they live in data/catalog.tsv and are enforced inside Neon.
