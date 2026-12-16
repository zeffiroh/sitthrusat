// Public settings only. Nothing secret belongs in this file.
// Neon Data API URL + Neon Auth URL: Neon console -> your project -> Data API / Auth.
window.STS_NEON_DATA_URL = 'https://ep-aged-cell-bi654k17.apirest.c-5.ap-southeast-1.aws.neon.tech/neondb/rest/v1';   // e.g. https://ep-xxxx.apirest.<region>.aws.neon.tech/neondb/rest/v1
window.STS_NEON_AUTH_URL = 'https://ep-aged-cell-bi654k17.neonauth.c-5.ap-southeast-1.aws.neon.tech/neondb/auth';   // e.g. https://ep-xxxx.neonauth.<region>.aws.neon.tech/neondb/auth

// Your Razorpay Payment Page (Dashboard -> Payment Pages). It must have a required
// field named "student_code". 1 rupee = 1 credit; credits arrive within ~5 minutes.
window.STS_PAYMENT_PAGE_URL = 'https://rzp.io/rzp/aayat-sit-thru-sat';

window.STS_BUSINESS = { name: 'SitThruSAT', gstin: '', address: '' };
// Prices are NOT here: they live in data/catalog.tsv and are enforced inside Neon.
