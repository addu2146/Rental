BEGIN;

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS universities (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  city TEXT NOT NULL,
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO universities (id, name, city, latitude, longitude)
VALUES
  ('ku', 'University of Kashmir', 'Srinagar', 34.1261, 74.8362),
  ('iust', 'Islamic University of Science and Technology', 'Awantipora', 33.9252, 75.0154),
  ('nit_sgr', 'NIT Srinagar', 'Srinagar', 34.1250, 74.8376)
ON CONFLICT (id) DO NOTHING;

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
  phone VARCHAR(20) UNIQUE NOT NULL,
  name VARCHAR(100),
  email VARCHAR(120),
  role VARCHAR(20) NOT NULL DEFAULT 'student' CHECK (role IN ('student', 'owner', 'admin')),
  university_id TEXT REFERENCES universities (id),
  verified BOOLEAN NOT NULL DEFAULT FALSE,
  profile_image_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS owner_verifications (
  user_id UUID PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
  id_doc_url TEXT,
  status VARCHAR(20) NOT NULL DEFAULT 'notSubmitted'
    CHECK (status IN ('notSubmitted', 'pending', 'approved', 'rejected')),
  reviewed_by UUID REFERENCES users (id),
  review_note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS properties (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  owner_id UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  title VARCHAR(200) NOT NULL,
  description TEXT NOT NULL,
  price INTEGER NOT NULL CHECK (price > 0),
  deposit INTEGER,
  address TEXT NOT NULL,
  district VARCHAR(80) NOT NULL,
  lat DOUBLE PRECISION NOT NULL,
  lng DOUBLE PRECISION NOT NULL,
  room_type VARCHAR(20) NOT NULL CHECK (room_type IN ('single', 'shared', 'hostel', 'full-house')),
  capacity INTEGER NOT NULL DEFAULT 1,
  amenities TEXT[] NOT NULL DEFAULT '{}',
  available BOOLEAN NOT NULL DEFAULT TRUE,
  approved BOOLEAN NOT NULL DEFAULT FALSE,
  featured_until TIMESTAMPTZ,
  views INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS property_images (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id UUID NOT NULL REFERENCES properties (id) ON DELETE CASCADE,
  image_url TEXT NOT NULL,
  display_order INTEGER NOT NULL DEFAULT 0,
  uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS property_university_distances (
  property_id UUID NOT NULL REFERENCES properties (id) ON DELETE CASCADE,
  university_id TEXT NOT NULL REFERENCES universities (id) ON DELETE CASCADE,
  distance_meters INTEGER NOT NULL CHECK (distance_meters >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (property_id, university_id)
);

CREATE TABLE IF NOT EXISTS inquiries (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id UUID NOT NULL REFERENCES properties (id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  message TEXT,
  status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'replied', 'closed')),
  owner_reply TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS wishlists (
  user_id UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  property_id UUID NOT NULL REFERENCES properties (id) ON DELETE CASCADE,
  added_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (user_id, property_id)
);

CREATE TABLE IF NOT EXISTS featured_payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  property_id UUID NOT NULL REFERENCES properties (id) ON DELETE CASCADE,
  owner_id UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  amount_paise INTEGER NOT NULL CHECK (amount_paise > 0),
  razorpay_order_id TEXT UNIQUE,
  razorpay_payment_id TEXT UNIQUE,
  status VARCHAR(20) NOT NULL DEFAULT 'created' CHECK (status IN ('created', 'paid', 'failed', 'expired')),
  valid_until TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS notification_events (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  event_type TEXT NOT NULL,
  payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  status VARCHAR(20) NOT NULL DEFAULT 'queued',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS user_push_tokens (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL UNIQUE REFERENCES users (id) ON DELETE CASCADE,
  fcm_token TEXT UNIQUE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_properties_owner_id ON properties (owner_id);
CREATE INDEX IF NOT EXISTS idx_properties_approved_available ON properties (approved, available);
CREATE INDEX IF NOT EXISTS idx_properties_price ON properties (price);
CREATE INDEX IF NOT EXISTS idx_property_dist_uni ON property_university_distances (university_id, distance_meters);

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION is_admin(user_id UUID DEFAULT auth.uid())
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (SELECT 1 FROM users u WHERE u.id = user_id AND u.role = 'admin');
$$;

CREATE OR REPLACE FUNCTION increment_property_views(property_id UUID)
RETURNS VOID
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  UPDATE properties SET views = views + 1 WHERE id = property_id;
$$;

CREATE OR REPLACE FUNCTION search_properties(
  min_price INTEGER DEFAULT NULL,
  max_price INTEGER DEFAULT NULL,
  room_type_filter TEXT DEFAULT NULL,
  district_filter TEXT DEFAULT NULL,
  university_filter TEXT DEFAULT NULL,
  max_distance_m INTEGER DEFAULT NULL,
  amenities_filter TEXT[] DEFAULT NULL
)
RETURNS SETOF JSONB
LANGUAGE sql
STABLE
SET search_path = public
AS $$
  SELECT jsonb_build_object(
    'id', p.id,
    'owner_id', p.owner_id,
    'title', p.title,
    'description', p.description,
    'price', p.price,
    'deposit', p.deposit,
    'address', p.address,
    'district', p.district,
    'lat', p.lat,
    'lng', p.lng,
    'room_type', p.room_type,
    'capacity', p.capacity,
    'amenities', p.amenities,
    'available', p.available,
    'approved', p.approved,
    'featured_until', p.featured_until,
    'views', p.views,
    'created_at', p.created_at,
    'updated_at', p.updated_at,
    'property_images', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('image_url', pi.image_url, 'display_order', pi.display_order) ORDER BY pi.display_order)
      FROM property_images pi
      WHERE pi.property_id = p.id
    ), '[]'::jsonb),
    'property_university_distances', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('university_id', pud.university_id, 'distance_meters', pud.distance_meters))
      FROM property_university_distances pud
      WHERE pud.property_id = p.id
    ), '[]'::jsonb)
  )
  FROM properties p
  WHERE p.approved = TRUE
    AND p.available = TRUE
    AND (min_price IS NULL OR p.price >= min_price)
    AND (max_price IS NULL OR p.price <= max_price)
    AND (room_type_filter IS NULL OR p.room_type = room_type_filter)
    AND (district_filter IS NULL OR p.district = district_filter)
    AND (amenities_filter IS NULL OR cardinality(amenities_filter) = 0 OR p.amenities @> amenities_filter)
    AND (
      university_filter IS NULL
      OR EXISTS (
        SELECT 1
        FROM property_university_distances pud2
        WHERE pud2.property_id = p.id
          AND pud2.university_id = university_filter
          AND (max_distance_m IS NULL OR pud2.distance_meters <= max_distance_m)
      )
    )
  ORDER BY p.featured_until DESC NULLS LAST, p.created_at DESC;
$$;

CREATE OR REPLACE FUNCTION create_property_with_images(
  property_data JSONB,
  image_urls TEXT[],
  distances JSONB
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  new_property_id UUID;
  img TEXT;
  distance_row JSONB;
  display_idx INTEGER := 0;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Authentication required'; END IF;
  IF (property_data ->> 'owner_id')::UUID <> auth.uid() AND NOT is_admin(auth.uid()) THEN
    RAISE EXCEPTION 'Not allowed';
  END IF;

  INSERT INTO properties (
    owner_id, title, description, price, deposit, address, district, lat, lng,
    room_type, capacity, amenities, available, approved
  ) VALUES (
    (property_data ->> 'owner_id')::UUID,
    property_data ->> 'title',
    COALESCE(property_data ->> 'description', ''),
    (property_data ->> 'price')::INTEGER,
    NULLIF(property_data ->> 'deposit', '')::INTEGER,
    property_data ->> 'address',
    property_data ->> 'district',
    (property_data ->> 'lat')::DOUBLE PRECISION,
    (property_data ->> 'lng')::DOUBLE PRECISION,
    property_data ->> 'room_type',
    COALESCE((property_data ->> 'capacity')::INTEGER, 1),
    COALESCE(ARRAY(SELECT jsonb_array_elements_text(property_data -> 'amenities')), '{}'),
    COALESCE((property_data ->> 'available')::BOOLEAN, TRUE),
    COALESCE((property_data ->> 'approved')::BOOLEAN, FALSE)
  )
  RETURNING id INTO new_property_id;

  IF image_urls IS NOT NULL THEN
    FOREACH img IN ARRAY image_urls LOOP
      INSERT INTO property_images (property_id, image_url, display_order)
      VALUES (new_property_id, img, display_idx);
      display_idx := display_idx + 1;
    END LOOP;
  END IF;

  IF distances IS NOT NULL THEN
    FOR distance_row IN SELECT * FROM jsonb_array_elements(distances)
    LOOP
      INSERT INTO property_university_distances (property_id, university_id, distance_meters)
      VALUES (new_property_id, distance_row ->> 'university_id', (distance_row ->> 'distance_meters')::INTEGER)
      ON CONFLICT (property_id, university_id)
      DO UPDATE SET distance_meters = EXCLUDED.distance_meters;
    END LOOP;
  END IF;

  RETURN new_property_id;
END;
$$;

CREATE OR REPLACE FUNCTION update_inquiry_status(
  inquiry_id UUID,
  next_status TEXT,
  reply_text TEXT DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  linked_owner UUID;
BEGIN
  IF next_status NOT IN ('pending', 'replied', 'closed') THEN
    RAISE EXCEPTION 'Invalid inquiry status';
  END IF;

  SELECT p.owner_id INTO linked_owner
  FROM inquiries i
  JOIN properties p ON p.id = i.property_id
  WHERE i.id = inquiry_id;

  IF linked_owner IS NULL THEN RAISE EXCEPTION 'Inquiry not found'; END IF;
  IF auth.uid() IS NULL OR (auth.uid() <> linked_owner AND NOT is_admin(auth.uid())) THEN
    RAISE EXCEPTION 'Not allowed';
  END IF;

  UPDATE inquiries
  SET status = next_status,
      owner_reply = COALESCE(reply_text, owner_reply),
      updated_at = NOW()
  WHERE id = inquiry_id;
END;
$$;

ALTER TABLE universities ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE owner_verifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE properties ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_university_distances ENABLE ROW LEVEL SECURITY;
ALTER TABLE inquiries ENABLE ROW LEVEL SECURITY;
ALTER TABLE wishlists ENABLE ROW LEVEL SECURITY;
ALTER TABLE featured_payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE notification_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_push_tokens ENABLE ROW LEVEL SECURITY;

CREATE POLICY universities_read_all ON universities FOR SELECT USING (TRUE);
CREATE POLICY users_select_self_or_admin ON users FOR SELECT USING (id = auth.uid() OR is_admin(auth.uid()));
CREATE POLICY users_update_self_or_admin ON users FOR UPDATE USING (id = auth.uid() OR is_admin(auth.uid()));
CREATE POLICY users_insert_self ON users FOR INSERT WITH CHECK (id = auth.uid() OR is_admin(auth.uid()));

CREATE POLICY properties_select ON properties FOR SELECT
USING (approved = TRUE OR owner_id = auth.uid() OR is_admin(auth.uid()));
CREATE POLICY properties_insert_owner ON properties FOR INSERT
WITH CHECK (owner_id = auth.uid() OR is_admin(auth.uid()));
CREATE POLICY properties_update_owner_or_admin ON properties FOR UPDATE
USING (owner_id = auth.uid() OR is_admin(auth.uid()));
CREATE POLICY properties_delete_owner_or_admin ON properties FOR DELETE
USING (owner_id = auth.uid() OR is_admin(auth.uid()));

CREATE POLICY property_images_select ON property_images FOR SELECT
USING (EXISTS (SELECT 1 FROM properties p WHERE p.id = property_id AND (p.approved = TRUE OR p.owner_id = auth.uid() OR is_admin(auth.uid()))));
CREATE POLICY property_images_manage ON property_images FOR ALL
USING (EXISTS (SELECT 1 FROM properties p WHERE p.id = property_id AND (p.owner_id = auth.uid() OR is_admin(auth.uid()))));

CREATE POLICY property_distances_select ON property_university_distances FOR SELECT
USING (EXISTS (SELECT 1 FROM properties p WHERE p.id = property_id AND (p.approved = TRUE OR p.owner_id = auth.uid() OR is_admin(auth.uid()))));
CREATE POLICY property_distances_manage ON property_university_distances FOR ALL
USING (EXISTS (SELECT 1 FROM properties p WHERE p.id = property_id AND (p.owner_id = auth.uid() OR is_admin(auth.uid()))));

CREATE POLICY inquiries_insert ON inquiries FOR INSERT WITH CHECK (student_id = auth.uid());
CREATE POLICY inquiries_select ON inquiries FOR SELECT
USING (
  student_id = auth.uid()
  OR EXISTS (SELECT 1 FROM properties p WHERE p.id = property_id AND p.owner_id = auth.uid())
  OR is_admin(auth.uid())
);
CREATE POLICY inquiries_update ON inquiries FOR UPDATE
USING (
  EXISTS (SELECT 1 FROM properties p WHERE p.id = property_id AND p.owner_id = auth.uid())
  OR is_admin(auth.uid())
);

CREATE POLICY wishlists_manage_own ON wishlists FOR ALL USING (user_id = auth.uid());
CREATE POLICY featured_payments_manage ON featured_payments FOR ALL USING (owner_id = auth.uid() OR is_admin(auth.uid()));
CREATE POLICY notification_events_manage ON notification_events FOR ALL USING (user_id = auth.uid() OR is_admin(auth.uid()));
CREATE POLICY push_tokens_manage ON user_push_tokens FOR ALL USING (user_id = auth.uid() OR is_admin(auth.uid()));

INSERT INTO storage.buckets (id, name, public)
VALUES
  ('property-images', 'property-images', TRUE),
  ('user-profiles', 'user-profiles', TRUE),
  ('owner-documents', 'owner-documents', FALSE)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY storage_property_images_read ON storage.objects
FOR SELECT USING (bucket_id = 'property-images');
CREATE POLICY storage_property_images_upload ON storage.objects
FOR INSERT WITH CHECK (bucket_id = 'property-images' AND auth.role() = 'authenticated');

CREATE POLICY storage_user_profiles_read ON storage.objects
FOR SELECT USING (bucket_id = 'user-profiles');
CREATE POLICY storage_user_profiles_upload ON storage.objects
FOR INSERT WITH CHECK (bucket_id = 'user-profiles' AND auth.role() = 'authenticated');

CREATE POLICY storage_owner_docs_read ON storage.objects
FOR SELECT USING (
  bucket_id = 'owner-documents'
  AND (split_part(name, '/', 1) = auth.uid()::text OR is_admin(auth.uid()))
);
CREATE POLICY storage_owner_docs_upload ON storage.objects
FOR INSERT WITH CHECK (bucket_id = 'owner-documents' AND split_part(name, '/', 1) = auth.uid()::text);

COMMIT;
