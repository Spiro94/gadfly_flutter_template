-- Records which terms of use and privacy policy versions a user accepted at
-- sign-up. The app sends the versions as signUp metadata; a trigger on
-- auth.users copies them here with the server's clock, so the record can't be
-- backdated, and later metadata edits by the user don't change it.
--
-- Deliberately no foreign key to auth.users: the record must outlive account
-- deletion as proof of consent, so the email is kept alongside the id.
--
-- Written by the trigger only: RLS is on with a read-own policy and no write
-- policies. Users created without the metadata (dashboard, invites) are
-- skipped rather than blocked.

CREATE TABLE IF NOT EXISTS public.legal_acceptances (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id uuid NOT NULL,
    email text,
    terms_version text NOT NULL,
    privacy_version text NOT NULL,
    accepted_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS legal_acceptances_user_id_idx
    ON public.legal_acceptances (user_id);

ALTER TABLE public.legal_acceptances ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can read their own legal acceptances" ON public.legal_acceptances;
CREATE POLICY "Users can read their own legal acceptances"
    ON public.legal_acceptances
    FOR SELECT
    TO authenticated
    USING (user_id = (SELECT auth.uid()));

CREATE OR REPLACE FUNCTION public.record_legal_acceptance()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF NEW.raw_user_meta_data ? 'terms_version'
       AND NEW.raw_user_meta_data ? 'privacy_version' THEN
        INSERT INTO public.legal_acceptances (user_id, email, terms_version, privacy_version)
        VALUES (
            NEW.id,
            NEW.email,
            NEW.raw_user_meta_data->>'terms_version',
            NEW.raw_user_meta_data->>'privacy_version'
        );
    END IF;
    RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.record_legal_acceptance() FROM public, anon, authenticated;

DROP TRIGGER IF EXISTS on_auth_user_created_record_legal_acceptance ON auth.users;
CREATE TRIGGER on_auth_user_created_record_legal_acceptance
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.record_legal_acceptance();
