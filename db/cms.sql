-- In-site content editor (tutor-content.html). Idempotent; run once in the Neon SQL editor.
-- Rows here override/extend the git TSVs by id. The site merges them at runtime, so edits
-- are live immediately for signed-in users; the deploy also bakes them into the static files.
-- Reads follow the same access as the encrypted packs: free = any signed-in user,
-- otherwise only someone with has_access(pack) (or the tutor). Writes: tutor only.
CREATE TABLE IF NOT EXISTS cms_content (
  kind       TEXT NOT NULL CHECK (kind IN ('lecture','question')),
  id         TEXT NOT NULL,
  access     TEXT NOT NULL CHECK (access IN ('free','members','paid')),
  pack       TEXT,                     -- catalog id that unlocks it: lectures-members | qb-<domain>
  data       JSONB NOT NULL,           -- the TSV row as an object
  hidden     BOOLEAN NOT NULL DEFAULT false,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (kind, id),
  CHECK (access = 'free' OR pack IS NOT NULL)
);
ALTER TABLE cms_content ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS cms_read ON cms_content;
CREATE POLICY cms_read ON cms_content FOR SELECT TO authenticated USING (access = 'free' OR is_tutor() OR has_access(pack));
DROP POLICY IF EXISTS cms_write ON cms_content;
CREATE POLICY cms_write ON cms_content FOR ALL TO authenticated USING (is_tutor()) WITH CHECK (is_tutor());
REVOKE ALL ON cms_content FROM anonymous, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON cms_content TO authenticated;
